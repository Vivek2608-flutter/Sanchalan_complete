class UpdateModel {
  final String latestVersion;
  final bool forceUpdate;
  final List<String> whatsNew;

  UpdateModel({required this.latestVersion, required this.forceUpdate,required this.whatsNew,});

  factory UpdateModel.fromJson(Map<String, dynamic> json) {
    return UpdateModel(
      latestVersion: json['latestVersion'] ?? '',
      forceUpdate: json['forceUpdate'] ?? false,
      whatsNew: List<String>.from(json['whatsNew'] ?? []),
    );
  }
}
