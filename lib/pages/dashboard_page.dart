import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String userId;

  const DashboardPage({super.key, required this.userData, required this.userId});

  @override
  Widget build(BuildContext context) {
    // Cache data calculations to avoid repeated processing
    final tasks = userData['tasks'] as List<dynamic>? ?? [];
    final projects = userData['projects'] as List<dynamic>? ?? [];
    final budget = userData['budget'] as Map<String, dynamic>? ?? {};
    
    final completedTasksCount = _calculateCompletedTasks(tasks);
    
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth > 600;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Card - Optimized
              _WelcomeCard(userData: userData),
              const SizedBox(height: 20),
              
              // Stats Grid - Optimized
              _StatsGrid(
                tasks: tasks,
                projects: projects,
                budget: budget,
                completedTasks: completedTasksCount,
                isTablet: isTablet,
              ),
              const SizedBox(height: 20),
              
              // Recent Tasks
              if (tasks.isNotEmpty) ...[
                const _SectionHeader(title: 'Son Görevler'),
                const SizedBox(height: 12),
                ...tasks.take(3).map((task) => _TaskCard(task: task)),
              ],
              
              const SizedBox(height: 20),
              
              // Recent Projects
              if (projects.isNotEmpty) ...[
                const _SectionHeader(title: 'Son Projeler'),
                const SizedBox(height: 12),
                ...projects.take(2).map((project) => _ProjectCard(project: project)),
              ],
              
              const SizedBox(height: 20),
              
              // Daily Tasks
              _DailyTasksSection(userData: userData),
              
              const SizedBox(height: 20),
              
              // Quick Stats
              _QuickStatsSection(tasks: tasks, projects: projects),
              
              // Bottom padding
              const SizedBox(height: 80),
            ],
          ),
        );
      },
    );
  }

  int _calculateCompletedTasks(List<dynamic> tasks) {
    return tasks.where((task) => 
      task['status']?.toString().toLowerCase() == 'completed' ||
      task['status']?.toString().toLowerCase() == 'tamamlandı'
    ).length;
  }
}

// Optimized Welcome Card Widget
class _WelcomeCard extends StatelessWidget {
  final Map<String, dynamic> userData;

  const _WelcomeCard({required this.userData});

  @override
  Widget build(BuildContext context) {
    return Container(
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
    );
  }
}

// Optimized Stats Grid Widget
class _StatsGrid extends StatelessWidget {
  final List<dynamic> tasks;
  final List<dynamic> projects;
  final Map<String, dynamic> budget;
  final int completedTasks;
  final bool isTablet;

  const _StatsGrid({
    required this.tasks,
    required this.projects,
    required this.budget,
    required this.completedTasks,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: isTablet ? 200 : 160,
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: isTablet ? 4 : 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: isTablet ? 1.2 : 1.4,
        children: [
          _StatCard(
            title: 'Toplam Görev',
            value: tasks.length.toString(),
            icon: Icons.task_alt,
            color: const Color(0xFF3b82f6),
          ),
          _StatCard(
            title: 'Tamamlanan',
            value: completedTasks.toString(),
            icon: Icons.check_circle,
            color: const Color(0xFF10b981),
          ),
          _StatCard(
            title: 'Projeler',
            value: projects.length.toString(),
            icon: Icons.folder,
            color: const Color(0xFF8b5cf6),
          ),
          _StatCard(
            title: 'Bakiye',
            value: '₺${budget['balance']?.toString() ?? '0'}',
            icon: Icons.account_balance_wallet,
            color: const Color(0xFFf59e0b),
          ),
        ],
      ),
    );
  }
}

// Optimized Stat Card Widget
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 4),
          Flexible(
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF94a3b8),
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}

// Optimized Section Header Widget
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// Optimized Task Card Widget
class _TaskCard extends StatelessWidget {
  final Map<String, dynamic> task;

  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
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
                if (task['description'] != null) ...[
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
        return Colors.grey;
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
        return Colors.grey;
    }
  }
}

// Optimized Project Card Widget  
class _ProjectCard extends StatelessWidget {
  final Map<String, dynamic> project;

  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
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
          if (project['description'] != null) ...[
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
          if (project['progress'] != null) ...[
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
}

// Daily Tasks Section Widget
class _DailyTasksSection extends StatelessWidget {
  final Map<String, dynamic> userData;

  const _DailyTasksSection({required this.userData});

  @override
  Widget build(BuildContext context) {
    final dailyTasks = userData['dailyTasks'] as List<dynamic>?;
    
    if (dailyTasks == null || dailyTasks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: 'Günlük Görevler'),
        const SizedBox(height: 12),
        ...dailyTasks.take(3).map((dailyTask) => _DailyTaskCard(dailyTask: dailyTask)),
      ],
    );
  }
}

// Daily Task Card Widget
class _DailyTaskCard extends StatelessWidget {
  final Map<String, dynamic> dailyTask;

  const _DailyTaskCard({required this.dailyTask});

  @override
  Widget build(BuildContext context) {
    final isCompleted = dailyTask['isCompleted'] ?? false;
    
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
          Icon(
            isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isCompleted ? Colors.green : const Color(0xFF94a3b8),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dailyTask['title'] ?? 'Günlük görev',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (dailyTask['description'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    dailyTask['description'],
                    style: TextStyle(
                      color: const Color(0xFF94a3b8),
                      fontSize: 12,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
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
              color: (isCompleted ? Colors.green : Colors.orange).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              isCompleted ? 'Tamamlandı' : 'Bekliyor',
              style: TextStyle(
                color: isCompleted ? Colors.green : Colors.orange,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Quick Stats Section Widget
class _QuickStatsSection extends StatelessWidget {
  final List<dynamic> tasks;
  final List<dynamic> projects;

  const _QuickStatsSection({required this.tasks, required this.projects});

  @override
  Widget build(BuildContext context) {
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
          const Row(
            children: [
              Icon(Icons.analytics, color: Color(0xFF667eea), size: 20),
              SizedBox(width: 8),
              Text(
                'Hızlı İstatistikler',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildQuickStats(),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    final highPriorityTasks = tasks.where((task) => 
      task['priority']?.toString().toLowerCase() == 'high' ||
      task['priority']?.toString().toLowerCase() == 'yüksek'
    ).length;
    
    final inProgressTasks = tasks.where((task) => 
      task['status']?.toString().toLowerCase() == 'in_progress' ||
      task['status']?.toString().toLowerCase() == 'devam_ediyor'
    ).length;
    
    final todayTasks = tasks.where((task) {
      if (task['createdAt'] == null) return false;
      try {
        DateTime createdAt;
        if (task['createdAt'] is String) {
          createdAt = DateTime.parse(task['createdAt']);
        } else {
          createdAt = task['createdAt'].toDate();
        }
        final now = DateTime.now();
        return createdAt.year == now.year && 
               createdAt.month == now.month && 
               createdAt.day == now.day;
      } catch (e) {
        return false;
      }
    }).length;
    
    return Column(
      children: [
        _buildStatRow('Yüksek Öncelikli:', highPriorityTasks.toString(), Colors.red),
        _buildStatRow('Devam Eden:', inProgressTasks.toString(), Colors.blue),
        _buildStatRow('Bugün Oluşturulan:', todayTasks.toString(), Colors.green),
      ],
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF94a3b8), fontSize: 14),
          ),
          Text(
            value,
            style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}