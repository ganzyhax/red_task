import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:red_task/constants/app_constants.dart';
import 'package:red_task/local_storage.dart';

class ApiClient {
  // mogu napisat' tut crud functions with dio, dlya tz dumaiu tak poidet

  static const headers = {
    'Content-Type': 'application/json',
    // Add Authorization header after auth
  };

  static Future<void> createAppleAccount() async {
    final url = Uri.parse(
      '${AppConstant.baseUrl}/api/v1/auth/apple/generate-account',
    );
    log('🔄 Creating Apple account...');

    final res = await http.get(url, headers: {'accept': 'application/json'});

    log('Status: ${res.statusCode}');
    log('Body: ${res.body}');

    if (res.statusCode == 200 || res.statusCode == 201) {
      log("✅ Account created");
      final body = jsonDecode(res.body);

      await LocalUtils.setAccessToken(body['accessJwt']);
    } else {
      throw Exception("❌ Failed: ${res.statusCode}");
    }
  }

  static Future<String> generateBraintreeToken() async {
    log('🔄 generateBraintreeToken...');

    final url = Uri.parse(
      '${AppConstant.baseUrl}/api/v1/payments/generate-and-save-braintree-client-token',
    );
    String token = await LocalUtils.getAccessToken() ?? '';
    log('here is getted token kwt ' + token);
    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      log(res.body.toString());
      return res.body;
    }
    throw Exception('Failed to get token: ${res.statusCode}');
  }

  static Future<bool> rentPowerBank(
    String stationId, {
    required String paymentToken,
  }) async {
    final url = Uri.parse(
      '${AppConstant.baseUrl}/api/v1/payments/rent-power-bank',
    );
    final body = jsonEncode({
      'cabinetId': stationId,
      'connectionKey': paymentToken,
    });
    String token = await LocalUtils.getAccessToken() ?? '';

    final res = await http.post(
      url,
      body: body,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ' + token,
      },
    );
    log(res.body.toString());
    return res.statusCode == 200 || res.statusCode == 201;
  }
}
