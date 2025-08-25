import 'package:flutter/material.dart';

class ProjectsPage extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String userId;

  const ProjectsPage({super.key, required this.userData, required this.userId});

  @override
  Widget build(BuildContext context) {
    final projects = userData['projects'] as List<dynamic>? ?? [];
    
    return projects.isEmpty
        ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.folder_open, size: 64, color: Color(0xFF94a3b8)),
                SizedBox(height: 16),
                Text('Henüz proje yok', 
                  style: TextStyle(color: Color(0xFF94a3b8), fontSize: 16)),
                SizedBox(height: 8),
                Text('Projeler web uygulamasından eklenir',
                  style: TextStyle(color: Color(0xFF475569), fontSize: 14)),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1e293b),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF667eea).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.folder, color: Color(0xFF667eea)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(project['name'] ?? 'Proje adı yok',
                            style: const TextStyle(
                              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    if (project['description'] != null) ...[
                      const SizedBox(height: 12),
                      Text(project['description'],
                        style: const TextStyle(color: Color(0xFF94a3b8), fontSize: 14, height: 1.5)),
                    ],
                  ],
                ),
              );
            },
          );
  }
}

class BudgetPage extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String userId;

  const BudgetPage({super.key, required this.userData, required this.userId});

  @override
  Widget build(BuildContext context) {
    final budget = userData['budget'] as Map<String, dynamic>? ?? {};
    final income = budget['income'] as num? ?? 0;
    final expenses = budget['expenses'] as num? ?? 0;
    final balance = budget['balance'] as num? ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildBudgetCard('Toplam Gelir', '₺${income.toStringAsFixed(2)}', 
            Icons.trending_up, const Color(0xFF10b981)),
          const SizedBox(height: 16),
          _buildBudgetCard('Toplam Gider', '₺${expenses.toStringAsFixed(2)}', 
            Icons.trending_down, const Color(0xFFef4444)),
          const SizedBox(height: 16),
          _buildBudgetCard('Bakiye', '₺${balance.toStringAsFixed(2)}', 
            Icons.account_balance_wallet, 
            balance >= 0 ? const Color(0xFF667eea) : const Color(0xFFef4444)),
        ],
      ),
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
              color: color.withOpacity(0.2),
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
}

class ProfilePage extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String userId;

  const ProfilePage({super.key, required this.userData, required this.userId});

  @override
  Widget build(BuildContext context) {
    final profile = userData['profile'] as Map<String, dynamic>? ?? {};

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Profile Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(profile['name'] ?? 'Kullanıcı',
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                if (profile['email'] != null) ...[
                  const SizedBox(height: 4),
                  Text(profile['email'], style: const TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Profile Info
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
                    Icon(Icons.info_outline, color: Color(0xFF667eea), size: 20),
                    SizedBox(width: 8),
                    Text('Profil Bilgileri', 
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 20),
                _buildProfileRow('User ID', userId),
                if (profile['name'] != null) _buildProfileRow('İsim', profile['name']),
                if (profile['email'] != null) _buildProfileRow('Email', profile['email']),
                if (profile['phone'] != null) _buildProfileRow('Telefon', profile['phone']),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100,
            child: Text('$label:', 
              style: const TextStyle(color: Color(0xFF94a3b8), fontSize: 14, fontWeight: FontWeight.w500))),
          const SizedBox(width: 12),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 14))),
        ],
      ),
    );
  }
}