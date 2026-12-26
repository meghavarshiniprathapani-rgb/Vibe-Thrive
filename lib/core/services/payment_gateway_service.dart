import '../../domain/models/payment.dart';

/// Modular payment gateway interface ready for Razorpay, PhonePe, Stripe, etc.
abstract interface class PaymentGatewayService {
  Future<PaymentResult> processPayment(PaymentIntent intent);
}

class MockPaymentGatewayService implements PaymentGatewayService {
  const MockPaymentGatewayService();

  @override
  Future<PaymentResult> processPayment(PaymentIntent intent) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (intent.simulateFailure) {
      return const PaymentResult(
        outcome: PaymentOutcome.failed,
        message: 'Simulated payment decline. Please retry or switch mode.',
      );
    }
    return PaymentResult(
      outcome: PaymentOutcome.success,
      transactionId:
          intent.methodType == 'cod'
              ? 'COD-${DateTime.now().millisecondsSinceEpoch}'
              : 'TXN-${DateTime.now().millisecondsSinceEpoch}',
      message:
          intent.methodType == 'cod'
              ? 'Pay on delivery confirmed'
              : 'Payment authorized successfully (Demo)',
    );
  }
}
