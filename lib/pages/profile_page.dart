import 'package:flutter/material.dart';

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