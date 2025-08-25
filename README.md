# Clario - User Data Viewer

A Flutter mobile application that provides real-time data visualization from Firebase Firestore. This app is designed to read and display user data from the existing Clario Web application's Firebase database.

![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS%20%7C%20Web-blue)
![Flutter](https://img.shields.io/badge/Flutter-3.8.1+-02569B?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)

## 🚀 Features

- **Real-time Data Sync**: Live data synchronization with Firebase Firestore
- **Firebase Authentication**: Secure email/password authentication
- **User Profile Display**: Complete user profile information viewing
- **Task Management Viewer**: Display tasks with priority levels and status indicators
- **Project Progress Tracking**: Visual project progress with completion percentages
- **Budget Overview**: Financial data display (income, expenses, balance)
- **Multi-language Support**: Turkish and English localization
- **Dark Theme**: Modern dark UI design
- **Cross-platform**: Android, iOS, and Web support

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
- **MVVM Pattern**: Clean separation of concerns
- **StreamBuilder**: Real-time data updates
- **Responsive Design**: Adaptive UI for different screen sizes
- **Error Handling**: Comprehensive exception management

### Firebase Configuration
- **Project ID**: `platform-uygulamasi`
- **Authentication**: Email/Password
- **Database**: Firestore with `user_data` collection
- **Security**: Read-only access to ensure data integrity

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
git clone <repository-url>
cd clario_app
```

### 2. Install Dependencies
```bash
flutter clean
flutter pub get
```

### 3. Firebase Configuration
The app is pre-configured with Firebase settings. Configuration files included:
- `android/app/google-services.json` (Android)
- `ios/Runner/GoogleService-Info.plist` (iOS)
- `lib/firebase_options.dart` (All platforms)
- `web/index.html` (Web with Firebase SDK scripts)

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
├── main.dart                 # App entry point with Firebase initialization
├── user_data_app.dart       # Main application with authentication
├── firebase_options.dart    # Firebase configuration
└── models/
    └── user_data.dart       # Data models (planned)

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

## 🔐 Firebase Data Structure

The app reads from the following Firestore structure:

```json
{
  "user_data": {
    "userId": {
      "profile": {
        "name": "User Name",
        "email": "user@email.com",
        "phone": "+90xxxxxxxxx",
        "createdAt": "timestamp"
      },
      "tasks": [
        {
          "id": "task_id",
          "title": "Task Title",
          "description": "Task Description",
          "status": "pending|in_progress|completed",
          "priority": "low|medium|high",
          "dueDate": "timestamp"
        }
      ],
      "projects": [
        {
          "id": "project_id",
          "name": "Project Name",
          "description": "Project Description",
          "progress": 0.75,
          "completedTasks": 15,
          "totalTasks": 20
        }
      ],
      "budget": {
        "income": 50000,
        "expenses": 30000,
        "balance": 20000
      }
    }
  }
}
```

## 🎨 UI Components

### Authentication
- **LoginPage**: Email/password authentication with validation
- **AuthWrapper**: Automatic authentication state management

### Data Display
- **UserDataViewer**: Main data viewing interface
- **UserDataDisplay**: Structured data presentation
- **InfoCard**: Reusable card component for data sections

### Features
- **Real-time Updates**: StreamBuilder for live data sync
- **Error States**: Comprehensive error handling and user feedback
- **Loading States**: Progress indicators during data fetch
- **Empty States**: User-friendly messages when no data exists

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

## 🔒 Security Features

- **Read-only Access**: No write operations to maintain data integrity
- **Authentication Required**: All data access requires valid Firebase authentication
- **Error Handling**: Secure exception management without exposing sensitive data
- **Data Validation**: Input validation on all user interactions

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

- Flutter team for the excellent framework
- Firebase team for the robust backend services
- Contributors and testers who helped improve the application

## 📞 Support

For support, email [your-email@example.com] or create an issue in the repository.

---

**Note**: This application is designed as a read-only data viewer for the existing Clario Web application. For data modifications, please use the web interface.