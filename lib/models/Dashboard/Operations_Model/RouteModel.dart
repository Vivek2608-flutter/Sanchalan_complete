class RouteModel {
  final String routeName;
  final String source;
  final String destination;
  final int numberOfStops;

  RouteModel({
    required this.routeName,
    required this.source,
    required this.destination,
    required this.numberOfStops,
  });

  factory RouteModel.fromJson(Map<String, dynamic> json) {
    return RouteModel(
      routeName: json['routeName'],
      source: json['source'],
      destination: json['destination'],
      numberOfStops: json['numberOfStops'],
    );
  }
}
