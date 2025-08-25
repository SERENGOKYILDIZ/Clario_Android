# Clario - Task Management Mobile App

**Author:** Semi Eren Gökyıldız

A comprehensive Flutter mobile application for task and project management with full Firebase integration. This app provides complete CRUD operations and real-time synchronization with the Clario Web application.

![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS%20%7C%20Web-blue)
![Flutter](https://img.shields.io/badge/Flutter-3.8.1+-02569B?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)

## 🚀 Features

### 📱 **Complete Task Management**
- **Real-time Data Sync**: Live bidirectional synchronization with Firebase Firestore
- **Full CRUD Operations**: Create, Read, Update, Delete tasks, projects, and daily tasks
- **Advanced Task Features**: Task types (single/range), labels, subtasks, members, priority levels
- **Project Management**: Complete project lifecycle with members, status tracking, and color coding
- **Daily Tasks**: Scheduled recurring tasks with streak tracking and progress monitoring
- **Notes System**: Rich notes with shopping lists, categories, and tagging
- **Activity Logging**: Comprehensive activity tracking across all operations

### 💰 **Budget Management**
- **Comprehensive Budget Tracking**: Income, expenses, balance with period-based analysis
- **Transaction Management**: Add, categorize, and track financial transactions
- **Budget Goals**: Set and monitor savings goals with progress tracking
- **Multi-period Analysis**: Daily, weekly, monthly, yearly budget views
- **Category Management**: Custom expense and income categories

### 🔐 **Authentication & Security**
- **Firebase Authentication**: Secure email/password authentication shared with web app
- **User-based Data**: Secure access to personal data with proper isolation
- **Real-time Updates**: Instant synchronization across web and mobile platforms
- **Activity Monitoring**: Complete audit trail of user actions

### 🎨 **Modern UI/UX**
- **Dark Theme**: Modern dark UI design with responsive layouts
- **Responsive Design**: Adaptive UI for different screen sizes and orientations
- **Smart Loading States**: Comprehensive loading indicators and progress feedback
- **Error Handling**: User-friendly error messages with recovery options
- **Empty States**: Helpful messages and guidance when no data is available
- **Real-time Updates**: Instant UI updates when data changes across platforms

### 🌐 **Cross-Platform Compatibility**
- **Web App Integration**: Full compatibility with Clario Web application data structure
- **Data Model Synchronization**: Enhanced models supporting all web application fields
- **Bidirectional Sync**: Changes on mobile instantly reflect on web and vice versa
- **Field Mapping**: Smart mapping between mobile and web field names (tags↔labels, name↔title)

## 📱 Screenshots

### Login Screen
- Clean authentication interface
- Error handling with user-friendly messages
- Responsive design

### Data Dashboard
- Real-time user data display
- Structured information cards
- Visual progress indicators
- Raw JSON data viewer for debugging

## 🛠 Technical Stack

### Core Technologies
- **Flutter**: 3.8.1+
- **Firebase Core**: 3.15.2
- **Firebase Auth**: 5.7.0
- **Cloud Firestore**: 5.6.12
- **Firebase Storage**: 12.4.10

### Architecture
- **Enhanced MVVM Pattern**: Clean separation with comprehensive data models
- **Complete Data Models**: Task, Project, DailyTask, Note, Budget, UserProfile, ActivityLog
- **Full CRUD Operations**: Create, Read, Update, Delete across all data types
- **Real-time Synchronization**: StreamBuilder with bidirectional data flow
- **Web Compatibility Layer**: Field mapping and data structure alignment
- **Comprehensive Error Handling**: Exception management with user feedback

### Data Models
- **Task Model**: Enhanced with taskType, startDate, endDate, labels, subtasks, members
- **Project Model**: Web-compatible with members, title field support
- **DailyTask Model**: Scheduling with time, days, streak tracking
- **Note Model**: Rich notes with shopping lists and categorization
- **Budget Model**: Complex budget system with transactions, categories, goals
- **UserProfile Model**: Complete profile with professional and personal fields
- **ActivityLog Model**: Comprehensive activity tracking

### Firebase Integration
- **Project ID**: `platform-uygulamasi` (shared with Clario Web)
- **Authentication**: Email/Password (synchronized with web app)
- **Database**: Enhanced Firestore with complete `user_data` collection
- **Real-time Sync**: Bidirectional updates between web and mobile
- **CRUD Operations**: Full Create, Read, Update, Delete capabilities
- **Activity Logging**: Comprehensive user action tracking

### Web Application Compatibility
This mobile app is fully integrated with **Clario Web** - providing complete feature parity and data synchronization. All changes made in mobile app instantly appear in web application and vice versa.

## 📋 Prerequisites

Before running this application, ensure you have:

- Flutter SDK 3.8.1 or higher
- Dart SDK 2.19.0 or higher
- Android Studio / VS Code with Flutter extensions
- Firebase project access
- Android device/emulator or iOS device/simulator

## 🔧 Installation & Setup

### 1. Clone the Repository
```bash
git clone https://github.com/SERENGOKYILDIZ/Clario_Android.git
cd clario_app
```

### 2. Install Dependencies
```bash
flutter clean
flutter pub get
```

### 3. Firebase Configuration

#### Setup Configuration File
1. **Create `firebase_config.env` file** in the project root:
   ```bash
   # Copy the template
   cp firebase_config.env.example firebase_config.env
   ```
   
2. **Edit `firebase_config.env`** with your Firebase project details:
   ```env
   FIREBASE_API_KEY_WEB=your_web_api_key_here
   FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com
   FIREBASE_PROJECT_ID=your-project-id
   FIREBASE_STORAGE_BUCKET=your-project.firebasestorage.app
   FIREBASE_MESSAGING_SENDER_ID=your_messaging_sender_id
   FIREBASE_APP_ID_WEB=your_web_app_id
   FIREBASE_API_KEY_ANDROID=your_android_api_key
   FIREBASE_APP_ID_ANDROID=your_android_app_id
   ```

#### Pre-configured Files (Development Only)
The app includes pre-configured Firebase settings for development:
- `android/app/google-services.json` (Android)
- `ios/Runner/GoogleService-Info.plist` (iOS) 
- `lib/firebase_options.dart` (All platforms)
- `web/index.html` (Web with Firebase SDK scripts)

⚠️ **Important**: The `firebase_config.env` file is ignored by Git for security. Never commit API keys to version control.

### 4. Build & Run

#### Android
```bash
flutter run -d android
```

#### iOS
```bash
cd ios
pod install
cd ..
flutter run -d ios
```

#### Web
```bash
flutter run -d chrome --web-port=8080
```

## 🏗 Project Structure

```
lib/
├── main.dart                     # App entry point with Firebase initialization
├── user_data_app.dart           # Main application with authentication
├── firebase_options.dart        # Firebase configuration
├── config/
│   └── firebase_config_reader.dart # Configuration file reader utility
├── models/
│   └── app_models.dart          # Complete data models (Task, Project, DailyTask, Note, Budget, etc.)
├── services/
│   └── firebase_service.dart    # Comprehensive Firebase CRUD operations
├── pages/
│   ├── dashboard_page.dart      # Main dashboard with statistics
│   ├── tasks_page.dart          # Task management interface
│   ├── projects_page.dart       # Project management interface
│   ├── daily_tasks_page.dart    # Daily task scheduling
│   ├── budget_page.dart         # Budget management
│   └── profile_page.dart        # User profile management
└── widgets/
    ├── add_task_dialog.dart     # Task creation dialog
    ├── edit_task_dialog.dart    # Task editing dialog
    ├── add_project_dialog.dart  # Project creation dialog
    ├── edit_project_dialog.dart # Project editing dialog
    ├── add_daily_task_dialog.dart # Daily task creation
    └── budget_manager_dialog.dart # Budget management dialog

firebase_config.env              # Firebase API keys (Git ignored)
android/
├── app/
│   ├── build.gradle.kts     # Modern Kotlin DSL configuration
│   └── google-services.json # Firebase Android config
└── build.gradle.kts         # Project-level Gradle config

web/
└── index.html               # Web app with Firebase SDK scripts

ios/
└── Runner/
    └── GoogleService-Info.plist # Firebase iOS config
```

## 🔐 Enhanced Firebase Data Structure

The app provides full CRUD operations for the following comprehensive Firestore structure:

```json
{
  "user_data": {
    "userId": {
      "profile": {
        "name": "User Name",
        "username": "username",
        "email": "user@email.com",
        "phone": "+905551234567",
        "bio": "User biography",
        "location": "Istanbul, Turkey",
        "gender": "male",
        "birthDate": "1990-05-15",
        "jobTitle": "Software Developer",
        "company": "Tech Company",
        "website": "https://user.dev",
        "photoPATH": "profile_photo_url",
        "createdAt": "timestamp",
        "updatedAt": "timestamp"
      },
      "preferences": {
        "theme": "dark",
        "language": "tr",
        "timeZone": "Europe/Istanbul",
        "defaultView": "dashboard",
        "notificationSettings": {
          "email": true,
          "push": true,
          "reminderTime": "09:00"
        }
      },
      "tasks": [
        {
          "id": "task_id",
          "title": "Task Title",
          "description": "Task Description",
          "taskType": "single|range",
          "priority": "low|medium|high",
          "status": "pending|in_progress|completed|active",
          "projectId": "project_id",
          "startDate": "2024-01-15",
          "endDate": "2024-01-20",
          "dueDate": "2024-01-25",
          "labels": ["frontend", "urgent"],
          "assignedTo": "user_id",
          "members": ["user1", "user2"],
          "subtasks": [
            {
              "id": "subtask_id",
              "title": "Subtask Title",
              "completed": false
            }
          ],
          "createdAt": "timestamp",
          "completedAt": "timestamp",
          "updatedAt": "timestamp"
        }
      ],
      "projects": [
        {
          "id": "project_id",
          "title": "Project Title",
          "name": "Project Name",
          "description": "Project Description",
          "color": "#667eea",
          "status": "active|completed|on_hold",
          "members": ["user1", "user2", "user3"],
          "createdAt": "timestamp",
          "updatedAt": "timestamp"
        }
      ],
      "dailyTasks": [
        {
          "id": "daily_task_id",
          "title": "Daily Task Title",
          "description": "Daily task description",
          "category": "work|personal|health",
          "time": "09:30",
          "days": ["mon", "tue", "wed", "thu", "fri"],
          "status": "active|inactive|completed",
          "streak": 12,
          "lastCompleted": "timestamp",
          "schedule": {
            "repeat": "daily",
            "interval": 1
          },
          "progress": {
            "completed": 25,
            "total": 30
          },
          "createdAt": "timestamp",
          "updatedAt": "timestamp"
        }
      ],
      "notes": [
        {
          "id": "note_id",
          "title": "Note Title",
          "content": "Note content text",
          "type": "note|shoppingList",
          "category": "work|personal|shopping",
          "tags": ["meeting", "project", "notes"],
          "completed": false,
          "items": [
            {
              "id": "item_id",
              "text": "Shopping item",
              "completed": false
            }
          ],
          "createdAt": "timestamp",
          "updatedAt": "timestamp"
        }
      ],
      "budget": {
        "settings": {
          "currency": "TRY",
          "defaultPeriod": "monthly",
          "notifications": {
            "overspending": true,
            "budgetReminder": true,
            "billReminder": true
          }
        },
        "transactions": [
          {
            "id": "transaction_id",
            "type": "income|expense",
            "categoryId": "category_id",
            "amount": 15000,
            "description": "Salary - December 2024",
            "date": "2024-12-01",
            "createdAt": "timestamp"
          }
        ],
        "categories": [
          {
            "id": "category_id",
            "name": "Salary",
            "type": "income|expense",
            "color": "#4ade80",
            "icon": "💰",
            "createdAt": "timestamp"
          }
        ],
        "goals": [
          {
            "id": "goal_id",
            "name": "Emergency Fund",
            "targetAmount": 30000,
            "currentAmount": 12500,
            "deadline": "2024-12-31",
            "priority": "high|medium|low",
            "createdAt": "timestamp"
          }
        ],
        "periods": {
          "daily": {"budget": 0, "spent": 0, "remaining": 0},
          "weekly": {"budget": 0, "spent": 0, "remaining": 0},
          "monthly": {"budget": 0, "spent": 0, "remaining": 0, "income": 0, "expenses": 0, "balance": 0},
          "yearly": {"budget": 0, "spent": 0, "remaining": 0}
        }
      },
      "activityLog": [
        {
          "action": "task_created|task_updated|task_completed|project_created|etc",
          "description": "Action description",
          "taskId": "task_id",
          "userId": "user_id",
          "timestamp": "timestamp",
          "metadata": {
            "additionalInfo": "value"
          }
        }
      ]
    }
  }
}
```

## 🎨 UI Components & Features

### 🔐 Authentication
- **LoginPage**: Email/password authentication with validation and error handling
- **AuthWrapper**: Automatic authentication state management
- **Session Management**: Persistent login with secure token handling

### 📋 Main Pages
- **DashboardPage**: Real-time statistics, activity overview, and quick actions
- **TasksPage**: Comprehensive task management with filtering and sorting
- **ProjectsPage**: Project lifecycle management with member collaboration
- **DailyTasksPage**: Recurring task scheduling with streak tracking
- **BudgetPage**: Financial management with transaction tracking
- **ProfilePage**: User profile management and preferences

### ➕ Interactive Dialogs
- **AddTaskDialog**: Task creation with advanced options (type, dates, labels, members)
- **EditTaskDialog**: Task modification with status and priority management
- **AddProjectDialog**: Project creation with color coding and member assignment
- **EditProjectDialog**: Project updates with progress tracking
- **AddDailyTaskDialog**: Daily task scheduling with time and day selection
- **BudgetManagerDialog**: Transaction management and category assignment

### 📊 Data Visualization
- **Real-time Dashboards**: Live statistics with automatic updates
- **Progress Indicators**: Visual progress tracking for tasks and projects
- **Budget Charts**: Financial overview with income/expense breakdown
- **Activity Timeline**: Comprehensive activity logging with timestamps
- **Streak Counters**: Daily task completion tracking

### 🔄 Real-time Features
- **Live Data Sync**: Instant updates across web and mobile platforms
- **StreamBuilder Integration**: Efficient real-time data streaming
- **Push Notifications**: Task reminders and activity notifications
- **Background Sync**: Data synchronization when app is backgrounded
- **Conflict Resolution**: Smart handling of concurrent data modifications

### 🎨 User Experience
- **Dark Theme**: Modern dark UI with consistent design language
- **Responsive Layout**: Adaptive design for tablets and phones
- **Loading States**: Skeleton screens and progress indicators
- **Error Handling**: User-friendly error messages with recovery options
- **Empty States**: Helpful guidance when no data is available
- **Gesture Support**: Swipe actions and long-press menus
- **Accessibility**: Screen reader support and high contrast options

## 🔧 Configuration Details

### Android Configuration
- **Min SDK**: 23 (required for Firebase Auth)
- **Target SDK**: Latest
- **NDK Version**: 27.0.12077973 (Firebase compatibility)
- **Build System**: Kotlin DSL with modern Gradle plugins

### Gradle Configuration
```kotlin
// app/build.gradle.kts
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    ndkVersion = "27.0.12077973"
    defaultConfig {
        minSdk = 23
    }
}
```

## 🌐 Localization

The app supports multiple languages:
- **Turkish (tr)**: Primary language
- **English (en)**: Secondary language

Localization includes:
- UI text translation
- Error message localization
- Date/time formatting

## 🔒 Security & API Key Management

### 🔐 Firebase API Keys

#### ⚠️ Current Status
This project uses a configuration-based approach for Firebase API keys:

**Configuration File Approach:**
- `firebase_config.env` contains all Firebase configuration (Git ignored)
- `lib/firebase_options.dart` loads configuration from the env file
- `lib/config/firebase_config_reader.dart` utility for reading config

**Still visible in source:**
- `web/index.html` (for web platform compatibility)
- `android/app/google-services.json` (Android platform requirements)

### 🚨 Security Recommendations

#### For Production Use:
1. **Never commit real API keys** to public repositories
2. **Use environment variables** for sensitive configuration
3. **Implement Firebase Security Rules** to restrict access
4. **Use Firebase App Check** for additional security

#### Before Going Public:
1. Replace API keys with environment variables
2. Update Firebase Security Rules to production-ready settings
3. Enable Firebase App Check
4. Use different Firebase projects for development and production

### 🛠 How to Secure Your Firebase Keys

#### 1. Configuration File Approach (Currently Implemented)
```env
# firebase_config.env (Git ignored)
FIREBASE_API_KEY_WEB=your_web_api_key_here
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com
# ... other config keys
```

```dart
// lib/config/firebase_config_reader.dart
class FirebaseConfigReader {
  static Future<Map<String, String>> loadConfig() async {
    final file = File('firebase_config.env');
    // Read and parse configuration
  }
}
```

#### 2. .gitignore Configuration (Already Implemented)
The following files are excluded from version control:
```
# Firebase Configuration
firebase_config.env
*.env

# Optional: Uncomment to ignore platform-specific files
# lib/firebase_options.dart
# android/app/google-services.json
# ios/Runner/GoogleService-Info.plist
```

#### 3. Firebase Security Rules Example
```javascript
// Firestore Security Rules for Full CRUD Operations
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read and write their own data
    match /user_data/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 📋 Security Checklist

- [ ] Replace hardcoded API keys with environment variables
- [ ] Set up proper Firebase Security Rules
- [ ] Enable Firebase App Check
- [ ] Use different projects for dev/staging/production
- [ ] Regularly rotate API keys
- [ ] Monitor Firebase usage and costs
- [ ] Enable audit logging

### 🔗 Security Resources

- [Firebase Security Best Practices](https://firebase.google.com/docs/rules/security)
- [Flutter Environment Variables](https://flutter.dev/docs/deployment/flavors)
- [Firebase App Check](https://firebase.google.com/docs/app-check)

### 🔒 Additional Security Features

- **Full CRUD Access**: Complete Create, Read, Update, Delete operations with proper user isolation
- **Authentication Required**: All data access requires valid Firebase authentication
- **User Data Isolation**: Users can only access their own data through secure Firebase rules
- **Error Handling**: Secure exception management without exposing sensitive data
- **Input Validation**: Comprehensive validation on all user interactions
- **Activity Logging**: Complete audit trail of all user actions

### ⚠️ Security Notice
**Important**: This project contains Firebase API keys for development purposes. For production use:
- Replace API keys with environment variables
- Implement proper Firebase Security Rules
- Enable Firebase App Check
- Always follow security best practices when deploying to production

## 🚀 Performance Optimizations

- **StreamBuilder**: Efficient real-time data updates
- **Const Widgets**: Optimized widget rendering where possible
- **Lazy Loading**: On-demand data loading for large datasets
- **Memory Management**: Proper stream subscription disposal

## 🐛 Troubleshooting

### Common Issues

#### Firebase Initialization Error
```
[core/no-app] No Firebase App '[DEFAULT]' has been created
```
**Solution**: Ensure Firebase.initializeApp() is called in main.dart before runApp()

#### Android Build Issues
```
NDK version mismatch
```
**Solution**: Use NDK version 27.0.12077973 in build.gradle.kts

#### Web Firebase Errors
```
FirebaseException type error
```
**Solution**: Ensure Firebase SDK scripts are included in web/index.html

## 📝 Development Guidelines

### Code Style
- Follow Flutter/Dart style guidelines
- Use meaningful variable and function names
- Add comments for complex logic
- Maintain consistent indentation

### Git Workflow
- Use descriptive commit messages
- Follow conventional commit format
- Create feature branches for new developments
- Test thoroughly before merging

### Testing
- Write unit tests for business logic
- Implement widget tests for UI components
- Perform integration testing with Firebase
- Test on multiple devices and platforms

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Flutter Team**: For the excellent cross-platform framework
- **Firebase Team**: For the robust backend services and real-time database
- **Clario Web Project**: The foundation web application that this mobile viewer complements
- **Open Source Community**: For the tools and libraries that made this project possible
- **Modern Web Standards**: For enabling responsive design and performance optimizations

## 📚 Related Projects

- **[Clario Web](https://github.com/SERENGOKYILDIZ/Clario_Web)**: The comprehensive web application for task and project management
- **Clario Mobile**: This Flutter application with full CRUD capabilities and real-time synchronization

## 📞 Support & Contact

**Author:** Semi Eren Gökyıldız

- **Email:** [gokyildizsemieren@gmail.com](mailto:gokyildizsemieren@gmail.com)
- **GitHub:** [SERENGOKYILDIZ](https://github.com/SERENGOKYILDIZ)
- **LinkedIn:** [Semi Eren Gökyıldız](https://www.linkedin.com/in/semi-eren-gokyildiz/)
- **Web Application:** [Clario Web - Task Management](https://github.com/SERENGOKYILDIZ/Clario_Web)

For support, email the author or create an issue in the repository.

---

## 📦 Key Features Summary

✓ **Complete CRUD Operations**: Create, Read, Update, Delete for all data types
✓ **Real-time Synchronization**: Bidirectional sync between web and mobile
✓ **Advanced Task Management**: Task types, scheduling, labels, subtasks, collaboration
✓ **Project Collaboration**: Multi-user projects with member management
✓ **Daily Task Scheduling**: Recurring tasks with streak tracking
✓ **Comprehensive Budget System**: Transactions, categories, goals, period analysis
✓ **Rich Notes System**: Note types, shopping lists, categorization
✓ **Activity Logging**: Complete audit trail of user actions
✓ **Modern UI/UX**: Dark theme, responsive design, accessibility support
✓ **Cross-platform Compatibility**: Perfect sync with web application

**Note**: This application provides complete task and project management capabilities with full integration to the [Clario Web application](https://github.com/SERENGOKYILDIZ/Clario_Web). All data is synchronized in real-time between platforms, providing a seamless experience across web and mobile.

**Created with ❤️ by Semi Eren Gökyıldız**