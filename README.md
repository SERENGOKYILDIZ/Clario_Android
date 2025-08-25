# Clario - Planning Application

**Author:** Semi Eren Gökyıldız

A Flutter mobile application that provides real-time data visualization from Firebase Firestore. This app is designed to read and display user data from the existing Clario Web application's Firebase database.

![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS%20%7C%20Web-blue)
![Flutter](https://img.shields.io/badge/Flutter-3.8.1+-02569B?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)

## 🚀 Features

### 📱 **Mobile Data Viewer**
- **Real-time Data Sync**: Live data synchronization with Firebase Firestore
- **Firebase Authentication**: Secure email/password authentication shared with web app
- **User Profile Display**: Complete user profile information viewing from web app
- **Task Management Viewer**: Display tasks with basic information from web application
- **Project Management Viewer**: Display projects with basic information from web application
- **Budget Data Viewer**: Display budget information (income, expenses, balance) from web app
- **Multi-language Support**: Turkish and English localization
- **Raw Data Viewer**: JSON data display for debugging purposes

### 🔐 **Authentication & Security**
- **Firebase Authentication**: Secure email/password authentication shared with web app
- **User-based Data**: Secure access to personal data only
- **Read-only Access**: No write operations to maintain data integrity
- **Session Management**: Automatic authentication state management

### 🎨 **Modern UI/UX**
- **Dark Theme**: Modern dark UI design
- **Responsive Design**: Adaptive UI for different screen sizes
- **Loading States**: Comprehensive loading indicators and progress feedback
- **Error Handling**: User-friendly error messages and recovery options
- **Empty States**: Helpful messages when no data is available
- **Real-time Updates**: Instant UI updates when data changes in web app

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
- **Project ID**: `platform-uygulamasi` (shared with Clario Web)
- **Authentication**: Email/Password (synchronized with web app)
- **Database**: Firestore with comprehensive `user_data` collection structure
- **Security**: Read-only access to ensure data integrity
- **Real-time Sync**: Instant updates when data changes in web application

### Related Web Application
This mobile app is the companion viewer for **Clario Web** - a comprehensive project and task management application. The mobile version provides read-only access to view data created in the web application.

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
├── main.dart                 # App entry point with Firebase initialization
├── user_data_app.dart       # Main application with authentication
├── firebase_options.dart    # Firebase configuration
├── config/
│   └── firebase_config_reader.dart # Configuration file reader utility
└── models/
    └── user_data.dart       # Data models (planned)

firebase_config.env          # Firebase API keys (Git ignored)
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
        "createdAt": "timestamp"
      },
      "tasks": [
        {
          "title": "Task Title",
          "description": "Task Description",
          "status": "pending|completed",
          "priority": "low|medium|high"
        }
      ],
      "projects": [
        {
          "name": "Project Name",
          "description": "Project Description"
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
// Firestore Security Rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read their own data
    match /user_data/{userId} {
      allow read: if request.auth != null && request.auth.uid == userId;
      allow write: if false; // Read-only app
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

- **Read-only Access**: No write operations to maintain data integrity
- **Authentication Required**: All data access requires valid Firebase authentication
- **Error Handling**: Secure exception management without exposing sensitive data
- **Data Validation**: Input validation on all user interactions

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

- **[Clario Web](https://github.com/SERENGOKYILDIZ/Clario_Web)**: The main web application for task and project management
- **Clario Mobile Viewer**: This Flutter application for read-only data access

## 📞 Support & Contact

**Author:** Semi Eren Gökyıldız

- **Email:** [gokyildizsemieren@gmail.com](mailto:gokyildizsemieren@gmail.com)
- **GitHub:** [SERENGOKYILDIZ](https://github.com/SERENGOKYILDIZ)
- **LinkedIn:** [Semi Eren Gökyıldız](https://www.linkedin.com/in/semi-eren-gokyildiz/)
- **Web Application:** [Clario Web - Task Management](https://github.com/SERENGOKYILDIZ/Clario_Web)

For support, email the author or create an issue in the repository.

---

**Note**: This application is designed as a read-only data viewer for the existing [Clario Web application](https://github.com/SERENGOKYILDIZ/Clario_Web). For data modifications, task creation, project management, and full functionality, please use the web interface.

**Created with ❤️ by Semi Eren Gökyıldız**