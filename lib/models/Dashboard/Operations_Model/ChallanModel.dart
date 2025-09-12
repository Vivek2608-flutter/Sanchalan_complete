class ChallanModel {
  final String busNumber;
  final double amount;
  final String reason;

  ChallanModel({required this.busNumber, required this.amount, required this.reason});

  factory ChallanModel.fromJson(Map<String, dynamic> json) {
    return ChallanModel(
      busNumber: json['busNumber'],
      amount: json['amount'],
      reason: json['reason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'busNumber': busNumber,
      'amount': amount,
      'reason': reason,
    };
  }
}
