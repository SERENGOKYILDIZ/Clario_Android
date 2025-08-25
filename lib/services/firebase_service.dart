import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_models.dart';
import 'dart:math';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Auth Methods
  static User? get currentUser => _auth.currentUser;
  
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  static Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  // User Data Methods
  static Stream<DocumentSnapshot> getUserDataStream(String userId) {
    return _firestore.collection('user_data').doc(userId).snapshots();
  }

  static Future<Map<String, dynamic>?> getUserData(String userId) async {
    final doc = await _firestore.collection('user_data').doc(userId).get();
    return doc.exists ? doc.data() : null;
  }

  static Future<CompleteUserData?> getCompleteUserData(String userId) async {
    final userData = await getUserData(userId);
    if (userData != null) {
      return CompleteUserData.fromMap(userData);
    }
    return null;
  }

  static Future<void> createUserDocument(String userId, {Map<String, dynamic>? initialData}) async {
    final defaultData = {
      'profile': {
        'name': currentUser?.displayName ?? currentUser?.email?.split('@')[0] ?? 'User',
        'username': currentUser?.email?.split('@')[0] ?? 'user',
        'email': currentUser?.email ?? '',
        'phone': '',
        'bio': 'Welcome to Clario!',
        'location': '',
        'gender': '',
        'birthDate': '',
        'jobTitle': '',
        'company': '',
        'website': '',
        'photoPATH': '',
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
      'preferences': {
        'theme': 'dark',
        'language': 'tr',
        'timeZone': 'Europe/Istanbul',
        'defaultView': 'dashboard',
        'notificationSettings': {
          'email': true,
          'push': true,
          'reminderTime': '09:00',
        },
      },
      'projects': <Map<String, dynamic>>[],
      'tasks': <Map<String, dynamic>>[],
      'dailyTasks': <Map<String, dynamic>>[],
      'notes': <Map<String, dynamic>>[], // Web uygulamasından eklenen notlar
      'activityLog': [
        {
          'action': 'user_created',
          'timestamp': DateTime.now().toIso8601String(),
          'userId': userId,
        }
      ],
      'budget': {
        'settings': {
          'currency': 'TRY',
          'defaultPeriod': 'monthly',
          'notifications': {
            'overspending': true,
            'budgetReminder': true,
            'billReminder': true,
          },
        },
        'categories': <Map<String, dynamic>>[],
        'transactions': <Map<String, dynamic>>[],
        'periods': {
          'daily': {'budget': 0, 'spent': 0, 'remaining': 0},
          'weekly': {'budget': 0, 'spent': 0, 'remaining': 0},
          'monthly': {'budget': 0, 'spent': 0, 'remaining': 0, 'income': 0, 'expenses': 0, 'balance': 0},
          'yearly': {'budget': 0, 'spent': 0, 'remaining': 0},
        },
        'goals': <Map<String, dynamic>>[],
        // Web uygulamasıyla uyumluluk için eklenen alanlar
        'income': 0,
        'expenses': 0,
        'balance': 0,
      },
    };

    final dataToSave = initialData ?? defaultData;
    await _firestore.collection('user_data').doc(userId).set(dataToSave);
  }

  // Task CRUD Methods
  static String _generateId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random();
    return String.fromCharCodes(
      Iterable.generate(20, (_) => chars.codeUnitAt(random.nextInt(chars.length))),
    );
  }

  static Future<void> addTask(String userId, Task task) async {
    final userData = await getUserData(userId);
    if (userData == null) {
      await createUserDocument(userId);
    }

    final currentTasks = List<Map<String, dynamic>>.from(
      userData?['tasks'] ?? [],
    );
    
    final taskWithId = task.copyWith(
      id: task.id ?? _generateId(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      // Web uygulamasıyla uyumluluk için varsayılan değerler
      assignedTo: task.assignedTo ?? userId,
      status: task.status.isEmpty ? 'active' : task.status,
      taskType: task.taskType,
      labels: task.labels ?? task.tags, // web'de labels kullanılıyor
    );
    
    currentTasks.add(taskWithId.toMap());
    
    await _firestore.collection('user_data').doc(userId).update({
      'tasks': currentTasks,
    });

    // Activity log ekleme
    await _addActivityLog(userId, 'task_created', {
      'taskId': taskWithId.id,
      'taskTitle': taskWithId.title,
      'description': '${taskWithId.title} görevi oluşturuldu',
    });
  }

  static Future<void> updateTask(String userId, String taskId, Task updatedTask) async {
    final userData = await getUserData(userId);
    final currentTasks = List<Map<String, dynamic>>.from(
      userData?['tasks'] ?? [],
    );
    
    final taskIndex = currentTasks.indexWhere((task) => task['id'] == taskId);
    
    if (taskIndex >= 0) {
      final taskWithUpdates = updatedTask.copyWith(
        id: taskId,
        updatedAt: DateTime.now(),
        createdAt: currentTasks[taskIndex]['createdAt'] is String
            ? DateTime.parse(currentTasks[taskIndex]['createdAt'])
            : currentTasks[taskIndex]['createdAt']?.toDate(),
      );
      
      currentTasks[taskIndex] = taskWithUpdates.toMap();
      
      await _firestore.collection('user_data').doc(userId).update({
        'tasks': currentTasks,
      });

      await _addActivityLog(userId, 'task_updated', {
        'taskId': taskId,
        'taskTitle': updatedTask.title,
      });
    }
  }

  static Future<void> deleteTask(String userId, String taskId) async {
    final userData = await getUserData(userId);
    final currentTasks = List<Map<String, dynamic>>.from(
      userData?['tasks'] ?? [],
    );
    
    final taskToDelete = currentTasks.firstWhere(
      (task) => task['id'] == taskId,
      orElse: () => {},
    );
    
    currentTasks.removeWhere((task) => task['id'] == taskId);
    
    await _firestore.collection('user_data').doc(userId).update({
      'tasks': currentTasks,
    });

    await _addActivityLog(userId, 'task_deleted', {
      'taskId': taskId,
      'taskTitle': taskToDelete['title'] ?? 'Unknown Task',
    });
  }

  static Future<void> toggleTaskStatus(String userId, String taskId) async {
    final userData = await getUserData(userId);
    final currentTasks = List<Map<String, dynamic>>.from(
      userData?['tasks'] ?? [],
    );
    
    final taskIndex = currentTasks.indexWhere((task) => task['id'] == taskId);
    
    if (taskIndex >= 0) {
      final currentStatus = currentTasks[taskIndex]['status']?.toString().toLowerCase();
      final newStatus = (currentStatus == 'completed' || currentStatus == 'tamamlandı') 
          ? 'pending' 
          : 'completed';
      
      currentTasks[taskIndex]['status'] = newStatus;
      currentTasks[taskIndex]['updatedAt'] = DateTime.now().toIso8601String();
      currentTasks[taskIndex]['isCompleted'] = newStatus == 'completed';
      
      await _firestore.collection('user_data').doc(userId).update({
        'tasks': currentTasks,
      });

      await _addActivityLog(userId, 'task_status_changed', {
        'taskId': taskId,
        'taskTitle': currentTasks[taskIndex]['title'],
        'newStatus': newStatus,
      });
    }
  }

  // Legacy method for backward compatibility
  static Future<void> toggleTaskStatusByIndex(String userId, int taskIndex) async {
    final userData = await getUserData(userId);
    final currentTasks = List<Map<String, dynamic>>.from(
      userData?['tasks'] ?? [],
    );
    
    if (taskIndex >= 0 && taskIndex < currentTasks.length) {
      final taskId = currentTasks[taskIndex]['id'];
      if (taskId != null) {
        await toggleTaskStatus(userId, taskId);
      }
    }
  }

  // Project CRUD Methods
  static Future<void> addProject(String userId, Project project) async {
    final userData = await getUserData(userId);
    if (userData == null) {
      await createUserDocument(userId);
    }

    final currentProjects = List<Map<String, dynamic>>.from(
      userData?['projects'] ?? [],
    );
    
    final projectWithId = project.copyWith(
      id: project.id ?? _generateId(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      ownerId: userId,
      status: project.status ?? 'active', // Web uygulaması için varsayılan status
      members: project.members ?? [userId], // Web uygulaması için varsayılan üye listesi
      title: project.title ?? project.name, // Web'de title kullanılıyor
    );
    
    currentProjects.add(projectWithId.toMap());
    
    await _firestore.collection('user_data').doc(userId).update({
      'projects': currentProjects,
    });

    await _addActivityLog(userId, 'project_created', {
      'projectId': projectWithId.id,
      'projectName': projectWithId.name,
    });
  }

  static Future<void> updateProject(String userId, String projectId, Project updatedProject) async {
    final userData = await getUserData(userId);
    final currentProjects = List<Map<String, dynamic>>.from(
      userData?['projects'] ?? [],
    );
    
    final projectIndex = currentProjects.indexWhere((project) => project['id'] == projectId);
    
    if (projectIndex >= 0) {
      final projectWithUpdates = updatedProject.copyWith(
        id: projectId,
        updatedAt: DateTime.now(),
        createdAt: currentProjects[projectIndex]['createdAt'] is String
            ? DateTime.parse(currentProjects[projectIndex]['createdAt'])
            : currentProjects[projectIndex]['createdAt']?.toDate(),
        ownerId: userId,
      );
      
      currentProjects[projectIndex] = projectWithUpdates.toMap();
      
      await _firestore.collection('user_data').doc(userId).update({
        'projects': currentProjects,
      });

      await _addActivityLog(userId, 'project_updated', {
        'projectId': projectId,
        'projectName': updatedProject.name,
      });
    }
  }

  static Future<void> deleteProject(String userId, String projectId) async {
    final userData = await getUserData(userId);
    final currentProjects = List<Map<String, dynamic>>.from(
      userData?['projects'] ?? [],
    );
    
    final projectToDelete = currentProjects.firstWhere(
      (project) => project['id'] == projectId,
      orElse: () => {},
    );
    
    currentProjects.removeWhere((project) => project['id'] == projectId);
    
    await _firestore.collection('user_data').doc(userId).update({
      'projects': currentProjects,
    });

    await _addActivityLog(userId, 'project_deleted', {
      'projectId': projectId,
      'projectName': projectToDelete['name'] ?? 'Unknown Project',
    });
  }

  // Daily Task CRUD Methods
  static Future<void> addDailyTask(String userId, DailyTask dailyTask) async {
    final userData = await getUserData(userId);
    if (userData == null) {
      await createUserDocument(userId);
    }

    final currentDailyTasks = List<Map<String, dynamic>>.from(
      userData?['dailyTasks'] ?? [],
    );
    
    final dailyTaskWithId = dailyTask.copyWith(
      id: dailyTask.id ?? _generateId(),
      createdAt: DateTime.now(),
      order: dailyTask.order ?? currentDailyTasks.length,
    );
    
    currentDailyTasks.add(dailyTaskWithId.toMap());
    
    await _firestore.collection('user_data').doc(userId).update({
      'dailyTasks': currentDailyTasks,
    });

    await _addActivityLog(userId, 'daily_task_created', {
      'dailyTaskId': dailyTaskWithId.id,
      'dailyTaskTitle': dailyTaskWithId.title,
    });
  }

  static Future<void> updateDailyTask(String userId, String dailyTaskId, DailyTask updatedDailyTask) async {
    final userData = await getUserData(userId);
    final currentDailyTasks = List<Map<String, dynamic>>.from(
      userData?['dailyTasks'] ?? [],
    );
    
    final dailyTaskIndex = currentDailyTasks.indexWhere((dailyTask) => dailyTask['id'] == dailyTaskId);
    
    if (dailyTaskIndex >= 0) {
      final dailyTaskWithUpdates = updatedDailyTask.copyWith(
        id: dailyTaskId,
        createdAt: currentDailyTasks[dailyTaskIndex]['createdAt'] is String
            ? DateTime.parse(currentDailyTasks[dailyTaskIndex]['createdAt'])
            : currentDailyTasks[dailyTaskIndex]['createdAt']?.toDate(),
      );
      
      currentDailyTasks[dailyTaskIndex] = dailyTaskWithUpdates.toMap();
      
      await _firestore.collection('user_data').doc(userId).update({
        'dailyTasks': currentDailyTasks,
      });

      await _addActivityLog(userId, 'daily_task_updated', {
        'dailyTaskId': dailyTaskId,
        'dailyTaskTitle': updatedDailyTask.title,
      });
    }
  }

  static Future<void> deleteDailyTask(String userId, String dailyTaskId) async {
    final userData = await getUserData(userId);
    final currentDailyTasks = List<Map<String, dynamic>>.from(
      userData?['dailyTasks'] ?? [],
    );
    
    final dailyTaskToDelete = currentDailyTasks.firstWhere(
      (dailyTask) => dailyTask['id'] == dailyTaskId,
      orElse: () => {},
    );
    
    currentDailyTasks.removeWhere((dailyTask) => dailyTask['id'] == dailyTaskId);
    
    await _firestore.collection('user_data').doc(userId).update({
      'dailyTasks': currentDailyTasks,
    });

    await _addActivityLog(userId, 'daily_task_deleted', {
      'dailyTaskId': dailyTaskId,
      'dailyTaskTitle': dailyTaskToDelete['title'] ?? 'Unknown Daily Task',
    });
  }

  static Future<void> toggleDailyTaskStatus(String userId, String dailyTaskId) async {
    final userData = await getUserData(userId);
    final currentDailyTasks = List<Map<String, dynamic>>.from(
      userData?['dailyTasks'] ?? [],
    );
    
    final dailyTaskIndex = currentDailyTasks.indexWhere((dailyTask) => dailyTask['id'] == dailyTaskId);
    
    if (dailyTaskIndex >= 0) {
      final wasCompleted = currentDailyTasks[dailyTaskIndex]['isCompleted'] ?? false;
      final newStatus = !wasCompleted;
      
      currentDailyTasks[dailyTaskIndex]['isCompleted'] = newStatus;
      currentDailyTasks[dailyTaskIndex]['completedAt'] = newStatus 
          ? DateTime.now().toIso8601String()
          : null;
      
      await _firestore.collection('user_data').doc(userId).update({
        'dailyTasks': currentDailyTasks,
      });

      await _addActivityLog(userId, 'daily_task_status_changed', {
        'dailyTaskId': dailyTaskId,
        'dailyTaskTitle': currentDailyTasks[dailyTaskIndex]['title'],
        'newStatus': newStatus ? 'completed' : 'pending',
      });
    }
  }

  // Note CRUD Methods
  static Future<void> addNote(String userId, Note note) async {
    final userData = await getUserData(userId);
    if (userData == null) {
      await createUserDocument(userId);
    }

    final currentNotes = List<Map<String, dynamic>>.from(
      userData?['notes'] ?? [],
    );
    
    final noteWithId = note.copyWith(
      id: note.id ?? _generateId(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    currentNotes.add(noteWithId.toMap());
    
    await _firestore.collection('user_data').doc(userId).update({
      'notes': currentNotes,
    });

    await _addActivityLog(userId, 'note_created', {
      'noteId': noteWithId.id,
      'noteTitle': noteWithId.title,
    });
  }

  static Future<void> updateNote(String userId, String noteId, Note updatedNote) async {
    final userData = await getUserData(userId);
    final currentNotes = List<Map<String, dynamic>>.from(
      userData?['notes'] ?? [],
    );
    
    final noteIndex = currentNotes.indexWhere((note) => note['id'] == noteId);
    
    if (noteIndex >= 0) {
      final noteWithUpdates = updatedNote.copyWith(
        id: noteId,
        updatedAt: DateTime.now(),
        createdAt: currentNotes[noteIndex]['createdAt'] is String
            ? DateTime.parse(currentNotes[noteIndex]['createdAt'])
            : currentNotes[noteIndex]['createdAt']?.toDate(),
      );
      
      currentNotes[noteIndex] = noteWithUpdates.toMap();
      
      await _firestore.collection('user_data').doc(userId).update({
        'notes': currentNotes,
      });

      await _addActivityLog(userId, 'note_updated', {
        'noteId': noteId,
        'noteTitle': updatedNote.title,
      });
    }
  }

  static Future<void> deleteNote(String userId, String noteId) async {
    final userData = await getUserData(userId);
    final currentNotes = List<Map<String, dynamic>>.from(
      userData?['notes'] ?? [],
    );
    
    final noteToDelete = currentNotes.firstWhere(
      (note) => note['id'] == noteId,
      orElse: () => {},
    );
    
    currentNotes.removeWhere((note) => note['id'] == noteId);
    
    await _firestore.collection('user_data').doc(userId).update({
      'notes': currentNotes,
    });

    await _addActivityLog(userId, 'note_deleted', {
      'noteId': noteId,
      'noteTitle': noteToDelete['title'] ?? 'Unknown Note',
    });
  }

  // Budget Methods
  static Future<void> updateBudget(String userId, Budget budget) async {
    final budgetMap = budget.toMap();
    
    await _firestore.collection('user_data').doc(userId).update({
      'budget': budgetMap,
    });

    await _addActivityLog(userId, 'budget_updated', {
      'budgetType': budget.settings != null ? 'complex' : 'simple',
    });
  }

  static Future<void> addBudgetTransaction(String userId, Map<String, dynamic> transaction) async {
    final userData = await getUserData(userId);
    final budgetData = userData?['budget'] as Map<String, dynamic>? ?? {};
    
    final currentTransactions = List<Map<String, dynamic>>.from(
      budgetData['transactions'] ?? [],
    );
    
    final transactionWithId = {
      ...transaction,
      'id': _generateId(),
      'createdAt': DateTime.now().toIso8601String(),
    };
    
    currentTransactions.add(transactionWithId);
    budgetData['transactions'] = currentTransactions;
    
    await _firestore.collection('user_data').doc(userId).update({
      'budget': budgetData,
    });

    await _addActivityLog(userId, 'budget_transaction_added', {
      'transactionId': transactionWithId['id'],
      'amount': transaction['amount'],
      'type': transaction['type'],
    });
  }

  // Profile Methods
  static Future<void> updateProfile(String userId, UserProfile profile) async {
    final profileData = profile.copyWith(
      updatedAt: DateTime.now(),
    ).toMap();

    await _firestore.collection('user_data').doc(userId).update({
      'profile': profileData,
    });

    await _addActivityLog(userId, 'profile_updated', {
      'profileName': profile.name,
    });
  }

  static Future<void> updatePreferences(String userId, UserPreferences preferences) async {
    await _firestore.collection('user_data').doc(userId).update({
      'preferences': preferences.toMap(),
    });

    await _addActivityLog(userId, 'preferences_updated', {
      'theme': preferences.theme,
      'language': preferences.language,
    });
  }

  // Activity Log Methods
  static Future<void> _addActivityLog(String userId, String action, [Map<String, dynamic>? metadata]) async {
    final userData = await getUserData(userId);
    final currentActivityLog = List<Map<String, dynamic>>.from(
      userData?['activityLog'] ?? [],
    );
    
    final activityEntry = ActivityLog(
      action: action,
      userId: userId,
      timestamp: DateTime.now(),
      metadata: metadata,
    );
    
    currentActivityLog.add(activityEntry.toMap());
    
    // Keep only last 100 entries to avoid document size issues
    if (currentActivityLog.length > 100) {
      currentActivityLog.removeAt(0);
    }
    
    await _firestore.collection('user_data').doc(userId).update({
      'activityLog': currentActivityLog,
    });
  }

  static Future<List<ActivityLog>> getActivityLog(String userId, {int? limit}) async {
    final userData = await getUserData(userId);
    final activityLogData = userData?['activityLog'] as List<dynamic>? ?? [];
    
    var activities = activityLogData
        .map((activity) => ActivityLog.fromMap(activity as Map<String, dynamic>))
        .toList();
    
    // Sort by timestamp descending (newest first)
    activities.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    if (limit != null && activities.length > limit) {
      activities = activities.take(limit).toList();
    }
    
    return activities;
  }

  // Search and Query Methods
  static Future<List<Task>> searchTasks(String userId, String query) async {
    final userData = await getUserData(userId);
    final tasks = parseTasksFromUserData(userData ?? {});
    
    final lowerQuery = query.toLowerCase();
    return tasks.where((task) {
      return task.title.toLowerCase().contains(lowerQuery) ||
             (task.description?.toLowerCase().contains(lowerQuery) ?? false) ||
             task.priority.toLowerCase().contains(lowerQuery) ||
             task.status.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  static Future<List<Note>> searchNotes(String userId, String query) async {
    final userData = await getUserData(userId);
    final notes = parseNotesFromUserData(userData ?? {});
    
    final lowerQuery = query.toLowerCase();
    return notes.where((note) {
      return note.title.toLowerCase().contains(lowerQuery) ||
             note.content.toLowerCase().contains(lowerQuery) ||
             (note.category?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  static Future<List<Project>> searchProjects(String userId, String query) async {
    final userData = await getUserData(userId);
    final projects = parseProjectsFromUserData(userData ?? {});
    
    final lowerQuery = query.toLowerCase();
    return projects.where((project) {
      return project.name.toLowerCase().contains(lowerQuery) ||
             (project.description?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  static Future<List<Task>> getTasksByStatus(String userId, String status) async {
    final userData = await getUserData(userId);
    final tasks = parseTasksFromUserData(userData ?? {});
    
    return tasks.where((task) => task.status.toLowerCase() == status.toLowerCase()).toList();
  }

  static Future<List<Task>> getTasksByPriority(String userId, String priority) async {
    final userData = await getUserData(userId);
    final tasks = parseTasksFromUserData(userData ?? {});
    
    return tasks.where((task) => task.priority.toLowerCase() == priority.toLowerCase()).toList();
  }

  static Future<List<Task>> getTasksByProject(String userId, String projectId) async {
    final userData = await getUserData(userId);
    final tasks = parseTasksFromUserData(userData ?? {});
    
    return tasks.where((task) => task.projectId == projectId).toList();
  }

  // Utility Methods
  static List<Task> parseTasksFromUserData(Map<String, dynamic> userData) {
    final tasksData = userData['tasks'] as List<dynamic>? ?? [];
    return tasksData.map((taskData) => Task.fromMap(taskData as Map<String, dynamic>)).toList();
  }

  static List<Project> parseProjectsFromUserData(Map<String, dynamic> userData) {
    final projectsData = userData['projects'] as List<dynamic>? ?? [];
    return projectsData.map((projectData) => Project.fromMap(projectData as Map<String, dynamic>)).toList();
  }

  static List<DailyTask> parseDailyTasksFromUserData(Map<String, dynamic> userData) {
    final dailyTasksData = userData['dailyTasks'] as List<dynamic>? ?? [];
    return dailyTasksData.map((dailyTaskData) => DailyTask.fromMap(dailyTaskData as Map<String, dynamic>)).toList();
  }

  static List<Note> parseNotesFromUserData(Map<String, dynamic> userData) {
    final notesData = userData['notes'] as List<dynamic>? ?? [];
    return notesData.map((noteData) => Note.fromMap(noteData as Map<String, dynamic>)).toList();
  }

  static Budget parseBudgetFromUserData(Map<String, dynamic> userData) {
    final budgetData = userData['budget'] as Map<String, dynamic>? ?? {};
    return Budget.fromMap(budgetData);
  }

  static UserProfile parseProfileFromUserData(Map<String, dynamic> userData) {
    final profileData = userData['profile'] as Map<String, dynamic>? ?? {};
    return UserProfile.fromMap(profileData);
  }

  static UserPreferences parsePreferencesFromUserData(Map<String, dynamic> userData) {
    final preferencesData = userData['preferences'] as Map<String, dynamic>? ?? {};
    return UserPreferences.fromMap(preferencesData);
  }

  static List<ActivityLog> parseActivityLogFromUserData(Map<String, dynamic> userData) {
    final activityLogData = userData['activityLog'] as List<dynamic>? ?? [];
    return activityLogData.map((activityData) => ActivityLog.fromMap(activityData as Map<String, dynamic>)).toList();
  }

  // Statistics Methods
  static Future<Map<String, int>> getTaskStatistics(String userId) async {
    final userData = await getUserData(userId);
    final tasks = parseTasksFromUserData(userData ?? {});
    
    return {
      'total': tasks.length,
      'completed': tasks.where((task) => task.status.toLowerCase() == 'completed' || task.isCompleted).length,
      'pending': tasks.where((task) => task.status.toLowerCase() == 'pending').length,
      'in_progress': tasks.where((task) => task.status.toLowerCase() == 'in_progress').length,
      'high_priority': tasks.where((task) => task.priority.toLowerCase() == 'high').length,
      'medium_priority': tasks.where((task) => task.priority.toLowerCase() == 'medium').length,
      'low_priority': tasks.where((task) => task.priority.toLowerCase() == 'low').length,
    };
  }

  static Future<Map<String, int>> getProjectStatistics(String userId) async {
    final userData = await getUserData(userId);
    final projects = parseProjectsFromUserData(userData ?? {});
    
    return {
      'total': projects.length,
      'active': projects.where((project) => project.status?.toLowerCase() == 'active').length,
      'completed': projects.where((project) => project.status?.toLowerCase() == 'completed').length,
      'on_hold': projects.where((project) => project.status?.toLowerCase() == 'on_hold').length,
    };
  }

  static Future<Map<String, double>> getBudgetSummary(String userId) async {
    final userData = await getUserData(userId);
    final budget = parseBudgetFromUserData(userData ?? {});
    
    return {
      'income': budget.income,
      'expenses': budget.expenses,
      'balance': budget.balance,
      'monthly_budget': budget.periods?['monthly']?.budget ?? 0.0,
      'monthly_spent': budget.periods?['monthly']?.spent ?? 0.0,
      'monthly_remaining': budget.periods?['monthly']?.remaining ?? 0.0,
    };
  }

  // Batch Operations
  static Future<void> batchUpdateTasks(String userId, List<Map<String, dynamic>> taskUpdates) async {
    final userData = await getUserData(userId);
    final currentTasks = List<Map<String, dynamic>>.from(
      userData?['tasks'] ?? [],
    );
    
    for (final update in taskUpdates) {
      final taskId = update['id'];
      final taskIndex = currentTasks.indexWhere((task) => task['id'] == taskId);
      
      if (taskIndex >= 0) {
        currentTasks[taskIndex] = {
          ...currentTasks[taskIndex],
          ...update,
          'updatedAt': DateTime.now().toIso8601String(),
        };
      }
    }
    
    await _firestore.collection('user_data').doc(userId).update({
      'tasks': currentTasks,
    });

    await _addActivityLog(userId, 'tasks_batch_updated', {
      'updatedCount': taskUpdates.length,
    });
  }

  static Future<void> batchDeleteTasks(String userId, List<String> taskIds) async {
    final userData = await getUserData(userId);
    final currentTasks = List<Map<String, dynamic>>.from(
      userData?['tasks'] ?? [],
    );
    
    currentTasks.removeWhere((task) => taskIds.contains(task['id']));
    
    await _firestore.collection('user_data').doc(userId).update({
      'tasks': currentTasks,
    });

    await _addActivityLog(userId, 'tasks_batch_deleted', {
      'deletedCount': taskIds.length,
    });
  }
}