import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_braintree/flutter_braintree.dart';
import 'package:red_task/api/api.dart';
import 'dart:html' as html; // Для получения stationId из URL

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _loading = false;
  String? stationId;
  @override
  void initState() {
    super.initState();
    // достаём stationId из query параметра ?stationId=123
    final url = Uri.parse(html.window.location.href);
    stationId = url.queryParameters['stationId'];
  }
  Future<void> _pay() async {
    setState(() => _loading = true);

    try {
      await ApiClient.createAppleAccount();
      // 1. генерируем токен для Braintree
      final clientToken = await ApiClient.generateBraintreeToken();

      // 2. показываем Braintree Drop-In
      final request = BraintreeDropInRequest(
        tokenizationKey: clientToken,
        collectDeviceData: true,
        applePayRequest: BraintreeApplePayRequest(
          currencyCode: "USD",
          merchantIdentifier: "merchant.com.example",
          paymentSummaryItems: [
            ApplePaySummaryItem(
              label: 'Red Pay',
              amount: 10,
              type: ApplePaySummaryItemType.pending,
            ),
          ],
          displayName: '',
          countryCode: '',
          supportedNetworks: [], // твой id в ApplePay
        ),
        cardEnabled: true,
        googlePaymentRequest: BraintreeGooglePaymentRequest(
          totalPrice: "10.00",
          currencyCode: "USD",
          billingAddressRequired: false,
        ),
      );

      final result = await BraintreeDropIn.start(request);
      log(result.toString());
      if (result != null) {
        log("✅ Payment nonce: ${result.paymentMethodNonce.nonce}");

        // 3. Отправляем nonce на сервер
        final ok = await ApiClient.rentPowerBank(
          stationId!,
          paymentToken: result.paymentMethodNonce.nonce,
        );

        if (ok && mounted) {
          setState(() {
            _loading = false;
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Павербанк выдан ✅")));
        }
      }
    } catch (e, st) {
      log("❌ Payment error: $e\n$st");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Ошибка оплаты: $e")));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Оплата аренды")),
      body: Center(
        child: _loading
            ? const CircularProgressIndicator()
            : ElevatedButton(onPressed: _pay, child: const Text("Оплатить")),
      ),
    );
  }
}
