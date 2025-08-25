import 'package:flutter/material.dart';
import '../widgets/add_project_dialog.dart';
import '../widgets/edit_project_dialog.dart';
import '../services/firebase_service.dart';
import '../models/app_models.dart';

class ProjectsPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final String userId;

  const ProjectsPage({super.key, required this.userData, required this.userId});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  String _selectedFilter = 'all';
  
  void _showAddProjectDialog() {
    showDialog(
      context: context,
      builder: (context) => AddProjectDialog(userId: widget.userId),
    );
  }

  void _editProject(Map<String, dynamic> projectData) {
    final project = Project.fromMap(projectData);
    showDialog(
      context: context,
      builder: (context) => EditProjectDialog(
        userId: widget.userId,
        project: project,
      ),
    );
  }

  void _deleteProject(Map<String, dynamic> project) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1e293b),
        title: const Text(
          'Projeyi Sil',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Bu projeyi silmek istediğinizden emin misiniz?\n\n"${project['name'] ?? 'Bilinmeyen Proje'}"',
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
        final projectId = project['id'];
        if (projectId != null) {
          await FirebaseService.deleteProject(widget.userId, projectId);
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Proje başarıyla silindi!'),
              backgroundColor: Color(0xFF10b981),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bu proje silinemez: ID bulunamadı'),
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

  Widget _buildProjectCard(Map<String, dynamic> project, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(project['name'] ?? 'Proje adı yok',
                  style: const TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                if (project['description'] != null) ...[
                  const SizedBox(height: 8),
                  Text(project['description'],
                    style: const TextStyle(color: Color(0xFF94a3b8), fontSize: 14, height: 1.5)),
                ],
              ],
            ),
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF94a3b8)),
            color: const Color(0xFF334155),
            itemBuilder: (context) => [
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
              if (value == 'edit') {
                _editProject(project);
              } else if (value == 'delete') {
                _deleteProject(project);
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projects = widget.userData['projects'] as List<dynamic>? ?? [];
    
    // Filter projects based on selection
    List<dynamic> filteredProjects = projects;
    if (_selectedFilter == 'active') {
      filteredProjects = projects.where((project) => 
        project['status']?.toString().toLowerCase() == 'active'
      ).toList();
    } else if (_selectedFilter == 'completed') {
      filteredProjects = projects.where((project) => 
        project['status']?.toString().toLowerCase() == 'completed'
      ).toList();
    } else if (_selectedFilter == 'on_hold') {
      filteredProjects = projects.where((project) => 
        project['status']?.toString().toLowerCase() == 'on_hold'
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
                      _buildFilterChip('all', 'Tümü', projects.length),
                      const SizedBox(width: 8),
                      _buildFilterChip('active', 'Aktif', 
                        projects.where((project) => 
                          project['status']?.toString().toLowerCase() == 'active'
                        ).length),
                      const SizedBox(width: 8),
                      _buildFilterChip('completed', 'Tamamlanan', 
                        projects.where((project) => 
                          project['status']?.toString().toLowerCase() == 'completed'
                        ).length),
                      const SizedBox(width: 8),
                      _buildFilterChip('on_hold', 'Beklemede', 
                        projects.where((project) => 
                          project['status']?.toString().toLowerCase() == 'on_hold'
                        ).length),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              FloatingActionButton(
                mini: true,
                onPressed: _showAddProjectDialog,
                backgroundColor: const Color(0xFF667eea),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ],
          ),
        ),
        
        // Projects List
        Expanded(
          child: filteredProjects.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _selectedFilter == 'all' 
                            ? Icons.folder_open 
                            : _selectedFilter == 'completed' 
                                ? Icons.check_circle
                                : _selectedFilter == 'active'
                                    ? Icons.folder
                                    : Icons.pause_circle,
                        size: 64,
                        color: const Color(0xFF94a3b8),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _selectedFilter == 'all'
                            ? 'Henüz proje yok'
                            : _selectedFilter == 'completed'
                                ? 'Tamamlanan proje yok'
                                : _selectedFilter == 'active'
                                    ? 'Aktif proje yok'
                                    : 'Beklemede proje yok',
                        style: const TextStyle(
                          color: Color(0xFF94a3b8),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_selectedFilter == 'all')
                        const Text(
                          'Yeni proje eklemek için + butonuna tıklayın',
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
                  itemCount: filteredProjects.length,
                  itemBuilder: (context, index) {
                    final project = filteredProjects[index];
                    return _buildProjectCard(project, index);
                  },
                ),
        ),
      ],
    );
  }
}
