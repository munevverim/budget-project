class Transaction {
  final int id;
  final int accountId;
  final String accountName;
  final String type; // INCOME, EXPENSE, TRANSFER
  final double amount;
  final String description;
  final String transactionDate;
  final int? categoryId;
  final String? categoryName;
  final String? categoryColor;
  final String? categoryIcon;
  final int? targetAccountId;
  final String? targetAccountName;
  final String? receiptUrl;

  Transaction({
    required this.id,
    required this.accountId,
    required this.accountName,
    required this.type,
    required this.amount,
    required this.description,
    required this.transactionDate,
    this.categoryId,
    this.categoryName,
    this.categoryColor,
    this.categoryIcon,
    this.targetAccountId,
    this.targetAccountName,
    this.receiptUrl,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as int,
      accountId: json['accountId'] as int,
      accountName: json['accountName'] as String,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      transactionDate: json['transactionDate'] as String,
      categoryId: json['categoryId'] as int?,
      categoryName: json['categoryName'] as String?,
      categoryColor: json['categoryColor'] as String?,
      categoryIcon: json['categoryIcon'] as String?,
      targetAccountId: json['targetAccountId'] as int?,
      targetAccountName: json['targetAccountName'] as String?,
      receiptUrl: json['receiptUrl'] as String?,
    );
  }
}
