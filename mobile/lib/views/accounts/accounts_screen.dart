import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/dashboard_provider.dart';
import '../../models/account.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController(text: '0');
  
  String _selectedType = 'CASH';
  String _selectedCurrency = 'TRY';

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _showAddAccountSheet() {
    _nameController.clear();
    _balanceController.text = '0';
    _selectedType = 'CASH';
    _selectedCurrency = 'TRY';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 24,
                left: 20,
                right: 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Yeni Hesap Ekle',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.of(context).pop(),
                          )
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Name Field
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Hesap Adı',
                          hintText: 'Maaş Hesabı, Nakit Cüzdan vb.',
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Lütfen bir hesap adı girin.';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Account Type Selection
                      DropdownButtonFormField<String>(
                        value: _selectedType,
                        decoration: const InputDecoration(labelText: 'Hesap Türü'),
                        dropdownColor: const Color(0xFF1E293B),
                        items: const [
                          DropdownMenuItem(value: 'CASH', child: Text('💵 Nakit Cüzdan')),
                          DropdownMenuItem(value: 'BANK', child: Text('🏦 Banka Hesabı')),
                          DropdownMenuItem(value: 'CREDIT_CARD', child: Text('💳 Kredi Kartı')),
                          DropdownMenuItem(value: 'PAPARA', child: Text('📱 Papara Cüzdan')),
                          DropdownMenuItem(value: 'INVESTMENT', child: Text('📈 Yatırım Hesabı')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() {
                              _selectedType = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Balance & Currency
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: _balanceController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Mevcut Bakiye',
                              ),
                              validator: (val) {
                                if (val == null || val.isEmpty) return 'Bakiye girin.';
                                if (double.tryParse(val) == null) return 'Sayı girin.';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              value: _selectedCurrency,
                              decoration: const InputDecoration(labelText: 'Para Birimi'),
                              dropdownColor: const Color(0xFF1E293B),
                              items: const [
                                DropdownMenuItem(value: 'TRY', child: Text('TRY (₺)')),
                                DropdownMenuItem(value: 'USD', child: Text('USD (\$)')),
                                DropdownMenuItem(value: 'EUR', child: Text('EUR (€)')),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() {
                                    _selectedCurrency = val;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Submit Button
                      ElevatedButton(
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;
                          
                          final provider = Provider.of<DashboardProvider>(context, listen: false);
                          final success = await provider.createAccount(
                            _nameController.text.trim(),
                            _selectedType,
                            double.tryParse(_balanceController.text) ?? 0.0,
                            _selectedCurrency,
                          );

                          if (success && mounted) {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Hesap başarıyla eklendi.'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                        child: const Text('Hesabı Kaydet'),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DashboardProvider>(context);
    final accounts = provider.accounts;

    final numberFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Hesaplarım',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: _showAddAccountSheet,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Ekle', style: TextStyle(fontSize: 14)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: accounts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.account_balance_wallet_outlined, size: 64, color: Colors.grey[600]),
                          const SizedBox(height: 12),
                          const Text('Henüz eklenmiş hesap yok.', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          const Text('Varlıklarınızı takip etmek için yukarıdan ekleyin.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: accounts.length,
                      itemBuilder: (ctx, idx) {
                        return _buildAccountTile(accounts[idx], numberFormat);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountTile(Account account, NumberFormat format) {
    IconData getAccountIcon(String type) {
      switch (type) {
        case 'BANK': return Icons.account_balance;
        case 'CREDIT_CARD': return Icons.credit_card;
        case 'PAPARA': return Icons.account_balance_wallet_outlined;
        case 'INVESTMENT': return Icons.trending_up;
        default: return Icons.money;
      }
    }

    String getTypeName(String type) {
      switch (type) {
        case 'BANK': return 'Banka Hesabı';
        case 'CREDIT_CARD': return 'Kredi Kartı';
        case 'PAPARA': return 'Papara Cüzdan';
        case 'INVESTMENT': return 'Yatırım Hesabı';
        default: return 'Nakit Cüzdan';
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(getAccountIcon(account.type), color: Theme.of(context).primaryColor),
        ),
        title: Text(
          account.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          getTypeName(account.type),
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
        trailing: Text(
          format.format(account.balance),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
    );
  }
}
