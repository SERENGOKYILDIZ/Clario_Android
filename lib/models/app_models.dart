class Task {
  final String? id;
  final String title;
  final String? description;
  final String priority; // low, medium, high
  final String status; // pending, in_progress, completed, active
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? projectId;
  final String? category;
  final DateTime? dueDate;
  final bool isCompleted;
  final String? assignedTo;
  final List<String>? tags;
  
  // Web uygulamasından eklenen alanlar
  final String taskType; // single, range
  final DateTime? startDate; // range tasklar için
  final DateTime? endDate; // range tasklar için
  final List<String>? labels; // web'deki labels
  final DateTime? completedAt; // tamamlanma tarihi
  final List<Map<String, dynamic>>? subtasks; // alt görevler
  final List<String>? members; // görev üyeleri

  Task({
    this.id,
    required this.title,
    this.description,
    this.priority = 'medium',
    this.status = 'pending',
    this.createdAt,
    this.updatedAt,
    this.projectId,
    this.category,
    this.dueDate,
    this.isCompleted = false,
    this.assignedTo,
    this.tags,
    this.taskType = 'single',
    this.startDate,
    this.endDate,
    this.labels,
    this.completedAt,
    this.subtasks,
    this.members,
  });

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'] ?? '',
      description: map['description'],
      priority: map['priority'] ?? 'medium',
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] is String 
          ? DateTime.tryParse(map['createdAt']) 
          : map['createdAt']?.toDate(),
      updatedAt: map['updatedAt'] is String 
          ? DateTime.tryParse(map['updatedAt']) 
          : map['updatedAt']?.toDate(),
      projectId: map['projectId'],
      category: map['category'],
      dueDate: map['dueDate'] is String 
          ? DateTime.tryParse(map['dueDate']) 
          : map['dueDate']?.toDate(),
      isCompleted: map['isCompleted'] ?? (map['status'] == 'completed'),
      assignedTo: map['assignedTo'],
      tags: map['tags'] != null ? List<String>.from(map['tags']) : null,
      // Web uygulamasından eklenen alanlar
      taskType: map['taskType'] ?? 'single',
      startDate: map['startDate'] is String 
          ? DateTime.tryParse(map['startDate']) 
          : map['startDate']?.toDate(),
      endDate: map['endDate'] is String 
          ? DateTime.tryParse(map['endDate']) 
          : map['endDate']?.toDate(),
      labels: map['labels'] != null ? List<String>.from(map['labels']) : null,
      completedAt: map['completedAt'] is String 
          ? DateTime.tryParse(map['completedAt']) 
          : map['completedAt']?.toDate(),
      subtasks: map['subtasks'] != null 
          ? List<Map<String, dynamic>>.from(map['subtasks']) 
          : null,
      members: map['members'] != null ? List<String>.from(map['members']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      if (description != null) 'description': description,
      'priority': priority,
      'status': status,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      if (projectId != null) 'projectId': projectId,
      if (category != null) 'category': category,
      if (dueDate != null) 'dueDate': dueDate!.toIso8601String(),
      'isCompleted': isCompleted,
      if (assignedTo != null) 'assignedTo': assignedTo,
      if (tags != null) 'tags': tags,
      // Web uygulamasından eklenen alanlar
      'taskType': taskType,
      if (startDate != null) 'startDate': startDate!.toIso8601String(),
      if (endDate != null) 'endDate': endDate!.toIso8601String(),
      if (labels != null) 'labels': labels,
      if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
      if (subtasks != null) 'subtasks': subtasks,
      if (members != null) 'members': members,
    };
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? priority,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? projectId,
    String? category,
    DateTime? dueDate,
    bool? isCompleted,
    String? assignedTo,
    List<String>? tags,
    String? taskType,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? labels,
    DateTime? completedAt,
    List<Map<String, dynamic>>? subtasks,
    List<String>? members,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      projectId: projectId ?? this.projectId,
      category: category ?? this.category,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      assignedTo: assignedTo ?? this.assignedTo,
      tags: tags ?? this.tags,
      taskType: taskType ?? this.taskType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      labels: labels ?? this.labels,
      completedAt: completedAt ?? this.completedAt,
      subtasks: subtasks ?? this.subtasks,
      members: members ?? this.members,
    );
  }
}

class DailyTask {
  final String? id;
  final String title;
  final String? description;
  final bool isCompleted;
  final DateTime? createdAt;
  final DateTime? completedAt;
  final String? category;
  final int? order;
  
