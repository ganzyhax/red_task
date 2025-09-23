import 'package:flutter/material.dart';
import 'dart:js' as js;
import 'package:red_task/api/api.dart';
import 'dart:html' as html;
import 'dart:async';

import 'package:red_task/app/screens/success_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _loading = false;
  bool _cardLoading = false;
  String? stationId;
  bool _isIphone = false;

  @override
  void initState() {
    super.initState();
    final url = Uri.parse(html.window.location.href);
    stationId = url.queryParameters['stationId'];

    if (stationId == null) {
      html.window.alert('Ошибка: stationId не должен быть null');
    }

    _checkDeviceType();
  }

  void _checkDeviceType() {
    final userAgent = html.window.navigator.userAgent.toLowerCase();
    _isIphone = userAgent.contains('iphone') || userAgent.contains('safari');
  }

  Future<void> _processPayment(
    String nonce, {
    String paymentType = 'card',
  }) async {
    try {
      print('Dobavlenie payment medoth');
      final paymentMethodOk = await ApiClient.addPaymentMethod(
        nonce,
        paymentType: paymentType,
      );

      if (!paymentMethodOk) {
        throw Exception('Failed to add payment method');
      }

      final subscriptionOk = await ApiClient.createSubscription(nonce);

      if (!subscriptionOk) {
        throw Exception('Failed to create subscription');
      }

      print('Podpiska created ');

      print('arenda powerbanka..');
      final rentOk = await ApiClient.rentPowerBank(
        stationId!,
        paymentToken: nonce,
      );

      if (rentOk && mounted) {
        print('Power arendovan!');
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => PaymentSuccessScreen()),
        );
      } else {
        throw Exception('Failed to rent power bank');
      }
    } catch (e) {
      print(' Payment process error: $e');
      rethrow;
    }
  }

  Future<void> _startApplePay() async {
    if (stationId == null) return;

    if (!_isIphone) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Apple Pay is only available on iPhone devices"),
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      await ApiClient.createAppleAccount();
      final clientToken = await ApiClient.generateBraintreeToken();

      if (js.context['startApplePay'] == null) {
        throw Exception('Apple Pay not available');
      }

      final applePayFunction = js.context['startApplePay'];
      final jsPromise = applePayFunction.apply([clientToken]);

      final completer = Completer<String>();

      jsPromise.callMethod('then', [
        js.allowInterop((nonce) => completer.complete(nonce.toString())),
      ]);

      jsPromise.callMethod('catch', [
        js.allowInterop((error) => completer.completeError(error.toString())),
      ]);

      final nonce = await completer.future;
      await _processPayment(nonce, paymentType: 'apple_pay');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Apple Pay error: $e")));
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _startCardPayment() async {
    if (stationId == null) return;

    setState(() => _cardLoading = true);

    try {
      await ApiClient.createAppleAccount();
      final clientToken = await ApiClient.generateBraintreeToken();

      if (js.context['startCardPayment'] == null) {
        throw Exception('Card payment not available');
      }

      final cardPaymentFunction = js.context['startCardPayment'];
      final jsPromise = cardPaymentFunction.apply([clientToken]);

      final completer = Completer<String>();

      jsPromise.callMethod('then', [
        js.allowInterop((nonce) => completer.complete(nonce.toString())),
      ]);

      jsPromise.callMethod('catch', [
        js.allowInterop((error) => completer.completeError(error.toString())),
      ]);

      final nonce = await completer.future;
      await _processPayment(nonce, paymentType: 'card');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Card payment error: $e")));
        setState(() => _cardLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 64),
              Text(
                'Monthly Subscription',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w400,
                  color: Colors.black87,
                ),
              ),

              SizedBox(height: 16),
              Text(
                '\$4.99',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),

              SizedBox(height: 8),
              Text(
                'First month only',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[400],
                ),
              ),

              SizedBox(height: 6),
              Divider(color: Colors.black87),

              SizedBox(height: 32),

              // Apple Pay кнопка
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _loading ? null : _startApplePay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: _loading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Text(
                          'Apple Pay',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              SizedBox(height: 16),
              Divider(color: Colors.black87),

              // Карта кнопка
              GestureDetector(
                onTap: _cardLoading ? null : _startCardPayment,
                child: Container(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.credit_card, size: 24, color: Colors.black),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Debit or credit card',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Pay with any card',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      _cardLoading
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(Icons.chevron_right, color: Colors.grey[400]),
                    ],
                  ),
                ),
              ),
              Divider(color: Colors.black87),
            ],
          ),
        ),
      ),
    );
  }
}
