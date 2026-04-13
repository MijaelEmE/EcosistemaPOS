import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class AppConfig {
  static const String apiPort = '8080';
  static const String _emulatorHost = '10.0.2.2';
  static const String _defaultHost = 'localhost';

  // Default host for local development
  static String get apiHost {
    if (!kIsWeb && Platform.isAndroid) {
      return _emulatorHost;
    }
    return _defaultHost;
  }

  static String get baseUrl => 'http://$apiHost:$apiPort';
}
