class Wallet {
  String id;
  String tenantId;
  String transactionId;
  double amount;
  String paidBy;
  String mode;
  String date;

  Wallet({
    required this.id,
    required this.tenantId,
    required this.transactionId,
    required this.amount,
    required this.paidBy,
    required this.mode,
    required this.date,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'].toString(),
      tenantId: json['tenant_id'],
      transactionId: json['transaction_id'],
      amount: double.parse(json['amount'].toString()),
      paidBy: json['paid_by'],
      mode: json['Mode_pay'],
      date: json['Trans_date'],
    );
  }
}