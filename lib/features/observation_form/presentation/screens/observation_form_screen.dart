import 'package:field_sync/shared/widgets/glass/glass_bottom_sheet.dart';
import 'package:field_sync/shared/widgets/glass/glass_bottom_bar.dart';
import 'package:field_sync/shared/widgets/app_scaffold.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:field_sync/core/theme/app_spacing.dart';
import 'package:field_sync/shared/application/active_project_provider.dart';
import 'package:field_sync/shared/application/location_provider.dart';
import 'package:field_sync/shared/application/observation_draft_provider.dart';
import 'package:field_sync/shared/application/observations_provider.dart';
import 'package:field_sync/shared/application/photo_providers.dart';
import 'package:field_sync/shared/data/services/photo_store.dart';
import 'package:field_sync/shared/domain/models/observation.dart';
import 'package:field_sync/shared/widgets/app_cards.dart';
import 'package:field_sync/shared/widgets/confirm_dialog.dart';
import 'package:field_sync/shared/widgets/inputs.dart';
import 'package:field_sync/shared/widgets/state_views.dart';
import 'package:field_sync/features/observation_form/presentation/widgets/form_section.dart';
import 'package:field_sync/features/observation_form/presentation/widgets/gps_sensor_card.dart';
import 'package:field_sync/features/observation_form/presentation/widgets/photo_grid.dart';
import 'package:field_sync/shared/widgets/recorded_position.dart';
import 'package:field_sync/core/theme/app_palette.dart';
import 'package:field_sync/l10n/l10n.dart';

/// Records a new observation, or edits the one with [observationId].
class ObservationFormScreen extends ConsumerStatefulWidget {
  const ObservationFormScreen({super.key, this.observationId});

  final String? observationId;

  @override
  ConsumerState<ObservationFormScreen> createState() =>
      _ObservationFormScreenState();
}

class _ObservationFormScreenState extends ConsumerState<ObservationFormScreen> {
  static const int _maxPhotos = 6;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _summaryController = TextEditingController();
  bool _isSubmitting = false;
  bool _isAddingPhoto = false;

  /// The draft as it was when the form opened. Null until there is one.
  Observation? _initial;

  bool get _isEditing => widget.observationId != null;

  /// Photos the saved observation refers to; their files must outlive the form
  /// unless a change that removes them is saved.
  List<String> get _savedPhotos =>
      _isEditing ? _initial?.photos ?? const [] : const [];

  @override
  void initState() {
    super.initState();
    // A draft cannot be created while the tree is building.
    WidgetsBinding.instance.addPostFrameCallback((_) => _startDraft());
  }

  /// Creates the draft as soon as there is something to make it from, which
  /// may be after the form has opened.
  void _startDraft() {
    if (!mounted) return;
    final draft = ref.read(observationDraftProvider.notifier);

    if (_isEditing) {
      ref.listenManual(observationsProvider, (_, next) {
        final observation = _find(next.value);
        if (observation == null || _initial != null) return;
        draft.load(observation);
        _titleController.text = observation.title;
        _summaryController.text = observation.summary;
        _initial = observation;
      }, fireImmediately: true);
      return;
    }

    ref.listenManual(activeProjectProvider, (_, next) {
      final project = next.value;
      // Only once: a later project change must not wipe what was typed.
      if (project == null || _initial != null) return;
      draft.init(project.id);
      _initial = ref.read(observationDraftProvider);
    }, fireImmediately: true);
  }

  Observation? _find(List<Observation>? observations) =>
      observations?.where((o) => o.id == widget.observationId).firstOrNull;

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(observationDraftProvider);
    if (draft == null) {
      return _isEditing ? _buildWaitingToEdit(context) : _buildWaiting(context);
    }

