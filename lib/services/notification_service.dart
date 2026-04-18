// Push notifications are disabled until Firebase (google-services.json) is configured.
class NotificationService {
  Future<void> init() async {}
  Future<void> requestPermission() async {}
  Future<String?> getFCMToken() async => null;
}
