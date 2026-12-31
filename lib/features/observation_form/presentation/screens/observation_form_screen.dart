import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:field_sync/core/theme/app_colors.dart';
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

class ObservationFormScreen extends ConsumerStatefulWidget {
  const ObservationFormScreen({super.key});

  @override
  ConsumerState<ObservationFormScreen> createState() =>
      _ObservationFormScreenState();
}

class _ObservationFormScreenState extends ConsumerState<ObservationFormScreen> {
  static const int _maxPhotos = 6;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _summaryController = TextEditingController();
  bool _isSubmitting = false;
  bool _hasDraft = false;
  bool _isAddingPhoto = false;
  double? _initialHealth;

  @override
  void initState() {
    super.initState();
    // A draft cannot be created while the tree is building.
    WidgetsBinding.instance.addPostFrameCallback((_) => _startDraft());
  }

  /// Creates the draft as soon as there is a project to attach it to, which
  /// may be after the form has opened.
  void _startDraft() {
    if (!mounted) return;
    ref.listenManual(activeProjectProvider, (_, next) {
      final project = next.value;
      // Only once: a later project change must not wipe what was typed.
      if (project == null || _hasDraft) return;
      _hasDraft = true;
      ref.read(observationDraftProvider.notifier).init(project.id);
      _initialHealth = ref.read(observationDraftProvider)?.specimenHealth;
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(observationDraftProvider);
    if (draft == null) return _buildWaiting(context);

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

  bool _hasInput(Observation draft) =>
      draft.title.trim().isNotEmpty ||
      draft.summary.trim().isNotEmpty ||
      draft.photos.isNotEmpty ||
      draft.specimenHealth != _initialHealth;

  Future<void> _confirmLeave() async {
    final confirmed = await confirmDiscard(
      context,
      title: 'Discard observation?',
      message: 'What you entered will be lost.',
    );
    if (!confirmed || !mounted) return;

    final store = ref.read(photoStoreProvider);
    for (final name in ref.read(observationDraftProvider)?.photos ?? const []) {
      unawaited(store.delete(name));
    }
    // Popping directly is not blocked by the PopScope.
    context.pop();
  }

  Future<void> _addPhoto() async {
    final source = await showModalBottomSheet<PhotoSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.of(context).pop(PhotoSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.of(context).pop(PhotoSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted || _isAddingPhoto) return;

    final store = ref.read(photoStoreProvider);
    final messenger = ScaffoldMessenger.of(context);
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
            PhotoFailureReason.cameraDenied =>
              'Camera access was not given. Allow it in system settings.',
            PhotoFailureReason.galleryDenied =>
              'Photo access was not given. Allow it in system settings.',
            PhotoFailureReason.unavailable => 'Could not add the photo.',
          }),
        ),
      );
    } finally {
      if (mounted) setState(() => _isAddingPhoto = false);
    }
  }

  void _removePhoto(String name) {
    ref.read(observationDraftProvider.notifier).removePhoto(name);
    unawaited(ref.read(photoStoreProvider).delete(name));
  }

  /// Shown until the draft exists. Always offers a way back.
  Widget _buildWaiting(BuildContext context) {
    final project = ref.watch(activeProjectProvider);

    final Widget body;
    if (project.hasError && !project.hasValue) {
      body = ErrorView(
        message: 'Could not load your projects.',
        onRetry: () => ref.invalidate(activeProjectProvider),
      );
    } else if (project.hasValue && project.value == null) {
      body = const EmptyStateView(
        title: 'No project',
        message: 'You need a project before recording an observation.',
      );
    } else {
      body = const LoadingView(message: 'Loading your project...');
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Capture Observation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Close',
            onPressed: () => _handleCancel(context),
          ),
        ],
      ),
      body: body,
    );
  }

  Widget _buildForm(BuildContext context, Observation draft) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Capture Observation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Close',
            onPressed: _isSubmitting ? null : () => _handleCancel(context),
          ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: _isSubmitting,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              FormSection(
                title: 'Location & Timing',
                child: GPSSensorCard(
                  location: ref.watch(currentLocationProvider),
                  onRefresh: () => ref.invalidate(currentLocationProvider),
                  onOpenSettings: (reason) =>
                      ref.read(locationServiceProvider).openSettings(reason),
                ),
              ),
              FormSection(
                title: 'Primary Data',
                child: AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      AppTextField(
                        label: 'Observation Title',
                        hint: 'e.g. Unusual Water Sample',
                        controller: _titleController,
                        onChanged: (val) => ref
                            .read(observationDraftProvider.notifier)
                            .updateTitle(val),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        label: 'Summary / Field Notes',
                        hint: 'Describe the observation details...',
                        maxLines: 4,
                        controller: _summaryController,
                        onChanged: (val) => ref
                            .read(observationDraftProvider.notifier)
                            .updateSummary(val),
                      ),
                    ],
                  ),
                ),
              ),
              FormSection(
                title: 'Metric Classification',
                trailing: Text(
                  '${(draft.specimenHealth * 100).toInt()}% Health',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                child: _buildSpecimenHealthCard(context, draft.specimenHealth),
              ),
              FormSection(
                title: 'Media Attachments',
                trailing: Text(
                  '${draft.photos.length}/$_maxPhotos',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                child: PhotoGrid(
                  photos: draft.photos,
                  maxPhotos: _maxPhotos,
                  isAdding: _isAddingPhoto,
                  onAdd: _addPhoto,
                  onRemove: _removePhoto,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              _buildSubmitButton(context, ref),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecimenHealthCard(BuildContext context, double value) {
    Color trackColor;
    if (value > 0.7) {
      trackColor = AppColors.success;
    } else if (value < 0.4) {
      trackColor = AppColors.failed;
    } else {
      trackColor = AppColors.primary;
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.heart_broken_outlined, size: 18, color: trackColor),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: trackColor,
                    thumbColor: trackColor,
                    overlayColor: trackColor.withValues(alpha: 0.1),
                    trackHeight: 6,
                  ),
                  child: Slider(
                    value: value,
                    min: 0.0,
                    max: 1.0,
                    onChanged: (val) => ref
                        .read(observationDraftProvider.notifier)
                        .updateHealth(val),
                  ),
                ),
              ),
              Icon(Icons.favorite, size: 18, color: trackColor),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'CRITICAL',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  'STABLE',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  'PRISTINE',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: FilledButton(
        onPressed: _isSubmitting || _isAddingPhoto
            ? null
            : () => _handleSubmit(context, ref),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          shape: const RoundedRectangleBorder(
            borderRadius: AppSpacing.radiusMd,
          ),
          elevation: 4,
        ),
        child: _isSubmitting
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text(
                'SUBMIT RESEARCH LOG',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 16,
                ),
              ),
      ),
    );
  }

  Future<void> _handleSubmit(BuildContext context, WidgetRef ref) async {
    final draft = ref.read(observationDraftProvider);
    if (draft == null || draft.title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: Observations require at least a title.'),
        ),
      );
      return;
    }

    final location = ref.read(currentLocationProvider);
    // A value kept from before a failed or unfinished reading is not used.
    final fix = location.isLoading || location.hasError ? null : location.value;
    if (fix == null) {
      final submitAnyway = await confirmAction(
        context,
        title: 'Submit without a position?',
        message: location.isLoading
            ? 'Your position has not been found yet.'
            : 'No position could be recorded for this observation.',
        confirmLabel: 'Submit anyway',
        cancelLabel: 'Go back',
      );
      if (!submitAnyway || !context.mounted) return;
    }

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(observationsProvider.notifier)
          .submit(
            draft.copyWith(
              latitude: fix?.latitude,
              longitude: fix?.longitude,
              accuracy: fix?.accuracy,
            ),
          );
    } on Exception {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not submit the observation. Try again.'),
        ),
      );
      return;
    }

    messenger.showSnackBar(
      const SnackBar(
        content: Text('Observation queued for synchronization.'),
        backgroundColor: AppColors.primary,
      ),
    );
    // The draft is disposed with the screen; resetting it here would replace
    // the form with a spinner while it closes.
    if (context.mounted) context.pop();
  }

  // maybePop, unlike pop, lets the PopScope ask first.
  void _handleCancel(BuildContext context) => Navigator.of(context).maybePop();
}
