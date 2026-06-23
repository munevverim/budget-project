import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../core/network/api_client.dart';
import '../auth/login_screen.dart';
import '../accounts/accounts_screen.dart';
import '../transactions/add_transaction_screen.dart';
import '../ai/insights_screen.dart';
import '../../models/account.dart';
import '../../models/transaction.dart';
import '../../models/dashboard_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DashboardProvider>(context, listen: false).loadAllData();
    });
  }

  void _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Çıkış Yap'),
        content: const Text('Çıkış yapmak istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Çıkış', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await Provider.of<AuthProvider>(context, listen: false).logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    final List<Widget> tabs = [
      _buildDashboardTab(dashboardProvider, user?.fullName ?? 'Kullanıcı'),
      const AccountsScreen(),
      const InsightsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
              child: Text(
                user?.fullName.substring(0, 1).toUpperCase() ?? 'K',
                style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Merhaba,',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 12),
                ),
                Text(
                  user?.fullName ?? 'Kullanıcı',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Çıkış Yap',
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: dashboardProvider.isLoading && dashboardProvider.dashboardData == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                RefreshIndicator(
                  onRefresh: () => dashboardProvider.loadAllData(),
                  child: tabs[_currentIndex],
                ),
                if (dashboardProvider.isLoading)
                  Container(
                    color: Colors.black.withOpacity(0.4),
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Özet',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Hesaplarım',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Analizler',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildDashboardTab(DashboardProvider provider, String userName) {
    final data = provider.dashboardData;
    final accounts = provider.accounts;

    final numberFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Net balance visual board
          Card(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).primaryColor.withOpacity(0.8),
                    Theme.of(context).primaryColor.withOpacity(0.4),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Toplam Net Bakiye',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    numberFormat.format(data?.remaining ?? 0.0),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildBalanceItem('Gelir', numberFormat.format(data?.monthlyIncome ?? 0.0), Icons.arrow_upward, Colors.greenAccent),
                      _buildBalanceItem('Gider', numberFormat.format(data?.monthlyExpense ?? 0.0), Icons.arrow_downward, Colors.redAccent),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Accounts Horizontal Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hesaplarım / Varlıklarım',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _currentIndex = 1; // Switch to Accounts Tab
                  });
                },
                child: const Text('Tümünü Gör'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          accounts.isEmpty
              ? _buildEmptyState('Kayıtlı hesap bulunamadı.', 'Yeni hesap oluşturmak için hesaplarım sekmesini kullanın.')
              : SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: accounts.length,
                    itemBuilder: (ctx, idx) => _buildAccountSliderCard(accounts[idx], numberFormat),
                  ),
                ),
          const SizedBox(height: 24),

          // Budget warnings
          if (data != null && data.budgetWarnings.isNotEmpty) ...[
            Text(
              'Bütçe Uyarıları',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.amber[600]),
            ),
            const SizedBox(height: 8),
            ...data.budgetWarnings.map((warning) => _buildBudgetWarningCard(warning, numberFormat)),
            const SizedBox(height: 24),
          ],

          // Recent Transactions List
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Son İşlemler',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 8),
          data == null || data.recentTransactions.isEmpty
              ? _buildEmptyState('Henüz bir işlem kaydedilmedi.', 'İşlem eklemek için "+" butonuna dokunun.')
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: data.recentTransactions.length,
                  separatorBuilder: (ctx, idx) => const Divider(color: Color(0xFF334155), height: 1),
                  itemBuilder: (ctx, idx) => _buildTransactionItem(data.recentTransactions[idx], numberFormat),
                ),
          const SizedBox(height: 64), // Offset for floating button
        ],
      ),
    );
  }

  Widget _buildBalanceItem(String title, String amount, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white24,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(amount, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildAccountSliderCard(Account account, NumberFormat format) {
    IconData getAccountIcon(String type) {
      switch (type) {
        case 'BANK': return Icons.account_balance;
        case 'CREDIT_CARD': return Icons.credit_card;
        case 'PAPARA': return Icons.account_balance_wallet_outlined;
        case 'INVESTMENT': return Icons.trending_up;
        default: return Icons.money;
      }
    }

    return Container(
      width: 170,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(getAccountIcon(account.type), color: Theme.of(context).primaryColor),
                  Text(
                    account.type,
                    style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, overflow: TextOverflow.ellipsis),
                  ),
                  Text(
                    format.format(account.balance),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBudgetWarningCard(BudgetWarning warning, NumberFormat format) {
    final double percent = warning.spent / warning.limit;
    final displayPercent = (percent * 100).toStringAsFixed(0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.warning_amber, color: Colors.orange),
                    const SizedBox(width: 8),
                    Text(
                      warning.categoryName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Text(
                  '%$displayPercent aşıldı',
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percent > 1.0 ? 1.0 : percent,
                backgroundColor: const Color(0xFF1E293B),
                color: Colors.red,
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Harcama: ${format.format(warning.spent)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  'Bütçe Limiti: ${format.format(warning.limit)}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showTransactionDetails(Transaction tx, NumberFormat format) {
    final isExpense = tx.type == 'EXPENSE';
    final isIncome = tx.type == 'INCOME';

    Color getAmountColor() {
      if (isIncome) return Colors.greenAccent;
      if (isExpense) return Colors.redAccent;
      return Colors.blueAccent;
    }

    String getSign() {
      if (isIncome) return '+';
      if (isExpense) return '-';
      return '';
    }

    String getTypeName() {
      if (isIncome) return 'Gelir';
      if (isExpense) return 'Gider';
      return 'Transfer';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'İşlem Detayı',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Amount banner
              Center(
                child: Column(
                  children: [
                    Text(
                      '${getSign()}${format.format(tx.amount)}',
                      style: TextStyle(
                        color: getAmountColor(),
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      getTypeName(),
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Divider(color: Color(0xFF334155), height: 32),
              
              // Key-value rows
              _buildDetailRow('Açıklama / İşyeri', tx.description),
              const SizedBox(height: 12),
              _buildDetailRow('Tarih', tx.transactionDate),
              const SizedBox(height: 12),
              if (tx.type == 'TRANSFER') ...[
                _buildDetailRow('Kaynak Hesap', tx.accountName),
                const SizedBox(height: 12),
                _buildDetailRow('Hedef Hesap', tx.targetAccountName ?? '-'),
              ] else ...[
                _buildDetailRow('Hesap', tx.accountName),
                const SizedBox(height: 12),
                _buildDetailRow('Kategori', tx.categoryName ?? 'Kategorisiz'),
              ],
              
              // Receipt Section if available
              if (tx.receiptUrl != null) ...[
                const Divider(color: Color(0xFF334155), height: 32),
                const Text(
                  'Fiş / Fatura Fotoğrafı',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 220,
                    width: double.infinity,
                    color: const Color(0xFF0F172A),
                    child: Image.network(
                      '${ApiClient.baseUrl}${tx.receiptUrl}',
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.broken_image, color: Colors.grey, size: 48),
                              SizedBox(height: 8),
                              Text('Görsel yüklenemedi', style: TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionItem(Transaction tx, NumberFormat format) {
    final isExpense = tx.type == 'EXPENSE';
    final isIncome = tx.type == 'INCOME';

    Color getAmountColor() {
      if (isIncome) return Colors.greenAccent;
      if (isExpense) return Colors.redAccent;
      return Colors.blueAccent;
    }

    String getSign() {
      if (isIncome) return '+';
      if (isExpense) return '-';
      return '';
    }

    Color categoryColor = Colors.grey;
    if (tx.categoryColor != null) {
      try {
        categoryColor = Color(int.parse(tx.categoryColor!.replaceFirst('#', 'FF'), radix: 16));
      } catch (_) {}
    }

    IconData getIcon(String? iconKey) {
      switch (iconKey) {
        case 'local_cafe': return Icons.local_cafe;
        case 'shopping_cart': return Icons.shopping_cart;
        case 'directions_bus': return Icons.directions_bus;
        case 'restaurant': return Icons.restaurant;
        case 'movie': return Icons.movie;
        case 'medical_services': return Icons.medical_services;
        case 'school': return Icons.school;
        case 'sports_esports': return Icons.sports_esports;
        case 'flight': return Icons.flight;
        default: return Icons.category;
      }
    }

    return InkWell(
      onTap: () => _showTransactionDetails(tx, format),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: categoryColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                tx.type == 'TRANSFER' ? Icons.swap_horiz : getIcon(tx.categoryIcon),
                color: tx.type == 'TRANSFER' ? Colors.blueAccent : categoryColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.description,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tx.type == 'TRANSFER' 
                      ? '${tx.accountName} ➔ ${tx.targetAccountName}'
                      : '${tx.accountName} • ${tx.categoryName ?? "Kategorisiz"}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${getSign()}${format.format(tx.amount)}',
                  style: TextStyle(
                    color: getAmountColor(),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tx.transactionDate,
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 48, color: Colors.grey[600]),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
