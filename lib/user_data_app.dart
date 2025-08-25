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

class UserDataViewer extends StatefulWidget {
  final String userId;

  const UserDataViewer({super.key, required this.userId});

  @override
  State<UserDataViewer> createState() => _UserDataViewerState();
}

class _UserDataViewerState extends State<UserDataViewer> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  final List<Map<String, dynamic>> _menuItems = [
    {'icon': Icons.dashboard, 'title': 'Dashboard', 'label': 'Ana Sayfa'},
    {'icon': Icons.task_alt, 'title': 'Tasks', 'label': 'Görevler'},
    {'icon': Icons.folder, 'title': 'Projects', 'label': 'Projeler'},
    {'icon': Icons.account_balance_wallet, 'title': 'Budget', 'label': 'Bütçe'},
    {'icon': Icons.person, 'title': 'Profile', 'label': 'Profil'},
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_data')
          .doc(widget.userId)
          .snapshots(),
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

        final userData = snapshot.hasData && snapshot.data!.exists
            ? snapshot.data!.data() as Map<String, dynamic>
            : {};

        return Scaffold(
          backgroundColor: const Color(0xFF0f172a),
          appBar: AppBar(
            title: Text(
              _menuItems[_selectedIndex]['label'],
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            backgroundColor: const Color(0xFF1e293b),
            elevation: 0,
            actions: [
              IconButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: const Color(0xFF1e293b),
                      title: const Text(
                        'Çıkış Yap',
                        style: TextStyle(color: Colors.white),
                      ),
                      content: const Text(
                        'Uygulamadan çıkmak istediğinizden emin misiniz?',
                        style: TextStyle(color: Color(0xFF94a3b8)),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            'İptal',
                            style: TextStyle(color: Color(0xFF94a3b8)),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            Navigator.pop(context);
                            await FirebaseAuth.instance.signOut();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text(
                            'Çıkış Yap',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.logout, color: Colors.white),
              ),
            ],
          ),
          body: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            children: [
              DashboardPage(userData: userData, userId: widget.userId),
              TasksPage(userData: userData, userId: widget.userId),
              ProjectsPage(userData: userData, userId: widget.userId),
              BudgetPage(userData: userData, userId: widget.userId),
              ProfilePage(userData: userData, userId: widget.userId),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF1e293b),
              border: Border(
                top: BorderSide(color: Color(0xFF334155), width: 0.5),
              ),
            ),
            child: BottomNavigationBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
              selectedItemColor: const Color(0xFF667eea),
              unselectedItemColor: const Color(0xFF94a3b8),
              selectedFontSize: 12,
              unselectedFontSize: 12,
              items: _menuItems.map((item) => BottomNavigationBarItem(
                icon: Icon(item['icon']),
                label: item['label'],
              )).toList(),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

// Dashboard Page
class DashboardPage extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String userId;

  const DashboardPage({super.key, required this.userData, required this.userId});

  @override
  Widget build(BuildContext context) {
    final tasks = userData['tasks'] as List<dynamic>? ?? [];
    final projects = userData['projects'] as List<dynamic>? ?? [];
    final budget = userData['budget'] as Map<String, dynamic>? ?? {};
    
    final completedTasks = tasks.where((task) => 
      task['status']?.toString().toLowerCase() == 'completed' ||
      task['status']?.toString().toLowerCase() == 'tamamlandı'
    ).length;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hoş Geldiniz!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  userData['profile']?['name'] ?? 'Kullanıcı',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Bugün productive bir gün geçirmeniz dileğiyle!',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          // Stats Grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _buildStatCard(
                'Toplam Görev',
                tasks.length.toString(),
                Icons.task_alt,
                const Color(0xFF3b82f6),
              ),
              _buildStatCard(
                'Tamamlanan',
                completedTasks.toString(),
                Icons.check_circle,
                const Color(0xFF10b981),
              ),
              _buildStatCard(
                'Projeler',
                projects.length.toString(),
                Icons.folder,
                const Color(0xFF8b5cf6),
              ),
              _buildStatCard(
                'Bakiye',
                '₺${budget['balance']?.toString() ?? '0'}',
                Icons.account_balance_wallet,
                const Color(0xFFf59e0b),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Recent Tasks
          if (tasks.isNotEmpty) ..[
            const Text(
              'Son Görevler',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...tasks.take(3).map((task) => _buildTaskCard(task)),
          ],
          
          const SizedBox(height: 20),
          
          // Recent Projects
          if (projects.isNotEmpty) ..[
            const Text(
              'Son Projeler',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...projects.take(2).map((project) => _buildProjectCard(project)),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF94a3b8),
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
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
                if (task['description'] != null) ..[
                  const SizedBox(height: 4),
                  Text(
                    task['description'],
                    style: const TextStyle(
                      color: Color(0xFF94a3b8),
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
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
              task['status'] ?? 'bekliyor',
              style: TextStyle(
                color: _getStatusColor(task['status']),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectCard(Map<String, dynamic> project) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            project['name'] ?? 'Proje adı yok',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
          if (project['description'] != null) ..[
            const SizedBox(height: 8),
            Text(
              project['description'],
              style: const TextStyle(
                color: Color(0xFF94a3b8),
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (project['progress'] != null) ..[
            const SizedBox(height: 12),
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
}

// Add Task Dialog
class AddTaskDialog extends StatefulWidget {
  final String userId;

  const AddTaskDialog({super.key, required this.userId});

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedPriority = 'medium';
  String _selectedStatus = 'pending';
  bool _isLoading = false;

  final List<Map<String, String>> _priorities = [
    {'value': 'low', 'label': 'Düşük', 'color': 'green'},
    {'value': 'medium', 'label': 'Orta', 'color': 'orange'},
    {'value': 'high', 'label': 'Yüksek', 'color': 'red'},
  ];

  final List<Map<String, String>> _statuses = [
    {'value': 'pending', 'label': 'Bekliyor'},
    {'value': 'in_progress', 'label': 'Devam Ediyor'},
    {'value': 'completed', 'label': 'Tamamlandı'},
  ];

  Future<void> _addTask() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen görev başlığı girin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('user_data')
          .doc(widget.userId)
          .get();

      final userData = userDoc.data() as Map<String, dynamic>? ?? {};
      final currentTasks = List<Map<String, dynamic>>.from(userData['tasks'] ?? []);

      final newTask = {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        'priority': _selectedPriority,
        'status': _selectedStatus,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      currentTasks.add(newTask);

      await FirebaseFirestore.instance
          .collection('user_data')
          .doc(widget.userId)
          .update({'tasks': currentTasks});

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Görev başarıyla eklendi!'),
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
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.add_task,
                  color: Color(0xFF667eea),
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Yeni Görev Ekle',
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
            const SizedBox(height: 24),
            
            // Title Field
            const Text(
              'Görev Başlığı *',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Görev başlığını girin',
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
            
            // Description Field
            const Text(
              'Açıklama',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Görev açıklamasını girin (isteğe bağlı)',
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
            
            // Priority and Status Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Öncelik',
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
                          value: _selectedPriority,
                          isExpanded: true,
                          underline: const SizedBox(),
                          dropdownColor: const Color(0xFF334155),
                          style: const TextStyle(color: Colors.white),
                          items: _priorities.map((priority) {
                            return DropdownMenuItem<String>(
                              value: priority['value'],
                              child: Text(priority['label']!),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedPriority = value!;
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
                        'Durum',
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
                          value: _selectedStatus,
                          isExpanded: true,
                          underline: const SizedBox(),
                          dropdownColor: const Color(0xFF334155),
                          style: const TextStyle(color: Colors.white),
                          items: _statuses.map((status) {
                            return DropdownMenuItem<String>(
                              value: status['value'],
                              child: Text(status['label']!),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedStatus = value!;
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
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'İptal',
                      style: TextStyle(
                        color: Color(0xFF94a3b8),
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _addTask,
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
                            'Görev Ekle',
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
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

// Projects Page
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
                Icon(
                  Icons.folder_open,
                  size: 64,
                  color: Color(0xFF94a3b8),
                ),
                SizedBox(height: 16),
                Text(
                  'Henüz proje yok',
                  style: TextStyle(
                    color: Color(0xFF94a3b8),
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Projeler web uygulamasndan eklenir',
                  style: TextStyle(
                    color: Color(0xFF475569),
                    fontSize: 14,
                  ),
                ),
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
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF667eea).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.folder,
                            color: Color(0xFF667eea),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            project['name'] ?? 'Proje adı yok',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (project['description'] != null) ..[
                      const SizedBox(height: 12),
                      Text(
                        project['description'],
                        style: const TextStyle(
                          color: Color(0xFF94a3b8),
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                    if (project['progress'] != null) ..[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Text(
                            'İlerleme:',
                            style: TextStyle(
                              color: Color(0xFF94a3b8),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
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
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          );
  }
}

// Budget Page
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Budget Summary Cards
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 1,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 3.5,
            children: [
              _buildBudgetCard(
                'Toplam Gelir',
                '₺${income.toStringAsFixed(2)}',
                Icons.trending_up,
                const Color(0xFF10b981),
              ),
              _buildBudgetCard(
                'Toplam Gider',
                '₺${expenses.toStringAsFixed(2)}',
                Icons.trending_down,
                const Color(0xFFef4444),
              ),
              _buildBudgetCard(
                'Bakiye',
                '₺${balance.toStringAsFixed(2)}',
                Icons.account_balance_wallet,
                balance >= 0 ? const Color(0xFF667eea) : const Color(0xFFef4444),
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          // Budget Overview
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
                    Icon(
                      Icons.pie_chart,
                      color: Color(0xFF667eea),
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Bütçe Özeti',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                if (income > 0 || expenses > 0) ..[
                  _buildBudgetRow('Gelir', income, const Color(0xFF10b981)),
                  const SizedBox(height: 12),
                  _buildBudgetRow('Gider', expenses, const Color(0xFFef4444)),
                  const SizedBox(height: 16),
                  Container(
                    height: 1,
                    color: const Color(0xFF334155),
                  ),
                  const SizedBox(height: 16),
                  _buildBudgetRow(
                    'Net Bakiye', 
                    balance, 
                    balance >= 0 ? const Color(0xFF10b981) : const Color(0xFFef4444),
                    isTotal: true,
                  ),
                ] else ..[
                  const Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 48,
                          color: Color(0xFF94a3b8),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Bütçe verisi bulunamadı',
                          style: TextStyle(
                            color: Color(0xFF94a3b8),
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Bütçe web uygulamasından yönetilir',
                          style: TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(String title, String amount, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF94a3b8),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  amount,
                  style: TextStyle(
                    color: color,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetRow(String label, num amount, Color color, {bool isTotal = false}) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: isTotal ? Colors.white : const Color(0xFF94a3b8),
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
        Text(
          '₺${amount.toStringAsFixed(2)}',
          style: TextStyle(
            color: color,
            fontSize: isTotal ? 18 : 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// Profile Page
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  profile['name'] ?? 'Kullanıcı',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (profile['email'] != null) ..[
                  const SizedBox(height: 4),
                  Text(
                    profile['email'],
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Profile Information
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
                    Icon(
                      Icons.info_outline,
                      color: Color(0xFF667eea),
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Profil Bilgileri',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                _buildProfileRow('User ID', userId),
                if (profile['name'] != null)
                  _buildProfileRow('İsim', profile['name']),
                if (profile['email'] != null)
                  _buildProfileRow('Email', profile['email']),
                if (profile['phone'] != null)
                  _buildProfileRow('Telefon', profile['phone']),
                if (profile['bio'] != null)
                  _buildProfileRow('Biyografi', profile['bio']),
                if (profile['location'] != null)
                  _buildProfileRow('Konum', profile['location']),
                if (profile['gender'] != null)
                  _buildProfileRow('Cinsiyet', profile['gender']),
                if (profile['createdAt'] != null)
                  _buildProfileRow('Kayıt Tarihi', _formatTimestamp(profile['createdAt'])),
                  
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF334155),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📝 Not:',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Profil bilgileri web uygulamasndan düzenlenebilir.',
                        style: TextStyle(
                          color: Color(0xFF94a3b8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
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
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Color(0xFF94a3b8),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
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

// Edit Task Dialog
class EditTaskDialog extends StatefulWidget {
  final String userId;
  final Map<String, dynamic> task;
  final int taskIndex;

  const EditTaskDialog({
    super.key,
    required this.userId,
    required this.task,
    required this.taskIndex,
  });

  @override
  State<EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<EditTaskDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late String _selectedPriority;
  late String _selectedStatus;
  bool _isLoading = false;

  final List<Map<String, String>> _priorities = [
    {'value': 'low', 'label': 'Düşük'},
    {'value': 'medium', 'label': 'Orta'},
    {'value': 'high', 'label': 'Yüksek'},
  ];

  final List<Map<String, String>> _statuses = [
    {'value': 'pending', 'label': 'Bekliyor'},
    {'value': 'in_progress', 'label': 'Devam Ediyor'},
    {'value': 'completed', 'label': 'Tamamlandı'},
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task['title'] ?? '');
    _descriptionController = TextEditingController(text: widget.task['description'] ?? '');
    _selectedPriority = widget.task['priority'] ?? 'medium';
    _selectedStatus = widget.task['status'] ?? 'pending';
  }

  Future<void> _updateTask() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen görev başlığı girin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('user_data')
          .doc(widget.userId)
          .get();

      final userData = userDoc.data() as Map<String, dynamic>? ?? {};
      final currentTasks = List<Map<String, dynamic>>.from(userData['tasks'] ?? []);

      currentTasks[widget.taskIndex] = {
        ...currentTasks[widget.taskIndex],
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        'priority': _selectedPriority,
        'status': _selectedStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance
          .collection('user_data')
          .doc(widget.userId)
          .update({'tasks': currentTasks});

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Görev başarıyla güncellendi!'),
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
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.edit,
                  color: Color(0xFF667eea),
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Görevi Düzenle',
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
            const SizedBox(height: 24),
            
            // Title Field
            const Text(
              'Görev Başlığı *',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Görev başlığını girin',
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
            
            // Description Field
            const Text(
              'Açıklama',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Görev açıklamasını girin (isteğe bağlı)',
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
            
            // Priority and Status Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Öncelik',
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
                          value: _selectedPriority,
                          isExpanded: true,
                          underline: const SizedBox(),
                          dropdownColor: const Color(0xFF334155),
                          style: const TextStyle(color: Colors.white),
                          items: _priorities.map((priority) {
                            return DropdownMenuItem<String>(
                              value: priority['value'],
                              child: Text(priority['label']!),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedPriority = value!;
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
                        'Durum',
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
                          value: _selectedStatus,
                          isExpanded: true,
                          underline: const SizedBox(),
                          dropdownColor: const Color(0xFF334155),
                          style: const TextStyle(color: Colors.white),
                          items: _statuses.map((status) {
                            return DropdownMenuItem<String>(
                              value: status['value'],
                              child: Text(status['label']!),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedStatus = value!;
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
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'İptal',
                      style: TextStyle(
                        color: Color(0xFF94a3b8),
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _updateTask,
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
                            'Güncelle',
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
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

// Tasks Page with Add Task functionality
class TasksPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final String userId;

  const TasksPage({super.key, required this.userData, required this.userId});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  String _selectedFilter = 'all';
  
  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => AddTaskDialog(userId: widget.userId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = widget.userData['tasks'] as List<dynamic>? ?? [];
    
    // Filter tasks based on selection
    List<dynamic> filteredTasks = tasks;
    if (_selectedFilter == 'completed') {
      filteredTasks = tasks.where((task) => 
        task['status']?.toString().toLowerCase() == 'completed' ||
        task['status']?.toString().toLowerCase() == 'tamamlandı'
      ).toList();
    } else if (_selectedFilter == 'pending') {
      filteredTasks = tasks.where((task) => 
        task['status']?.toString().toLowerCase() != 'completed' &&
        task['status']?.toString().toLowerCase() != 'tamamlandı'
      ).toList();
    }

    return Column(
      children: [
        // Header with filter and add button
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
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('all', 'Tümü', tasks.length),
                      const SizedBox(width: 8),
                      _buildFilterChip('pending', 'Bekleyen', 
                        tasks.where((task) => 
                          task['status']?.toString().toLowerCase() != 'completed' &&
                          task['status']?.toString().toLowerCase() != 'tamamlandı'
                        ).length),
                      const SizedBox(width: 8),
                      _buildFilterChip('completed', 'Tamamlanan', 
                        tasks.where((task) => 
                          task['status']?.toString().toLowerCase() == 'completed' ||
                          task['status']?.toString().toLowerCase() == 'tamamlandı'
                        ).length),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              FloatingActionButton(
                mini: true,
                onPressed: _showAddTaskDialog,
                backgroundColor: const Color(0xFF667eea),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ],
          ),
        ),
        
        // Tasks List
        Expanded(
          child: filteredTasks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _selectedFilter == 'all' 
                            ? Icons.task_alt 
                            : _selectedFilter == 'completed' 
                                ? Icons.check_circle
                                : Icons.pending,
                        size: 64,
                        color: const Color(0xFF94a3b8),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _selectedFilter == 'all'
                            ? 'Henüz görev yok'
                            : _selectedFilter == 'completed'
                                ? 'Tamamlanan görev yok'
                                : 'Bekleyen görev yok',
                        style: const TextStyle(
                          color: Color(0xFF94a3b8),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_selectedFilter == 'all')
                        const Text(
                          'Yeni görev eklemek için + butonuna tıklayın',
                          style: TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredTasks.length,
                  itemBuilder: (context, index) {
                    final task = filteredTasks[index];
                    return _buildTaskCard(task, index);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String value, String label, int count) {
    final isSelected = _selectedFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF667eea) : const Color(0xFF334155),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF667eea) : const Color(0xFF475569),
          ),
        ),
        child: Text(
          '$label ($count)',
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF94a3b8),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task, int index) {
    final isCompleted = task['status']?.toString().toLowerCase() == 'completed' ||
                       task['status']?.toString().toLowerCase() == 'tamamlandı';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getPriorityColor(task['priority']).withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isCompleted ? Colors.green : _getPriorityColor(task['priority']),
          ),
        ),
        title: Text(
          task['title'] ?? 'Başlık yok',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            decoration: isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task['description'] != null) ..[
              const SizedBox(height: 4),
              Text(
                task['description'],
                style: TextStyle(
                  color: const Color(0xFF94a3b8),
                  fontSize: 12,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(task['status']).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    task['status'] ?? 'bekliyor',
                    style: TextStyle(
                      color: _getStatusColor(task['status']),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(task['priority']).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    task['priority'] ?? 'normal',
                    style: TextStyle(
                      color: _getPriorityColor(task['priority']),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton(
          icon: const Icon(Icons.more_vert, color: Color(0xFF94a3b8)),
          color: const Color(0xFF334155),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'toggle',
              child: Row(
                children: [
                  Icon(
                    isCompleted ? Icons.undo : Icons.check,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isCompleted ? 'Geri Al' : 'Tamamla',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.blue, size: 20),
                  SizedBox(width: 8),
                  Text('Düzenle', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Text('Sil', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            _handleTaskAction(value as String, task, index);
          },
        ),
      ),
    );
  }

  void _handleTaskAction(String action, Map<String, dynamic> task, int index) {
    switch (action) {
      case 'toggle':
        _toggleTaskStatus(task, index);
        break;
      case 'edit':
        _editTask(task, index);
        break;
      case 'delete':
        _deleteTask(task, index);
        break;
    }
  }

  void _toggleTaskStatus(Map<String, dynamic> task, int index) async {
    final currentStatus = task['status']?.toString().toLowerCase();
    final newStatus = (currentStatus == 'completed' || currentStatus == 'tamamlandı') 
        ? 'pending' 
        : 'completed';
    
    try {
      final tasks = List<Map<String, dynamic>>.from(widget.userData['tasks'] ?? []);
      tasks[index]['status'] = newStatus;
      
      await FirebaseFirestore.instance
          .collection('user_data')
          .doc(widget.userId)
          .update({'tasks': tasks});
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(newStatus == 'completed' ? 'Görev tamamlandı!' : 'Görev geri alındı!'),
          backgroundColor: const Color(0xFF10b981),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hata: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _editTask(Map<String, dynamic> task, int index) {
    showDialog(
      context: context,
      builder: (context) => EditTaskDialog(
        userId: widget.userId,
        task: task,
        taskIndex: index,
      ),
    );
  }

  void _deleteTask(Map<String, dynamic> task, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1e293b),
        title: const Text(
          'Görevi Sil',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '"${task['title']}" görevini silmek istediğinizden emin misiniz?',
          style: const TextStyle(color: Color(0xFF94a3b8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'İptal',
              style: TextStyle(color: Color(0xFF94a3b8)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _performDeleteTask(index);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text(
              'Sil',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _performDeleteTask(int index) async {
    try {
      final tasks = List<Map<String, dynamic>>.from(widget.userData['tasks'] ?? []);
      tasks.removeAt(index);
      
      await FirebaseFirestore.instance
          .collection('user_data')
          .doc(widget.userId)
          .update({'tasks': tasks});
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Görev silindi!'),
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
    }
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