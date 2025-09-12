// services/inAppUpdateService.dart
import 'package:in_app_update/in_app_update.dart';

class InAppUpdateService {
  Future<AppUpdateInfo?> checkForUpdate() async {
    try {
      return await InAppUpdate.checkForUpdate();
    } catch (e) {
      throw Exception("Update check failed: $e");
    }
  }

  Future<void> performImmediateUpdate() async {
    try {
      await InAppUpdate.performImmediateUpdate();
    } catch (e) {
      throw Exception("Immediate update failed: $e");
    }
  }

  Future<void> startFlexibleUpdate() async {
    try {
      await InAppUpdate.startFlexibleUpdate();
    } catch (e) {
      throw Exception("Flexible update failed: $e");
    }
  }

  Future<void> completeFlexibleUpdate() async {
    try {
      await InAppUpdate.completeFlexibleUpdate();
    } catch (e) {
      throw Exception("Completing flexible update failed: $e");
    }
  }
}
