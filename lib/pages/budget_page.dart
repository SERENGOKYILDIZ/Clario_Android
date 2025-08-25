import 'package:flutter/material.dart';
import '../widgets/budget_manager_dialog.dart';
import '../models/app_models.dart';

class BudgetPage extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String userId;

  const BudgetPage({super.key, required this.userData, required this.userId});

  void _showBudgetManager(BuildContext context) {
    final budgetData = userData['budget'] as Map<String, dynamic>? ?? {};
    final currentBudget = Budget.fromMap(budgetData);
    
    showDialog(
      context: context,
      builder: (context) => BudgetManagerDialog(
        userId: userId,
        currentBudget: currentBudget,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budget = userData['budget'] as Map<String, dynamic>? ?? {};
    final income = budget['income'] as num? ?? 0;
    final expenses = budget['expenses'] as num? ?? 0;
    final balance = budget['balance'] as num? ?? 0;
    final transactions = budget['transactions'] as List<dynamic>? ?? [];

    return Column(
      children: [
        // Header with manage button
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Color(0xFF1e293b),
            border: Border(
              bottom: BorderSide(color: Color(0xFF334155), width: 0.5),
            ),
          ),
          child: Row(
            children: [
              const Text(
                'Bütçe Yönetimi',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              FloatingActionButton(
                mini: true,
                onPressed: () => _showBudgetManager(context),
                backgroundColor: const Color(0xFF667eea),
                child: const Icon(Icons.edit, color: Colors.white),
              ),
            ],
          ),
        ),
        
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Budget Summary Cards
                _buildBudgetCard('Toplam Gelir', '₺${income.toStringAsFixed(2)}', 
                  Icons.trending_up, const Color(0xFF10b981)),
                const SizedBox(height: 16),
                _buildBudgetCard('Toplam Gider', '₺${expenses.toStringAsFixed(2)}', 
                  Icons.trending_down, const Color(0xFFef4444)),
                const SizedBox(height: 16),
                _buildBudgetCard('Bakiye', '₺${balance.toStringAsFixed(2)}', 
                  Icons.account_balance_wallet, 
                  balance >= 0 ? const Color(0xFF667eea) : const Color(0xFFef4444)),
                const SizedBox(height: 24),
                
                // Recent Transactions
                if (transactions.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1e293b),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.history, color: Color(0xFF667eea), size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Son İşlemler',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ...transactions.take(5).map((transaction) => 
                          _buildTransactionItem(transaction)),
                      ],
                    ),
                  ),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1e293b),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.receipt_long,
                          size: 64,
                          color: Color(0xFF94a3b8),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Henüz işlem yok',
                          style: TextStyle(
                            color: Color(0xFF94a3b8),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Yönet butonuna tıklayarak işlemler ekleyebilirsiniz',
                          style: TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBudgetCard(String title, String amount, IconData icon, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Color(0xFF94a3b8), fontSize: 14)),
                const SizedBox(height: 4),
                Text(amount, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> transaction) {
    final isIncome = transaction['type'] == 'income';
    final amount = transaction['amount'] as num? ?? 0;
    final description = transaction['description'] as String? ?? 'İşlem';
    final category = transaction['category'] as String? ?? 'Genel';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF334155),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            isIncome ? Icons.add_circle : Icons.remove_circle,
            color: isIncome ? Colors.green : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  category,
                  style: const TextStyle(
                    color: Color(0xFF94a3b8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${isIncome ? "+" : "-"}₺${amount.toStringAsFixed(2)}',
            style: TextStyle(
              color: isIncome ? Colors.green : Colors.red,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}