  // Web uygulamasından eklenen alanlar
  final String? time; // saat bilgisi (HH:mm formatı)
  final List<String>? days; // hangi günler (mon, tue, wed, etc.)
  final String status; // active, inactive, completed
  final int streak; // kaç gündür devam ediyor
  final DateTime? lastCompleted; // son tamamlanma tarihi
  final Map<String, dynamic>? schedule; // zamanlama ayarları
  final Map<String, dynamic>? progress; // ilerleme bilgileri

  DailyTask({
    this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    this.createdAt,
    this.completedAt,
    this.category,
    this.order,
    this.time,
    this.days,
    this.status = 'active',
    this.streak = 0,
    this.lastCompleted,
    this.schedule,
    this.progress,
  });

  factory DailyTask.fromMap(Map<String, dynamic> map) {
    return DailyTask(
      id: map['id'],
      title: map['title'] ?? '',
      description: map['description'],
      isCompleted: map['isCompleted'] ?? false,
      createdAt: map['createdAt'] is String 
          ? DateTime.tryParse(map['createdAt']) 
          : map['createdAt']?.toDate(),
      completedAt: map['completedAt'] is String 
          ? DateTime.tryParse(map['completedAt']) 
          : map['completedAt']?.toDate(),
      category: map['category'],
      order: map['order'],
      // Web uygulamasından eklenen alanlar
      time: map['time'],
      days: map['days'] != null ? List<String>.from(map['days']) : null,
      status: map['status'] ?? 'active',
      streak: map['streak'] ?? 0,
      lastCompleted: map['lastCompleted'] is String 
          ? DateTime.tryParse(map['lastCompleted']) 
          : map['lastCompleted']?.toDate(),
      schedule: map['schedule'],
      progress: map['progress'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      if (description != null) 'description': description,
      'isCompleted': isCompleted,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (completedAt != null) 'completedAt': completedAt!.toIso8601String(),
      if (category != null) 'category': category,
      if (order != null) 'order': order,
      // Web uygulamasından eklenen alanlar
      if (time != null) 'time': time,
      if (days != null) 'days': days,
      'status': status,
      'streak': streak,
      if (lastCompleted != null) 'lastCompleted': lastCompleted!.toIso8601String(),
      if (schedule != null) 'schedule': schedule,
      if (progress != null) 'progress': progress,
    };
  }

  DailyTask copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? completedAt,
    String? category,
    int? order,
    String? time,
    List<String>? days,
    String? status,
    int? streak,
    DateTime? lastCompleted,
    Map<String, dynamic>? schedule,
    Map<String, dynamic>? progress,
  }) {
    return DailyTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      category: category ?? this.category,
      order: order ?? this.order,
      time: time ?? this.time,
      days: days ?? this.days,
      status: status ?? this.status,
      streak: streak ?? this.streak,
      lastCompleted: lastCompleted ?? this.lastCompleted,
      schedule: schedule ?? this.schedule,
      progress: progress ?? this.progress,
    );
  }
}

class Project {
  final String? id;
  final String name;
  final String? description;
  final String? color;
  final double? progress;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? status;
  final DateTime? dueDate;
  final String? category;
  final List<String>? tags;
  final String? ownerId;
  
  // Web uygulamasından eklenen alanlar
  final List<String>? members; // proje üyeleri
  final String? title; // web'de title kullanılıyor

  Project({
    this.id,
    required this.name,
    this.description,
    this.color,
    this.progress,
    this.createdAt,
    this.updatedAt,
    this.status,
    this.dueDate,
    this.category,
    this.tags,
    this.ownerId,
    this.members,
    this.title,
  });

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'],
      // Web'de title kullanılıyor, mobilde name. İkisini de destekle
      name: map['name'] ?? map['title'] ?? '',
      description: map['description'],
      color: map['color'],
      progress: map['progress']?.toDouble(),
      createdAt: map['createdAt'] is String 
          ? DateTime.tryParse(map['createdAt']) 
          : map['createdAt']?.toDate(),
      updatedAt: map['updatedAt'] is String 
          ? DateTime.tryParse(map['updatedAt']) 
          : map['updatedAt']?.toDate(),
      status: map['status'],
      dueDate: map['dueDate'] is String 
          ? DateTime.tryParse(map['dueDate']) 
          : map['dueDate']?.toDate(),
      category: map['category'],
      tags: map['tags'] != null ? List<String>.from(map['tags']) : null,
      ownerId: map['ownerId'],
      // Web uygulamasından eklenen alanlar
      members: map['members'] != null ? List<String>.from(map['members']) : null,
      title: map['title'], // web'deki title alanını sakla
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      if (title != null) 'title': title, // Web uygulaması için title alanı
      if (description != null) 'description': description,
      if (color != null) 'color': color,
      if (progress != null) 'progress': progress,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      if (status != null) 'status': status,
      if (dueDate != null) 'dueDate': dueDate!.toIso8601String(),
      if (category != null) 'category': category,
      if (tags != null) 'tags': tags,
      if (ownerId != null) 'ownerId': ownerId,
      if (members != null) 'members': members, // Web uygulaması için members alanı
    };
  }

  Project copyWith({
    String? id,
    String? name,
    String? description,
    String? color,
    double? progress,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? status,
    DateTime? dueDate,
    String? category,
    List<String>? tags,
    String? ownerId,
    List<String>? members, // Web uygulaması alanı
    String? title, // Web uygulaması alanı
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      ownerId: ownerId ?? this.ownerId,
      members: members ?? this.members,
      title: title ?? this.title,
    );
  }
}

