import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/app_models.dart';
import '../widgets/add_daily_task_dialog.dart';

class DailyTasksPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final String userId;

  const DailyTasksPage({
    super.key, 
    required this.userData, 
    required this.userId
  });

  @override
  State<DailyTasksPage> createState() => _DailyTasksPageState();
}

class _DailyTasksPageState extends State<DailyTasksPage> {
  String _selectedFilter = 'all';
  
  void _showAddDailyTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => AddDailyTaskDialog(userId: widget.userId),
    );
  }

  void _toggleDailyTaskStatus(Map<String, dynamic> dailyTask) async {
    try {
      final dailyTaskId = dailyTask['id'];
      if (dailyTaskId != null) {
        await FirebaseService.toggleDailyTaskStatus(widget.userId, dailyTaskId);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Günlük görev durumu güncellendi!'),
            backgroundColor: Color(0xFF10b981),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bu görev güncellenemez: ID bulunamadı'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hata: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _deleteDailyTask(Map<String, dynamic> dailyTask) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1e293b),
        title: const Text(
          'Günlük Görevi Sil',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Bu günlük görevi silmek istediğinizden emin misiniz?\n\n"${dailyTask['title'] ?? 'Bilinmeyen Görev'}"',
          style: const TextStyle(color: Color(0xFF94a3b8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'İptal',
              style: TextStyle(color: Color(0xFF94a3b8)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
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

    if (confirmed == true) {
      try {
        final dailyTaskId = dailyTask['id'];
        if (dailyTaskId != null) {
          await FirebaseService.deleteDailyTask(widget.userId, dailyTaskId);
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Günlük görev başarıyla silindi!'),
              backgroundColor: Color(0xFF10b981),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bu görev silinemez: ID bulunamadı'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dailyTasks = widget.userData['dailyTasks'] as List<dynamic>? ?? [];
    
    // Filter tasks based on selection
    List<dynamic> filteredTasks = dailyTasks;
    if (_selectedFilter == 'completed') {
      filteredTasks = dailyTasks.where((task) => 
        task['isCompleted'] == true
      ).toList();
    } else if (_selectedFilter == 'pending') {
      filteredTasks = dailyTasks.where((task) => 
        task['isCompleted'] != true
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
                      _buildFilterChip('all', 'Tümü', dailyTasks.length),
                      const SizedBox(width: 8),
                      _buildFilterChip('pending', 'Bekleyen', 
                        dailyTasks.where((task) => task['isCompleted'] != true).length),
                      const SizedBox(width: 8),
                      _buildFilterChip('completed', 'Tamamlanan', 
                        dailyTasks.where((task) => task['isCompleted'] == true).length),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              FloatingActionButton(
                mini: true,
                onPressed: _showAddDailyTaskDialog,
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
                            ? Icons.today 
                            : _selectedFilter == 'completed' 
                                ? Icons.check_circle
                                : Icons.pending_actions,
                        size: 64,
                        color: const Color(0xFF94a3b8),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _selectedFilter == 'all'
                            ? 'Henüz günlük görev yok'
                            : _selectedFilter == 'completed'
                                ? 'Tamamlanan günlük görev yok'
                                : 'Bekleyen günlük görev yok',
                        style: const TextStyle(
                          color: Color(0xFF94a3b8),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_selectedFilter == 'all')
                        const Text(
                          'Yeni günlük görev eklemek için + butonuna tıklayın',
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
                    final dailyTask = filteredTasks[index];
                    return _buildDailyTaskCard(dailyTask, index);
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

  Widget _buildDailyTaskCard(Map<String, dynamic> dailyTask, int index) {
    final isCompleted = dailyTask['isCompleted'] ?? false;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: GestureDetector(
          onTap: () => _toggleDailyTaskStatus(dailyTask),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (isCompleted ? Colors.green : Colors.orange).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isCompleted ? Colors.green : Colors.orange,
            ),
          ),
        ),
        title: Text(
          dailyTask['title'] ?? 'Başlık yok',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            decoration: isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (dailyTask['description'] != null) ...[
              const SizedBox(height: 4),
              Text(
                dailyTask['description'],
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
                if (dailyTask['category'] != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF667eea).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      dailyTask['category'],
                      style: const TextStyle(
                        color: Color(0xFF667eea),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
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
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  const Icon(
                    Icons.delete,
                    color: Colors.red,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Sil',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'toggle') {
              _toggleDailyTaskStatus(dailyTask);
            } else if (value == 'delete') {
              _deleteDailyTask(dailyTask);
            }
          },
        ),
      ),
    );
  }
}