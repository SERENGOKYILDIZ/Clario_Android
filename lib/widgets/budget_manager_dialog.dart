import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/app_models.dart';

class BudgetManagerDialog extends StatefulWidget {
  final String userId;
  final Budget? currentBudget;

  const BudgetManagerDialog({
    super.key, 
    required this.userId,
    this.currentBudget,
  });

  @override
  State<BudgetManagerDialog> createState() => _BudgetManagerDialogState();
}

class _BudgetManagerDialogState extends State<BudgetManagerDialog> 
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Simple Budget Fields
  final _incomeController = TextEditingController();
  final _expensesController = TextEditingController();
  
  // Transaction Fields
  final _transactionTitleController = TextEditingController();
  final _transactionAmountController = TextEditingController();
  String _transactionType = 'income';
  String _transactionCategory = 'salary';
  
  bool _isLoading = false;

  final List<Map<String, String>> _transactionTypes = [
    {'value': 'income', 'label': 'Gelir'},
    {'value': 'expense', 'label': 'Gider'},
  ];

  final List<Map<String, String>> _categories = [
    {'value': 'salary', 'label': 'Maaş'},
    {'value': 'food', 'label': 'Yiyecek'},
    {'value': 'transport', 'label': 'Ulaşım'},
    {'value': 'entertainment', 'label': 'Eğlence'},
    {'value': 'bills', 'label': 'Faturalar'},
    {'value': 'shopping', 'label': 'Alışveriş'},
    {'value': 'health', 'label': 'Sağlık'},
    {'value': 'education', 'label': 'Eğitim'},
    {'value': 'other', 'label': 'Diğer'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    if (widget.currentBudget != null) {
      _incomeController.text = widget.currentBudget!.income.toString();
      _expensesController.text = widget.currentBudget!.expenses.toString();
    }
  }

  Future<void> _updateBudget() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final income = double.tryParse(_incomeController.text) ?? 0.0;
      final expenses = double.tryParse(_expensesController.text) ?? 0.0;
      final balance = income - expenses;

      final budget = Budget(
        income: income,
        expenses: expenses,
        balance: balance,
        updatedAt: DateTime.now(),
      );

      await FirebaseService.updateBudget(widget.userId, budget);

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bütçe başarıyla güncellendi!'),
          backgroundColor: Color(0xFF10b981),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hata: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _addTransaction() async {
    if (_transactionTitleController.text.trim().isEmpty ||
        _transactionAmountController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen tüm alanları doldurun'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final amount = double.tryParse(_transactionAmountController.text) ?? 0.0;
      
      final transaction = {
        'title': _transactionTitleController.text.trim(),
        'amount': amount,
        'type': _transactionType,
        'category': _transactionCategory,
        'date': DateTime.now().toIso8601String(),
      };

      await FirebaseService.addBudgetTransaction(widget.userId, transaction);

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('İşlem başarıyla eklendi!'),
          backgroundColor: Color(0xFF10b981),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hata: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1e293b),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet,
                  color: Color(0xFF667eea),
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Bütçe Yönetimi',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close,
                    color: Color(0xFF94a3b8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Tab Bar
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF334155),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: const Color(0xFF667eea),
                  borderRadius: BorderRadius.circular(8),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF94a3b8),
                tabs: const [
                  Tab(text: 'Bütçe'),
                  Tab(text: 'İşlem Ekle'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildBudgetTab(),
                  _buildTransactionTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Income Field
          const Text(
            'Toplam Gelir (₺)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _incomeController,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '0.00',
              hintStyle: const TextStyle(color: Color(0xFF94a3b8)),
              filled: true,
              fillColor: const Color(0xFF334155),
              prefixIcon: const Icon(Icons.trending_up, color: Colors.green),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Expenses Field
          const Text(
            'Toplam Gider (₺)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _expensesController,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '0.00',
              hintStyle: const TextStyle(color: Color(0xFF94a3b8)),
              filled: true,
              fillColor: const Color(0xFF334155),
              prefixIcon: const Icon(Icons.trending_down, color: Colors.red),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Balance Preview
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF334155),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bakiye Önizlemesi',
                  style: TextStyle(
                    color: Color(0xFF94a3b8),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Builder(
                  builder: (context) {
                    final income = double.tryParse(_incomeController.text) ?? 0.0;
                    final expenses = double.tryParse(_expensesController.text) ?? 0.0;
                    final balance = income - expenses;
                    
                    return Text(
                      '₺${balance.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: balance >= 0 ? Colors.green : Colors.red,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Update Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _updateBudget,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667eea),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Bütçeyi Güncelle',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Transaction Title
          const Text(
            'İşlem Açıklaması',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _transactionTitleController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Örn: Market alışverişi',
              hintStyle: const TextStyle(color: Color(0xFF94a3b8)),
              filled: true,
              fillColor: const Color(0xFF334155),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Amount
          const Text(
            'Tutar (₺)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _transactionAmountController,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '0.00',
              hintStyle: const TextStyle(color: Color(0xFF94a3b8)),
              filled: true,
              fillColor: const Color(0xFF334155),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Type and Category Row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tür',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF334155),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<String>(
                        value: _transactionType,
                        isExpanded: true,
                        underline: const SizedBox(),
                        dropdownColor: const Color(0xFF334155),
                        style: const TextStyle(color: Colors.white),
                        items: _transactionTypes.map((type) {
                          return DropdownMenuItem<String>(
                            value: type['value'],
                            child: Text(type['label']!),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _transactionType = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kategori',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF334155),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<String>(
                        value: _transactionCategory,
                        isExpanded: true,
                        underline: const SizedBox(),
                        dropdownColor: const Color(0xFF334155),
                        style: const TextStyle(color: Colors.white),
                        items: _categories.map((category) {
                          return DropdownMenuItem<String>(
                            value: category['value'],
                            child: Text(category['label']!),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _transactionCategory = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Add Transaction Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _addTransaction,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667eea),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'İşlem Ekle',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _incomeController.dispose();
    _expensesController.dispose();
    _transactionTitleController.dispose();
    _transactionAmountController.dispose();
    super.dispose();
  }
}