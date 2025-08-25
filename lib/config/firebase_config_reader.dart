import 'dart:io';

/// Firebase Configuration Reader
/// Reads Firebase configuration from firebase_config.env file
/// Author: Semi Eren Gökyıldız
class FirebaseConfigReader {
  static Map<String, String>? _config;

  /// Load Firebase configuration from firebase_config.env file
  static Future<Map<String, String>> loadConfig() async {
    if (_config != null) return _config!;

    try {
      final file = File('firebase_config.env');
      if (!await file.exists()) {
        throw Exception('firebase_config.env file not found. Please create this file with your Firebase configuration.');
      }

      final lines = await file.readAsLines();
      _config = <String, String>{};

      for (final line in lines) {
        if (line.startsWith('#') || line.trim().isEmpty) continue;
        
        final parts = line.split('=');
        if (parts.length == 2) {
          _config![parts[0].trim()] = parts[1].trim();
        }
      }

      return _config!;
    } catch (e) {
      print('Error loading Firebase config: $e');
      print('Please ensure firebase_config.env file exists and contains proper configuration.');
      rethrow;
    }
  }

  /// Get a specific configuration value
  static String getConfig(String key, {String? defaultValue}) {
    if (_config == null) {
      throw Exception('Configuration not loaded. Call loadConfig() first.');
    }
    return _config![key] ?? defaultValue ?? '';
  }

  /// Check if configuration is loaded
  static bool get isLoaded => _config != null;

  /// Clear cached configuration (useful for testing)
  static void clearConfig() {
    _config = null;
  }
}