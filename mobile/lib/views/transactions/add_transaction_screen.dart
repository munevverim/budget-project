import 'dart:async';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/dashboard_provider.dart';
import '../../models/category.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _selectedType = 'EXPENSE'; // EXPENSE, INCOME, TRANSFER
  int? _selectedAccountId;
  int? _selectedTargetAccountId; // For TRANSFER only
  int? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();

  Timer? _debounce;
  bool _isAiPredicting = false;
  Category? _predictedCategory;

  XFile? _selectedImage;
  List<int>? _imageBytes;
  String? _imageName;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await showModalBottomSheet<XFile?>(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.white),
              title: const Text('Galeriden Seç', style: TextStyle(color: Colors.white)),
              onTap: () async {
                final XFile? img = await picker.pickImage(source: ImageSource.gallery);
                if (ctx.mounted) Navigator.of(ctx).pop(img);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.white),
              title: const Text('Fotoğraf Çek', style: TextStyle(color: Colors.white)),
              onTap: () async {
                final XFile? img = await picker.pickImage(source: ImageSource.camera);
                if (ctx.mounted) Navigator.of(ctx).pop(img);
              },
            ),
          ],
        ),
      ),
    );

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _selectedImage = image;
        _imageBytes = bytes;
        _imageName = image.name;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<DashboardProvider>(context, listen: false);
    if (provider.accounts.isNotEmpty) {
      _selectedAccountId = provider.accounts.first.id;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onDescriptionChanged(String text) {
    if (_selectedType != 'EXPENSE') return;
    
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    
    _debounce = Timer(const Duration(milliseconds: 600), () async {
      if (text.trim().length > 2) {
        setState(() {
          _isAiPredicting = true;
          _predictedCategory = null;
        });

        final predicted = await Provider.of<DashboardProvider>(context, listen: false)
            .predictCategory(text.trim());

        if (predicted != null && mounted) {
          setState(() {
            _selectedCategoryId = predicted.id;
            _predictedCategory = predicted;
          });
        }
        
        setState(() {
          _isAiPredicting = false;
        });
      }
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAccountId == null) return;
    if (_selectedType != 'TRANSFER' && _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen bir kategori seçin.')),
      );
      return;
    }
    if (_selectedType == 'TRANSFER' && _selectedTargetAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen hedef hesabı seçin.')),
      );
      return;
    }

    final provider = Provider.of<DashboardProvider>(context, listen: false);
    final success = await provider.createTransaction(
      accountId: _selectedAccountId!,
      type: _selectedType,
      amount: double.tryParse(_amountController.text) ?? 0.0,
      description: _descriptionController.text.trim(),
      transactionDate: DateFormat('yyyy-MM-dd').format(_selectedDate),
      categoryId: _selectedType == 'TRANSFER' ? 0 : _selectedCategoryId!,
      targetAccountId: _selectedType == 'TRANSFER' ? _selectedTargetAccountId : null,
      imageBytes: _imageBytes,
      imageName: _imageName,
    );

    if (success && mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('İşlem başarıyla eklendi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'İşlem eklenemedi.'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DashboardProvider>(context);
    final accounts = provider.accounts;
    final categories = provider.categories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('İşlem Ekle'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Transaction Type Selector (Expense, Income, Transfer)
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    _buildTypeButton('EXPENSE', 'Gider', Colors.redAccent),
                    _buildTypeButton('INCOME', 'Gelir', Colors.greenAccent),
                    _buildTypeButton('TRANSFER', 'Transfer', Colors.blueAccent),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Source Account
              DropdownButtonFormField<int>(
                value: _selectedAccountId,
                decoration: InputDecoration(
                  labelText: _selectedType == 'TRANSFER' ? 'Kaynak Hesap' : 'Hesap',
                  prefixIcon: const Icon(Icons.account_balance),
                ),
                dropdownColor: const Color(0xFF1E293B),
                items: accounts.map((account) {
                  return DropdownMenuItem(
                    value: account.id,
                    child: Text('${account.name} (${account.currency})'),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedAccountId = val;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Target Account (For Transfer Only)
              if (_selectedType == 'TRANSFER') ...[
                DropdownButtonFormField<int>(
                  value: _selectedTargetAccountId,
                  decoration: const InputDecoration(
                    labelText: 'Hedef Hesap',
                    prefixIcon: Icon(Icons.account_balance),
                  ),
                  dropdownColor: const Color(0xFF1E293B),
                  items: accounts
                      .where((account) => account.id != _selectedAccountId)
                      .map((account) {
                    return DropdownMenuItem(
                      value: account.id,
                      child: Text('${account.name} (${account.currency})'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedTargetAccountId = val;
                    });
                  },
                ),
                const SizedBox(height: 16),
              ],

              // Amount
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  labelText: 'Tutar',
                  prefixIcon: Icon(Icons.monetization_on_outlined),
                  hintText: '0.00',
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Lütfen bir tutar girin.';
                  final amount = double.tryParse(val);
                  if (amount == null || amount <= 0) return 'Tutar sıfırdan büyük olmalıdır.';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Açıklama / İşyeri',
                  prefixIcon: const Icon(Icons.edit_note),
                  hintText: 'Market alışverişi, Starbucks vb.',
                  suffixIcon: _isAiPredicting
                      ? const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                ),
                onChanged: _onDescriptionChanged,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Açıklama boş bırakılamaz.';
                  return null;
                },
              ),
              const SizedBox(height: 8),

              // AI category auto predict feedback badge
              if (_predictedCategory != null && _selectedType == 'EXPENSE')
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome, color: Theme.of(context).primaryColor, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Yapay Zeka tahmini: "${_predictedCategory!.name}" otomatik seçildi',
                        style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),

              // Category Selector (If not a transfer)
              if (_selectedType != 'TRANSFER') ...[
                DropdownButtonFormField<int>(
                  value: _selectedCategoryId,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  dropdownColor: const Color(0xFF1E293B),
                  items: categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat.id,
                      child: Text(cat.name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedCategoryId = val;
                      _predictedCategory = null; // Clear AI highlight if manual override
                    });
                  },
                ),
                const SizedBox(height: 16),
              ],

              // Transaction Date
              InkWell(
                onTap: _selectDate,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, color: Colors.grey),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('İşlem Tarihi', style: TextStyle(color: Colors.grey, fontSize: 11)),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('dd MMMM yyyy', 'tr_TR').format(_selectedDate),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_drop_down, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              
              // Fiş/Fatura Fotoğrafı (Opsiyonel)
              const SizedBox(height: 24),
              Text(
                'Fiş / Fatura Fotoğrafı (Opsiyonel)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (_selectedImage == null)
                InkWell(
                  onTap: _pickImage,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF334155), style: BorderStyle.solid),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.add_a_photo_outlined, size: 36, color: Theme.of(context).primaryColor),
                        const SizedBox(height: 8),
                        const Text(
                          'Fotoğraf Ekle (Galeri veya Kamera)',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Stack(
                  children: [
                    Container(
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: kIsWeb
                            ? Image.network(
                                _selectedImage!.path,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                File(_selectedImage!.path),
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        backgroundColor: Colors.black54,
                        radius: 18,
                        child: IconButton(
                          icon: const Icon(Icons.close, size: 18, color: Colors.white),
                          onPressed: () {
                            setState(() {
                              _selectedImage = null;
                              _imageBytes = null;
                              _imageName = null;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 32),

              // Submit Button
              ElevatedButton(
                onPressed: provider.isLoading ? null : _submit,
                child: provider.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeButton(String type, String title, Color activeColor) {
    final bool isSelected = _selectedType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedType = type;
            _predictedCategory = null;
            if (type == 'TRANSFER') {
              _selectedCategoryId = null;
            }
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? activeColor.withOpacity(0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isSelected ? Border.all(color: activeColor, width: 1.5) : null,
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? activeColor : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
