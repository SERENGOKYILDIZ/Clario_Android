import 'package:flutter/material.dart';
import '../widgets/add_task_dialog.dart';
import '../widgets/edit_task_dialog.dart';
import '../services/firebase_service.dart';
import '../models/app_models.dart';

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

  void _editTask(Map<String, dynamic> taskData) {
    final task = Task.fromMap(taskData);
    showDialog(
      context: context,
      builder: (context) => EditTaskDialog(
        userId: widget.userId,
        task: task,
      ),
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
            if (task['description'] != null) ...[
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
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  const Icon(
                    Icons.edit,
                    color: Colors.blue,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Düzenle',
                    style: TextStyle(color: Colors.white),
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
              _toggleTaskStatus(task);
            } else if (value == 'edit') {
              _editTask(task);
            } else if (value == 'delete') {
              _deleteTask(task);
            }
          },
        ),
      ),
    );
  }

  void _toggleTaskStatus(Map<String, dynamic> task) async {
    try {
      final taskId = task['id'];
      if (taskId != null) {
        await FirebaseService.toggleTaskStatus(widget.userId, taskId);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Görev durumu güncellendi!'),
            backgroundColor: Color(0xFF10b981),
          ),
        );
      } else {
        // Fallback for tasks without ID (legacy support)
        final taskIndex = (widget.userData['tasks'] as List<dynamic>? ?? [])
            .indexWhere((t) => t['title'] == task['title'] && t['description'] == task['description']);
        if (taskIndex >= 0) {
          await FirebaseService.toggleTaskStatusByIndex(widget.userId, taskIndex);
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Görev durumu güncellendi!'),
              backgroundColor: Color(0xFF10b981),
            ),
          );
        }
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

  void _deleteTask(Map<String, dynamic> task) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1e293b),
        title: const Text(
          'Görevi Sil',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Bu görevi silmek istediğinizden emin misiniz?\n\n"${task['title'] ?? 'Bilinmeyen Görev'}"',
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
        final taskId = task['id'];
        if (taskId != null) {
          await FirebaseService.deleteTask(widget.userId, taskId);
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Görev başarıyla silindi!'),
              backgroundColor: Color(0xFF10b981),
            ),
          );
        } else {
          // Show error for tasks without ID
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