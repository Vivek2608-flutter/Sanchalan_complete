// models/inAppUpdateInfoModel.dart
import 'package:in_app_update/in_app_update.dart';

enum UpdateStatus {
  unknown,
  updateAvailable,
  upToDate,
  failed,
  completed,
  flexibleUpdateDownloaded,
  flexibleUpdateAvailable,
}

class InAppUpdateInfoModel {
  final UpdateStatus status;
  final String? message;
  final UpdateAvailability? updateAvailability;
  final String? currentVersion;
  final String? latestVersion;
  final String? releaseNotes;

  const InAppUpdateInfoModel({
    required this.status,
    this.message,
    this.updateAvailability,
    this.currentVersion,
    this.latestVersion,
    this.releaseNotes,
  });

  /// Returns true if an update is available according to Play Store.
  bool get isUpdateAvailable => updateAvailability == UpdateAvailability.updateAvailable;

  /// Convenience getter to check if the app is up to date.
  bool get isUpToDate => status == UpdateStatus.upToDate;

  /// Factory constructor for a "failed" state with an optional error message.
  factory InAppUpdateInfoModel.failed([String? errorMessage]) {
    return InAppUpdateInfoModel(
      status: UpdateStatus.failed,
      message: errorMessage,
    );
  }

  /// Copy method for creating a new instance with some updated fields.
  InAppUpdateInfoModel copyWith({
    UpdateStatus? status,
    String? message,
    UpdateAvailability? updateAvailability,
    String? currentVersion,
    String? latestVersion,
    String? releaseNotes,
  }) {
    return InAppUpdateInfoModel(
      status: status ?? this.status,
      message: message ?? this.message,
      updateAvailability: updateAvailability ?? this.updateAvailability,
      currentVersion: currentVersion ?? this.currentVersion,
      latestVersion: latestVersion ?? this.latestVersion,
      releaseNotes: releaseNotes ?? this.releaseNotes,
    );
  }

  @override
  String toString() {
    return 'InAppUpdateInfoModel(status: $status, message: $message, '
        'updateAvailability: $updateAvailability, currentVersion: $currentVersion, '
        'latestVersion: $latestVersion, releaseNotes: $releaseNotes)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is InAppUpdateInfoModel &&
        other.status == status &&
        other.message == message &&
        other.updateAvailability == updateAvailability &&
        other.currentVersion == currentVersion &&
        other.latestVersion == latestVersion &&
        other.releaseNotes == releaseNotes;
  }

  @override
  int get hashCode {
    return status.hashCode ^
    (message?.hashCode ?? 0) ^
    (updateAvailability?.hashCode ?? 0) ^
    (currentVersion?.hashCode ?? 0) ^
    (latestVersion?.hashCode ?? 0) ^
    (releaseNotes?.hashCode ?? 0);
  }
}


