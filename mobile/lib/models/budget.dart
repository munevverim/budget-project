class BudgetModel {
  final int id;
  final int categoryId;
  final String categoryName;
  final String? categoryColor;
  final String? categoryIcon;
  final double limitAmount;
  final double spentAmount;
  final double remainingAmount;
  final double usagePercent;
  final String month;

  BudgetModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    this.categoryColor,
    this.categoryIcon,
    required this.limitAmount,
    required this.spentAmount,
    required this.remainingAmount,
    required this.usagePercent,
    required this.month,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'] as int,
      categoryId: json['categoryId'] as int,
      categoryName: json['categoryName'] as String,
      categoryColor: json['categoryColor'] as String?,
      categoryIcon: json['categoryIcon'] as String?,
      limitAmount: (json['limitAmount'] as num).toDouble(),
      spentAmount: (json['spentAmount'] as num).toDouble(),
      remainingAmount: (json['remainingAmount'] as num).toDouble(),
      usagePercent: (json['usagePercent'] as num).toDouble(),
      month: json['month'] as String,
    );
  }
}