    // Leaving is blocked while saving, so the outcome is always reported, and
    // when there is input, so that it is not lost by accident.
    return PopScope(
      canPop: !_isSubmitting && !_hasInput(draft),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isSubmitting) _confirmLeave();
      },
      child: _buildForm(context, draft),
    );
  }

  bool _hasInput(Observation draft) => _initial != null && draft != _initial;

  Future<void> _confirmLeave() async {
    final confirmed = await confirmDiscard(
      context,
      title: _isEditing
          ? context.l10n.discardChangesTitle
          : context.l10n.discardObservationTitle,
      message: _isEditing
          ? context.l10n.keptAsItWas
          : context.l10n.inputWillBeLost,
    );
    if (!confirmed || !mounted) return;

    final store = ref.read(photoStoreProvider);
    for (final name in ref.read(observationDraftProvider)?.photos ?? const []) {
      if (!_savedPhotos.contains(name)) unawaited(store.delete(name));
    }
    // Popping directly is not blocked by the PopScope.
    context.pop();
  }

  Future<void> _addPhoto() async {
    final source = await showGlassBottomSheet<PhotoSource>(
      context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.sm),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(context.l10n.takePhoto),
            onTap: () => Navigator.of(context).pop(PhotoSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(context.l10n.chooseFromGallery),
            onTap: () => Navigator.of(context).pop(PhotoSource.gallery),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
    if (source == null || !mounted || _isAddingPhoto) return;

    final store = ref.read(photoStoreProvider);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _isAddingPhoto = true);
    try {
      final name = await store.add(source);
      if (name != null) {
        if (mounted) {
          ref.read(observationDraftProvider.notifier).addPhoto(name);
        } else {
          // The form closed meanwhile, so nothing would ever refer to it.
          await store.delete(name);
        }
      }
    } on PhotoFailure catch (failure) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (failure.reason) {
            PhotoFailureReason.cameraDenied => l10n.cameraDenied,
            PhotoFailureReason.galleryDenied => l10n.galleryDenied,
            PhotoFailureReason.unsupported => l10n.unsupportedPicture,
            PhotoFailureReason.unavailable => l10n.couldNotAddPhoto,
          }),
        ),
      );
    } finally {
      if (mounted) setState(() => _isAddingPhoto = false);
    }
  }

  void _removePhoto(String name) {
    ref.read(observationDraftProvider.notifier).removePhoto(name);
    if (!_savedPhotos.contains(name)) {
      unawaited(ref.read(photoStoreProvider).delete(name));
    }
  }

  /// Shown until the draft exists. Always offers a way back.
  Widget _buildWaiting(BuildContext context) {
    final project = ref.watch(activeProjectProvider);

    final Widget body;
    if (project.hasError && !project.hasValue) {
      body = ErrorView(
        message: context.l10n.couldNotLoadProjects,
        onRetry: () => ref.invalidate(activeProjectProvider),
      );
    } else if (project.hasValue && project.value == null) {
      body = EmptyStateView(
        title: context.l10n.noProject,
        message: context.l10n.needProject,
      );
    } else {
      body = LoadingView(message: context.l10n.loadingProject);
    }

    return _buildWaitingScaffold(context, body);
  }

  Widget _buildWaitingToEdit(BuildContext context) {
    final observations = ref.watch(observationsProvider);

    final Widget body;
    if (observations.hasError && !observations.hasValue) {
      body = ErrorView(
        message: context.l10n.couldNotLoadObservation,
        onRetry: () => ref.invalidate(observationsProvider),
      );
    } else if (observations.hasValue && _find(observations.value) == null) {
      body = EmptyStateView(
        title: context.l10n.notFound,
        message: context.l10n.observationGone,
      );
    } else {
      body = const LoadingView();
    }
    return _buildWaitingScaffold(context, body);
  }

  String get _screenTitle => _isEditing
      ? context.l10n.editObservation
      : context.l10n.captureObservation;

  Widget _buildWaitingScaffold(BuildContext context, Widget body) {
    return AppScaffold(
      appBar: AppBar(
        title: Text(_screenTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.close,
            icon: const Icon(Icons.close),
            onPressed: () => _handleCancel(context),
          ),
        ],
      ),
      body: body,
    );
  }

  Widget _buildForm(BuildContext context, Observation draft) {
    return AppScaffold(
      appBar: AppBar(
        title: Text(_screenTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: context.l10n.close,
            onPressed: _isSubmitting ? null : () => _handleCancel(context),
          ),
        ],
      ),
      bottomNavigationBar: GlassBottomBar(
        child: AbsorbPointer(
          absorbing: _isSubmitting,
          child: _buildSubmitButton(context, ref),
        ),
      ),
      // Below the scaffold, to know how much of the body the bar covers.
      body: Builder(
        builder: (context) => AbsorbPointer(
          absorbing: _isSubmitting,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              children: [
                FormSection(
                  title: context.l10n.sectionLocation,
                  // An edit keeps where the observation was made, so the
                  // position is not read again.
                  child: _isEditing
                      ? RecordedPosition(observation: draft)
                      : GPSSensorCard(
                          location: ref.watch(currentLocationProvider),
                          onRefresh: () =>
                              ref.invalidate(currentLocationProvider),
                          onOpenSettings: (reason) => ref
                              .read(locationServiceProvider)
                              .openSettings(reason),
                        ),
                ),
                FormSection(
                  title: context.l10n.sectionData,
                  child: AppCard(
                    child: Column(
                      children: [
                        AppTextField(
                          label: context.l10n.titleLabel,
                          hint: context.l10n.titleHint,
                          controller: _titleController,
                          maxLength: Observation.maxTitleLength,
                          onChanged: (val) => ref
                              .read(observationDraftProvider.notifier)
                              .updateTitle(val),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          label: context.l10n.summaryFieldNotes,
                          hint: context.l10n.summaryHint,
                          maxLines: 4,
                          controller: _summaryController,
                          maxLength: Observation.maxTextLength,
                          onChanged: (val) => ref
                              .read(observationDraftProvider.notifier)
                              .updateSummary(val),
                        ),
                      ],
                    ),
                  ),
                ),
                FormSection(
                  title: context.l10n.sectionMetric,
                  trailing: Text(
                    context.l10n.healthPercent(
                      (draft.specimenHealth * 100).toInt(),
                    ),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                  child: _buildSpecimenHealthCard(
                    context,
                    draft.specimenHealth,
                  ),
                ),
                FormSection(
                  title: context.l10n.sectionMedia,
                  trailing: Text(
                    '${draft.photos.length}/$_maxPhotos',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  child: PhotoGrid(
                    photos: draft.photos,
                    maxPhotos: _maxPhotos,
                    isAdding: _isAddingPhoto,
                    onAdd: _addPhoto,
                    onRemove: _removePhoto,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecimenHealthCard(BuildContext context, double value) {
    Color trackColor;
    if (value > 0.7) {
      trackColor = context.colors.success;
    } else if (value < 0.4) {
      trackColor = context.colors.failed;
    } else {
      trackColor = context.colors.primary;
    }

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.heart_broken_outlined, size: 24, color: trackColor),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: trackColor,
                    thumbColor: trackColor,
                    overlayColor: trackColor.withValues(alpha: 0.1),
                    trackHeight: 8,
                  ),
                  child: MergeSemantics(
                    child: Semantics(
                      label: context.l10n.specimenHealth,
                      child: Slider(
                        value: value,
                        min: 0.0,
                        max: 1.0,
                        semanticFormatterCallback: (val) =>
                            context.l10n.percentSpoken((val * 100).round()),
                        onChanged: (val) => ref
                            .read(observationDraftProvider.notifier)
                            .updateHealth(val),
                      ),
                    ),
                  ),
                ),
              ),
              Icon(Icons.favorite, size: 24, color: trackColor),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.sm,
                children: [
                  for (final label in [
                    context.l10n.healthCritical,
                    context.l10n.healthStable,
                    context.l10n.healthPristine,
                  ])
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context, WidgetRef ref) {
    return ConstrainedBox(
      // Grows with large text.
      constraints: const BoxConstraints(
        minWidth: double.infinity,
        minHeight: 56,
      ),
      child: FilledButton(
        onPressed: _isSubmitting || _isAddingPhoto
            ? null
            : () => _handleSubmit(context, ref),
        child: _isSubmitting
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                _isEditing ? context.l10n.saveChanges : context.l10n.submitLog,
              ),
      ),
    );
  }

  Future<void> _handleSubmit(BuildContext context, WidgetRef ref) async {
    final draft = ref.read(observationDraftProvider);
    if (draft == null || draft.title.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.needTitle)));
      return;
    }

    // An edit goes back into the queue whatever its status was.
    var observation = draft.copyWith(status: ObservationStatus.pending);
    if (!_isEditing) {
      final location = ref.read(currentLocationProvider);
      // A value kept from before a failed or unfinished reading is not used.
      final fix = location.isLoading || location.hasError
          ? null
          : location.value;
      if (fix == null) {
        final submitAnyway = await confirmAction(
          context,
          title: context.l10n.submitNoPositionTitle,
          message: location.isLoading
              ? context.l10n.positionNotFoundYet
              : context.l10n.positionNotRecorded,
          confirmLabel: context.l10n.submitAnyway,
          cancelLabel: context.l10n.goBack,
        );
        if (!submitAnyway || !context.mounted) return;
      }
      observation = observation.copyWith(
        latitude: fix?.latitude,
        longitude: fix?.longitude,
        accuracy: fix?.accuracy,
      );
    }

    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    // Read now: the context may be gone once saving has finished.
    final snackColor = context.colors.primary;
    setState(() => _isSubmitting = true);
    final store = ref.read(photoStoreProvider);
    final removedPhotos = [
      for (final name in _savedPhotos)
        if (!observation.photos.contains(name)) name,
    ];
    try {
      await ref.read(observationsProvider.notifier).submit(observation);
    } on Exception {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.couldNotSubmit)));
      return;
    }
    // Only now does nothing refer to them.
    for (final name in removedPhotos) {
      unawaited(store.delete(name));
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(_isEditing ? l10n.changesQueued : l10n.observationQueued),
        backgroundColor: snackColor,
      ),
    );
    // The draft is disposed with the screen; resetting it here would replace
    // the form with a spinner while it closes.
    if (context.mounted) context.pop();
  }

  // maybePop, unlike pop, lets the PopScope ask first.
  void _handleCancel(BuildContext context) => Navigator.of(context).maybePop();
}
