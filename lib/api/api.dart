import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:red_task/constants/app_constants.dart';
import 'package:red_task/local_storage.dart';

class ApiClient {
  static const headers = {'Content-Type': 'application/json'};

  static Future<void> createAppleAccount() async {
    final url = Uri.parse(
      '${AppConstant.baseUrl}/api/v1/auth/apple/generate-account',
    );

    final res = await http.get(url, headers: {'accept': 'application/json'});

    if (res.statusCode == 200 || res.statusCode == 201) {
      final body = jsonDecode(res.body);

      await LocalUtils.setAccessToken(body['accessJwt']);
    } else {
      throw Exception("❌ Failed: ${res.statusCode}");
    }
  }

  static Future<bool> addPaymentMethod(
    String paymentToken, {
    String paymentType = 'card',
  }) async {
    String token = await LocalUtils.getAccessToken() ?? '';

    final response = await http.post(
      Uri.parse('${AppConstant.baseUrl}/api/v1/payments/add-payment-method'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'paymentNonceFromTheClient': paymentToken,
        'description': 'Payment test',
        'paymentType': paymentType,
      }),
    );

    print(response.body.toString());
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data.toString());
      return true;
    } else {
      throw Exception('Failed to add payment method: ${response.body}');
    }
  }

  static Future<bool> createSubscription(String paymentToken) async {
    String token = await LocalUtils.getAccessToken() ?? '';

    final response = await http.post(
      Uri.parse(
        '${AppConstant.baseUrl}/api/v1/payments/subscription/create-subscription-transaction-v2?disableWelcomeDiscount=false&welcomeDiscount=10',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({'paymentToken': paymentToken, 'thePlanId': 'tss2'}),
    );
    print('HERERE' + response.body.toString());
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data;
    } else {
      throw Exception('Failed to create subscription: ${response.body}');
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

      // 'connectionKey': paymentToken,
      'connectionKey':
          'fdbdd9f73579482e21c393797580de40f11c8385659de35ea0472ab0a68cc298',
    });
    String token = await LocalUtils.getAccessToken() ?? '';

    final res = await http.post(
      url,
      body: body,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    print(res.body.toString());
    return res.statusCode == 200 || res.statusCode == 201;
  }
}