class BudgetPeriod {
  final double budget;
  final double spent;
  final double remaining;

  BudgetPeriod({
    this.budget = 0.0,
    this.spent = 0.0,
    this.remaining = 0.0,
  });

  factory BudgetPeriod.fromMap(Map<String, dynamic> map) {
    return BudgetPeriod(
      budget: (map['budget'] ?? 0).toDouble(),
      spent: (map['spent'] ?? 0).toDouble(),
      remaining: (map['remaining'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'budget': budget,
      'spent': spent,
      'remaining': remaining,
    };
  }
}

class BudgetSettings {
  final String currency;
  final String defaultPeriod;
  final Map<String, bool> notifications;

  BudgetSettings({
    this.currency = 'TRY',
    this.defaultPeriod = 'monthly',
    this.notifications = const {
      'overspending': true,
      'budgetReminder': true,
      'billReminder': true,
    },
  });

  factory BudgetSettings.fromMap(Map<String, dynamic> map) {
    return BudgetSettings(
      currency: map['currency'] ?? 'TRY',
      defaultPeriod: map['defaultPeriod'] ?? 'monthly',
      notifications: Map<String, bool>.from(map['notifications'] ?? {
        'overspending': true,
        'budgetReminder': true,
        'billReminder': true,
      }),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'currency': currency,
      'defaultPeriod': defaultPeriod,
      'notifications': notifications,
    };
  }
}

class Budget {
  final BudgetSettings? settings;
  final List<Map<String, dynamic>>? categories;
  final List<Map<String, dynamic>>? transactions;
  final Map<String, BudgetPeriod>? periods;
  final List<Map<String, dynamic>>? goals;
  final DateTime? updatedAt;

  // Simplified fields for backward compatibility
  final double income;
  final double expenses;
  final double balance;

  Budget({
    this.settings,
    this.categories,
    this.transactions,
    this.periods,
    this.goals,
    this.updatedAt,
    this.income = 0.0,
    this.expenses = 0.0,
    this.balance = 0.0,
  });

  factory Budget.fromMap(Map<String, dynamic> map) {
    // Handle both old simple structure and new complex structure
    if (map.containsKey('settings') || map.containsKey('periods')) {
      // New complex structure
      Map<String, BudgetPeriod>? periodsMap;
      if (map['periods'] != null) {
        periodsMap = {};
        final periodsData = map['periods'] as Map<String, dynamic>;
        periodsData.forEach((key, value) {
          periodsMap![key] = BudgetPeriod.fromMap(value as Map<String, dynamic>);
        });
      }

      return Budget(
        settings: map['settings'] != null 
            ? BudgetSettings.fromMap(map['settings'] as Map<String, dynamic>) 
            : null,
        categories: map['categories'] != null 
            ? List<Map<String, dynamic>>.from(map['categories']) 
            : null,
        transactions: map['transactions'] != null 
            ? List<Map<String, dynamic>>.from(map['transactions']) 
            : null,
        periods: periodsMap,
        goals: map['goals'] != null 
            ? List<Map<String, dynamic>>.from(map['goals']) 
            : null,
        updatedAt: map['updatedAt'] is String 
            ? DateTime.tryParse(map['updatedAt']) 
            : map['updatedAt']?.toDate(),
        income: periodsMap?['monthly']?.budget ?? 0.0,
        expenses: periodsMap?['monthly']?.spent ?? 0.0,
        balance: periodsMap?['monthly']?.remaining ?? 0.0,
      );
    } else {
      // Old simple structure
      return Budget(
        income: (map['income'] ?? 0).toDouble(),
        expenses: (map['expenses'] ?? 0).toDouble(),
        balance: (map['balance'] ?? 0).toDouble(),
        updatedAt: map['updatedAt'] is String 
            ? DateTime.tryParse(map['updatedAt']) 
            : map['updatedAt']?.toDate(),
      );
    }
  }

  Map<String, dynamic> toMap() {
    if (settings != null || periods != null) {
      // New complex structure
      Map<String, dynamic>? periodsMap;
      if (periods != null) {
        periodsMap = {};
        periods!.forEach((key, value) {
          periodsMap![key] = value.toMap();
        });
      }

      return {
        if (settings != null) 'settings': settings!.toMap(),
        if (categories != null) 'categories': categories,
        if (transactions != null) 'transactions': transactions,
        if (periodsMap != null) 'periods': periodsMap,
        if (goals != null) 'goals': goals,
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      };
    } else {
      // Old simple structure
      return {
        'income': income,
        'expenses': expenses,
        'balance': balance,
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      };
    }
  }
}

class UserProfile {
  final String? name;
  final String? username;
  final String? email;
  final String? phone;
  final String? bio;
  final String? location;
  final String? gender;
  final String? birthDate;
  final String? jobTitle;
  final String? company;
  final String? website;
  final String? photoPATH;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserProfile({
    this.name,
    this.username,
    this.email,
    this.phone,
    this.bio,
    this.location,
    this.gender,
    this.birthDate,
    this.jobTitle,
    this.company,
    this.website,
    this.photoPATH,
    this.createdAt,
    this.updatedAt,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'],
      username: map['username'],
      email: map['email'],
      phone: map['phone'],
      bio: map['bio'],
      location: map['location'],
      gender: map['gender'],
      birthDate: map['birthDate'],
      jobTitle: map['jobTitle'],
      company: map['company'],
      website: map['website'],
      photoPATH: map['photoPATH'],
      createdAt: map['createdAt'] is String 
          ? DateTime.tryParse(map['createdAt']) 
          : map['createdAt']?.toDate(),
      updatedAt: map['updatedAt'] is String 
          ? DateTime.tryParse(map['updatedAt']) 
          : map['updatedAt']?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (name != null) 'name': name,
      if (username != null) 'username': username,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (bio != null) 'bio': bio,
      if (location != null) 'location': location,
      if (gender != null) 'gender': gender,
      if (birthDate != null) 'birthDate': birthDate,
      if (jobTitle != null) 'jobTitle': jobTitle,
      if (company != null) 'company': company,
      if (website != null) 'website': website,
      if (photoPATH != null) 'photoPATH': photoPATH,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? name,
    String? username,
    String? email,
    String? phone,
    String? bio,
    String? location,
    String? gender,
    String? birthDate,
    String? jobTitle,
    String? company,
    String? website,
    String? photoPATH,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      website: website ?? this.website,
      photoPATH: photoPATH ?? this.photoPATH,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ActivityLog {
  final String action;
  final String? userId;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  ActivityLog({
    required this.action,
    this.userId,
    required this.timestamp,
    this.metadata,
  });

  factory ActivityLog.fromMap(Map<String, dynamic> map) {
    return ActivityLog(
      action: map['action'] ?? '',
      userId: map['userId'],
      timestamp: map['timestamp'] is String 
          ? DateTime.parse(map['timestamp']) 
          : map['timestamp']?.toDate() ?? DateTime.now(),
      metadata: map['metadata'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'action': action,
      if (userId != null) 'userId': userId,
      'timestamp': timestamp.toIso8601String(),
      if (metadata != null) 'metadata': metadata,
    };
  }
}

class UserPreferences {
  final String theme;
  final String language;
  final String timeZone;
  final String defaultView;
  final Map<String, dynamic> notificationSettings;

  UserPreferences({
    this.theme = 'dark',
    this.language = 'tr',
    this.timeZone = 'Europe/Istanbul',
    this.defaultView = 'dashboard',
    this.notificationSettings = const {
      'email': true,
      'push': true,
      'reminderTime': '09:00',
    },
  });

  factory UserPreferences.fromMap(Map<String, dynamic> map) {
    return UserPreferences(
      theme: map['theme'] ?? 'dark',
      language: map['language'] ?? 'tr',
      timeZone: map['timeZone'] ?? 'Europe/Istanbul',
      defaultView: map['defaultView'] ?? 'dashboard',
      notificationSettings: Map<String, dynamic>.from(
        map['notificationSettings'] ?? {
          'email': true,
          'push': true,
          'reminderTime': '09:00',
        },
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'theme': theme,
      'language': language,
      'timeZone': timeZone,
      'defaultView': defaultView,
      'notificationSettings': notificationSettings,
    };
  }
}

// Note model to match web application
class Note {
  final String? id;
  final String title;
  final String content;
  final String type; // note, shoppingList
  final String? category;
  final List<String>? tags;
  final bool completed;
  final List<Map<String, dynamic>>? items; // for shopping lists
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Note({
    this.id,
    required this.title,
    required this.content,
    this.type = 'note',
    this.category,
    this.tags,
    this.completed = false,
    this.items,
    this.createdAt,
    this.updatedAt,
  });

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      type: map['type'] ?? 'note',
      category: map['category'],
      tags: map['tags'] != null ? List<String>.from(map['tags']) : null,
      completed: map['completed'] ?? false,
      items: map['items'] != null 
          ? List<Map<String, dynamic>>.from(map['items']) 
          : null,
      createdAt: map['createdAt'] is String 
          ? DateTime.tryParse(map['createdAt']) 
          : map['createdAt']?.toDate(),
      updatedAt: map['updatedAt'] is String 
          ? DateTime.tryParse(map['updatedAt']) 
          : map['updatedAt']?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'content': content,
      'type': type,
      if (category != null) 'category': category,
      if (tags != null) 'tags': tags,
      'completed': completed,
      if (items != null) 'items': items,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  Note copyWith({
    String? id,
    String? title,
    String? content,
    String? type,
    String? category,
    List<String>? tags,
    bool? completed,
    List<Map<String, dynamic>>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      type: type ?? this.type,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      completed: completed ?? this.completed,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Complete User Data model that matches web app structure
class CompleteUserData {
  final UserProfile? profile;
  final UserPreferences? preferences;
  final List<Task>? tasks;
  final List<Project>? projects;
  final List<DailyTask>? dailyTasks;
  final List<Note>? notes; // Web uygulamasından eklenen notlar
  final List<ActivityLog>? activityLog;
  final Budget? budget;

  CompleteUserData({
    this.profile,
    this.preferences,
    this.tasks,
    this.projects,
    this.dailyTasks,
    this.notes,
    this.activityLog,
    this.budget,
  });

  factory CompleteUserData.fromMap(Map<String, dynamic> map) {
    return CompleteUserData(
      profile: map['profile'] != null 
          ? UserProfile.fromMap(map['profile'] as Map<String, dynamic>)
          : null,
      preferences: map['preferences'] != null 
          ? UserPreferences.fromMap(map['preferences'] as Map<String, dynamic>)
          : null,
      tasks: map['tasks'] != null 
          ? (map['tasks'] as List<dynamic>)
              .map((task) => Task.fromMap(task as Map<String, dynamic>))
              .toList()
          : null,
      projects: map['projects'] != null 
          ? (map['projects'] as List<dynamic>)
              .map((project) => Project.fromMap(project as Map<String, dynamic>))
              .toList()
          : null,
      dailyTasks: map['dailyTasks'] != null 
          ? (map['dailyTasks'] as List<dynamic>)
              .map((dailyTask) => DailyTask.fromMap(dailyTask as Map<String, dynamic>))
              .toList()
          : null,
      notes: map['notes'] != null 
          ? (map['notes'] as List<dynamic>)
              .map((note) => Note.fromMap(note as Map<String, dynamic>))
              .toList()
          : null,
      activityLog: map['activityLog'] != null 
          ? (map['activityLog'] as List<dynamic>)
              .map((activity) => ActivityLog.fromMap(activity as Map<String, dynamic>))
              .toList()
          : null,
      budget: map['budget'] != null 
          ? Budget.fromMap(map['budget'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (profile != null) 'profile': profile!.toMap(),
      if (preferences != null) 'preferences': preferences!.toMap(),
      if (tasks != null) 'tasks': tasks!.map((task) => task.toMap()).toList(),
      if (projects != null) 'projects': projects!.map((project) => project.toMap()).toList(),
      if (dailyTasks != null) 'dailyTasks': dailyTasks!.map((dailyTask) => dailyTask.toMap()).toList(),
      if (notes != null) 'notes': notes!.map((note) => note.toMap()).toList(),
      if (activityLog != null) 'activityLog': activityLog!.map((activity) => activity.toMap()).toList(),
      if (budget != null) 'budget': budget!.toMap(),
    };
  }
}