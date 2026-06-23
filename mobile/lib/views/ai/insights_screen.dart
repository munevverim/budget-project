import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/dashboard_provider.dart';
import '../../models/budget.dart';
import '../../models/category.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  final _limitController = TextEditingController();
  final _budgetFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  void _showSetBudgetDialog(int categoryId, String categoryName, double? currentLimit) {
    _limitController.text = currentLimit != null && currentLimit > 0 ? currentLimit.toString() : '';
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(
          '$categoryName Bütçesi Belirle',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Form(
          key: _budgetFormKey,
          child: TextFormField(
            controller: _limitController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Aylık Limit Tutarı',
              prefixText: '₺ ',
            ),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Lütfen bir limit tutarı girin.';
              final limit = double.tryParse(val);
              if (limit == null || limit <= 0) return 'Limit sıfırdan büyük olmalıdır.';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              if (!_budgetFormKey.currentState!.validate()) return;
              
              final provider = Provider.of<DashboardProvider>(context, listen: false);
              final success = await provider.setBudget(
                categoryId,
                double.tryParse(_limitController.text) ?? 0.0,
              );

              if (success && mounted) {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$categoryName bütçe limiti güncellendi.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DashboardProvider>(context);
    final data = provider.dashboardData;
    final budgets = provider.budgets;
    final categories = provider.categories;

    final numberFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    // Identify categories that do not have a budget configured yet
    final List<Category> unbudgetedCategories = categories.where((cat) {
      return !budgets.any((b) => b.categoryId == cat.id);
    }).toList();

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Text(
              'Akıllı Analizler',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // AI Recommendations Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: Theme.of(context).primaryColor),
                        const SizedBox(width: 8),
                        const Text(
                          'Yapay Zeka Önerileri',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (data == null || data.aiSuggestions.isEmpty)
                      const Text(
                        'Harcama alışkanlıklarınız analiz edildikten sonra burada öneriler göreceksiniz.',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      )
                    else
                      ...data.aiSuggestions.map((suggestion) => Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Expanded(
                                  child: Text(
                                    suggestion,
                                    style: const TextStyle(fontSize: 14, height: 1.4),
                                  ),
                                ),
                              ],
                            ),
                          )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Active Budgets
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Aylık Kategori Bütçeleri',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (unbudgetedCategories.isNotEmpty)
                  TextButton.icon(
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Bütçe Ekle'),
                    onPressed: () {
                      _showAddBudgetDialog(unbudgetedCategories);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),

            budgets.isEmpty
                ? _buildEmptyBudgets()
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: budgets.length,
                    itemBuilder: (ctx, idx) {
                      final b = budgets[idx];
                      return _buildBudgetProgressCard(b, numberFormat);
                    },
                  ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  void _showAddBudgetDialog(List<Category> unbudgeted) {
    if (unbudgeted.isEmpty) return;
    Category selectedCat = unbudgeted.first;
    _limitController.clear();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Yeni Bütçe Tanımla', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Form(
          key: _budgetFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Category>(
                value: selectedCat,
                decoration: const InputDecoration(labelText: 'Kategori Seçin'),
                dropdownColor: const Color(0xFF1E293B),
                items: unbudgeted.map((cat) {
                  return DropdownMenuItem(
                    value: cat,
                    child: Text(cat.name),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) selectedCat = val;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _limitController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Aylık Limit Tutarı',
                  prefixText: '₺ ',
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Lütfen bir limit girin.';
                  final limit = double.tryParse(val);
                  if (limit == null || limit <= 0) return 'Limit sıfırdan büyük olmalıdır.';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              if (!_budgetFormKey.currentState!.validate()) return;
              
              final provider = Provider.of<DashboardProvider>(context, listen: false);
              final success = await provider.setBudget(
                selectedCat.id,
                double.tryParse(_limitController.text) ?? 0.0,
              );

              if (success && mounted) {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${selectedCat.name} bütçe limiti belirlendi.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Oluştur'),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetProgressCard(BudgetModel b, NumberFormat format) {
    final double percent = b.spentAmount / b.limitAmount;
    final displayPercent = (percent * 100).toStringAsFixed(0);
    
    Color getProgressColor() {
      if (percent >= 1.0) return Colors.red;
      if (percent >= 0.85) return Colors.amber;
      return Theme.of(context).primaryColor;
    }

    Color categoryColor = Colors.grey;
    if (b.categoryColor != null) {
      try {
        categoryColor = Color(int.parse(b.categoryColor!.replaceFirst('#', 'FF'), radix: 16));
      } catch (_) {}
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showSetBudgetDialog(b.categoryId, b.categoryName, b.limitAmount),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 24,
                        decoration: BoxDecoration(
                          color: categoryColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        b.categoryName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Text(
                    '%$displayPercent',
                    style: TextStyle(
                      color: getProgressColor(),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percent > 1.0 ? 1.0 : percent,
                  backgroundColor: const Color(0xFF1E293B),
                  color: getProgressColor(),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Harcama: ${format.format(b.spentAmount)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    'Limit: ${format.format(b.limitAmount)}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyBudgets() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        children: [
          Icon(Icons.pie_chart_outline, size: 48, color: Colors.grey[600]),
          const SizedBox(height: 12),
          const Text('Tanımlanmış bütçe bulunamadı.', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text(
            'Harcama limitleri koyup tasarruf yapmak için "Bütçe Ekle" butonunu kullanın.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
