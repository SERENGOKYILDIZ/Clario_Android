import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ClarioApp());
}

class ClarioApp extends StatelessWidget {
  const ClarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clario - User Data Viewer',
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('tr'),
        Locale('en'),
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF667eea),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0f172a),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF0f172a),
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF667eea),
              ),
            ),
          );
        }
        
        if (snapshot.hasData) {
          // User is signed in - show user data
          return UserDataViewer(userId: snapshot.data!.uid);
        }
        
        // User is not signed in - show login
        return const LoginPage();
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _signIn() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Lütfen email ve şifre girin';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } catch (e) {
      setState(() {
        if (e.toString().contains('user-not-found')) {
          _errorMessage = 'Bu email adresi ile kayıtlı kullanıcı bulunamadı';
        } else if (e.toString().contains('wrong-password')) {
          _errorMessage = 'Hatalı şifre';
        } else if (e.toString().contains('invalid-email')) {
          _errorMessage = 'Geçersiz email adresi';
        } else if (e.toString().contains('too-many-requests')) {
          _errorMessage = 'Çok fazla hatalı deneme. Lütfen daha sonra tekrar deneyin';
        } else {
          _errorMessage = 'Giriş hatası: ${e.toString()}';
        }
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0f172a),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: const Color(0xFF1e293b),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.person,
                size: 64,
                color: Color(0xFF667eea),
              ),
              const SizedBox(height: 24),
              const Text(
                'Clario Giriş',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _emailController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Email',
                  labelStyle: const TextStyle(color: Color(0xFF94a3b8)),
                  filled: true,
                  fillColor: const Color(0xFF334155),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Şifre',
                  labelStyle: const TextStyle(color: Color(0xFF94a3b8)),
                  filled: true,
                  fillColor: const Color(0xFF334155),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _signIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF667eea),
                    foregroundColor: Colors.white,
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
                      : const Text('Giriş Yap'),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 14,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}

class UserDataViewer extends StatelessWidget {
  final String userId;

  const UserDataViewer({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0f172a),
      appBar: AppBar(
        title: const Text(
          'User Data Viewer',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF1e293b),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('user_data')
            .doc(userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF667eea),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Hata: ${snapshot.error}',
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.folder_open,
                    size: 64,
                    color: Color(0xFF94a3b8),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Bu kullanıcı için veri bulunamadı',
                    style: TextStyle(
                      color: Color(0xFF94a3b8),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'User ID: $userId',
                    style: const TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          return UserDataDisplay(data: data, userId: userId);
        },
      ),
    );
  }
}

class UserDataDisplay extends StatelessWidget {
  final Map<String, dynamic> data;
  final String userId;

  const UserDataDisplay({super.key, required this.data, required this.userId});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Info Card
          _buildInfoCard(
            'Kullanıcı Bilgileri',
            Icons.person,
            [
              _buildInfoRow('User ID', userId),
              if (data['profile'] != null) ...
                _buildProfileInfo(data['profile']),
            ],
          ),
          const SizedBox(height: 16),
          
          // Tasks Card
          if (data['tasks'] != null)
            _buildTasksCard(data['tasks']),
          const SizedBox(height: 16),
          
          // Projects Card
          if (data['projects'] != null)
            _buildProjectsCard(data['projects']),
          const SizedBox(height: 16),
          
          // Budget Card
          if (data['budget'] != null)
            _buildBudgetCard(data['budget']),
          const SizedBox(height: 16),
          
