import 'transaction.dart';

class BudgetWarning {
  final String categoryName;
  final double limit;
  final double spent;

  BudgetWarning({
    required this.categoryName,
    required this.limit,
    required this.spent,
  });

  factory BudgetWarning.fromJson(Map<String, dynamic> json) {
    return BudgetWarning(
      categoryName: json['categoryName'] as String,
      limit: (json['limit'] as num).toDouble(),
      spent: (json['spent'] as num).toDouble(),
    );
  }
}

class DashboardData {
  final double monthlyIncome;
  final double monthlyExpense;
  final double remaining;
  final String? topCategory;
  final double savingRate;
  final List<Transaction> recentTransactions;
  final List<BudgetWarning> budgetWarnings;
  final List<String> aiSuggestions;

  DashboardData({
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.remaining,
    this.topCategory,
    required this.savingRate,
    required this.recentTransactions,
    required this.budgetWarnings,
    required this.aiSuggestions,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    var list = json['recentTransactions'] as List? ?? [];
    List<Transaction> transactionsList = list.map((i) => Transaction.fromJson(i)).toList();

    var warningsList = json['budgetWarnings'] as List? ?? [];
    List<BudgetWarning> warnings = warningsList.map((i) => BudgetWarning.fromJson(i)).toList();

    var suggestionsList = json['aiSuggestions'] as List? ?? [];
    List<String> suggestions = suggestionsList.map((i) => i.toString()).toList();

    return DashboardData(
      monthlyIncome: (json['monthlyIncome'] as num).toDouble(),
      monthlyExpense: (json['monthlyExpense'] as num).toDouble(),
      remaining: (json['remaining'] as num).toDouble(),
      topCategory: json['topCategory'] as String?,
      savingRate: (json['savingRate'] as num).toDouble(),
      recentTransactions: transactionsList,
      budgetWarnings: warnings,
      aiSuggestions: suggestions,
    );
  }
}
