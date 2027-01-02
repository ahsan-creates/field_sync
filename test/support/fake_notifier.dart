import 'package:field_sync/shared/data/services/notifier.dart';

class FakeNotifier implements Notifier {
  bool allowed = true;
  int asked = 0;
  final List<(NoticeKind, String)> shown = [];

  @override
  Future<bool> requestPermission() async {
    asked++;
    return allowed;
  }

  @override
  Future<void> show(
    NoticeKind kind, {
    required String channel,
    required String title,
    required String body,
  }) async => shown.add((kind, body));
}
