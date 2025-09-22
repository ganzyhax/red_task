import 'dart:developer';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class LocalUtils {
  static const FlutterSecureStorage storage = FlutterSecureStorage();

  static Future<bool> isLogged() async {
    String? res = await storage.read(key: 'accessToken');
    if (res == null) {
      return false;
    } else {
      return true;
    }
  }

  static Future<void> clearStorage() async {
    await storage.deleteAll();
  }

  static Future<void> setAccessToken(String token) async {
    Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
    log(decodedToken.toString());
    await storage.write(key: 'accessToken', value: token);
  }

  static Future<void> setRefreshToken(String token) async {
    await storage.write(key: 'refreshToken', value: token);
  }

  static Future<String?> getAccessToken() async {
    return await storage.read(key: 'accessToken');
  }

  static Future<String?> getRefreshToken() async {
    return await storage.read(key: 'refreshToken');
  }
}
