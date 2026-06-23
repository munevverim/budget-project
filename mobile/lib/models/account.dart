class Account {
  final int id;
  final String name;
  final String type; // CASH, BANK, CREDIT_CARD, PAPARA, INVESTMENT
  final double balance;
  final String currency;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.currency,
  });

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'] as int,
      name: json['name'] as String,
      type: json['type'] as String,
      balance: (json['balance'] as num).toDouble(),
      currency: json['currency'] as String,
    );
  }
}
