class PaymentMethodModel {
  final int id;
  final String name;
  final String? accountNumber;

  PaymentMethodModel({
    required this.id,
    required this.name,
    this.accountNumber,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      accountNumber: json['account_number'] as String?,
    );
  }
}