          // Raw Data Card
          _buildRawDataCard(data),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, IconData icon, List<Widget> children) {
    return Container(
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
          Row(
            children: [
              Icon(icon, color: const Color(0xFF667eea), size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  List<Widget> _buildProfileInfo(Map<String, dynamic> profile) {
    return [
      _buildInfoRow('İsim', profile['name'] ?? 'Belirtilmemiş'),
      _buildInfoRow('Email', profile['email'] ?? 'Belirtilmemiş'),
      if (profile['phone'] != null)
        _buildInfoRow('Telefon', profile['phone']),
      if (profile['createdAt'] != null)
        _buildInfoRow('Oluşturulma', _formatTimestamp(profile['createdAt'])),
    ];
  }

  Widget _buildTasksCard(List<dynamic> tasks) {
    return _buildInfoCard(
      'Görevler (${tasks.length})',
      Icons.task,
      [
        ...tasks.take(5).map((task) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF334155),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _getPriorityColor(task['priority']),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task['title'] ?? 'Başlık yok',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (task['description'] != null)
                      Text(
                        task['description'],
                        style: const TextStyle(
                          color: Color(0xFF94a3b8),
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(task['status']).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  task['status'] ?? 'unknown',
                  style: TextStyle(
                    color: _getStatusColor(task['status']),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        )),
        if (tasks.length > 5)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '+ ${tasks.length - 5} görev daha',
              style: const TextStyle(
                color: Color(0xFF94a3b8),
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProjectsCard(List<dynamic> projects) {
    return _buildInfoCard(
      'Projeler (${projects.length})',
      Icons.folder,
      [
        ...projects.take(3).map((project) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF334155),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                project['name'] ?? 'Proje adı yok',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (project['description'] != null) ...[
                const SizedBox(height: 4),
                Text(
                  project['description'],
                  style: const TextStyle(
                    color: Color(0xFF94a3b8),
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (project['progress'] != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (project['progress'] as num).toDouble(),
                        backgroundColor: const Color(0xFF475569),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF667eea),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${((project['progress'] as num) * 100).toInt()}%',
                      style: const TextStyle(
                        color: Color(0xFF667eea),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        )),
        if (projects.length > 3)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '+ ${projects.length - 3} proje daha',
              style: const TextStyle(
                color: Color(0xFF94a3b8),
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBudgetCard(Map<String, dynamic> budget) {
    return _buildInfoCard(
      'Bütçe',
      Icons.account_balance_wallet,
      [
        if (budget['income'] != null)
          _buildInfoRow('Gelir', '₺${budget['income']?.toString() ?? '0'}'),
        if (budget['expenses'] != null)
          _buildInfoRow('Gider', '₺${budget['expenses']?.toString() ?? '0'}'),
        if (budget['balance'] != null)
          _buildInfoRow('Bakiye', '₺${budget['balance']?.toString() ?? '0'}'),
      ],
    );
  }

  Widget _buildRawDataCard(Map<String, dynamic> data) {
    return _buildInfoCard(
      'Ham Veri (JSON)',
      Icons.code,
      [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF334155),
            borderRadius: BorderRadius.circular(8),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              _formatJson(data),
              style: const TextStyle(
                color: Color(0xFF94a3b8),
                fontSize: 11,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Color(0xFF94a3b8),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(dynamic priority) {
    switch (priority?.toString().toLowerCase()) {
      case 'high':
      case 'yüksek':
        return Colors.red;
      case 'medium':
      case 'orta':
        return Colors.orange;
      case 'low':
      case 'düşük':
        return Colors.green;
      default:
        return const Color(0xFF94a3b8);
    }
  }

  Color _getStatusColor(dynamic status) {
    switch (status?.toString().toLowerCase()) {
      case 'completed':
      case 'tamamlandı':
        return Colors.green;
      case 'in_progress':
      case 'devam_ediyor':
        return Colors.blue;
      case 'pending':
      case 'bekliyor':
        return Colors.orange;
      default:
        return const Color(0xFF94a3b8);
    }
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Belirtilmemiş';
    
    try {
      if (timestamp is Timestamp) {
        final date = timestamp.toDate();
        return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
      }
      return timestamp.toString();
    } catch (e) {
      return 'Geçersiz tarih';
    }
  }

  String _formatJson(Map<String, dynamic> data) {
    try {
      // Simple JSON formatting for display
      final buffer = StringBuffer();
      buffer.writeln('{');
      
      data.forEach((key, value) {
        buffer.write('  "$key": ');
        if (value is String) {
          buffer.write('"$value"');
        } else if (value is List) {
          buffer.write('[...${value.length} items]');
        } else if (value is Map) {
          buffer.write('{...${value.length} fields}');
        } else {
          buffer.write(value.toString());
        }
        buffer.writeln(',');
      });
      
      buffer.writeln('}');
      return buffer.toString();
    } catch (e) {
      return data.toString();
    }
  }
}