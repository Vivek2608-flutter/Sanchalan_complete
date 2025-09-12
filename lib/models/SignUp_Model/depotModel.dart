class Depot {
  final int id;
  final String name;
  final String code;
  final String concessioner;
  final String agency;
  final int clientId;

  Depot({
    required this.id,
    required this.name,
    required this.code,
    required this.concessioner,
    required this.agency,
    required this.clientId,
  });

  factory Depot.fromJson(Map<String, dynamic> json) {
    return Depot(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      concessioner: json['concessioner']?.toString() ?? '',
      agency: json['agency']?.toString() ?? '',
      clientId: int.tryParse(json['client_id']?.toString() ?? '0') ?? 0,
    );
  }

}

class Agency {
  final int id;
  final String name;
  final String code;
  final List<Depot> depots;

  Agency({
    required this.id,
    required this.name,
    required this.code,
    required this.depots,
  });

  factory Agency.fromJson(Map<String, dynamic> json) {
    return Agency(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      depots: (json['depots'] as List)
          .map((depotJson) => Depot.fromJson(depotJson))
          .toList(),
    );
  }
}

