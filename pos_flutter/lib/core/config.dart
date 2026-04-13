import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class AppConfig {
  static const String apiPort = '8080';

  // Default host for local development
  static String get apiHost {
    if (!kIsWeb && Platform.isAndroid) {
      return '10.0.2.2';
    }
    return 'localhost';
  }

  static String get baseUrl => 'http://$apiHost:$apiPort';
}
