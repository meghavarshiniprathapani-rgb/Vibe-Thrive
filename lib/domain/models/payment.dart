enum PaymentOutcome { success, failed, cancelled }

class PaymentIntent {
  const PaymentIntent({
    required this.orderReference,
    required this.amount,
    required this.currencySymbol,
    required this.methodId,
    required this.methodTitle,
    required this.methodType,
    this.simulateFailure = false,
  });

  final String orderReference;
  final double amount;
  final String currencySymbol;
  final String methodId;
  final String methodTitle;
  final String methodType; // upi, card, wallet, netbanking, cod
  final bool simulateFailure;
}

class PaymentResult {
  const PaymentResult({
    required this.outcome,
    this.transactionId,
    this.message,
  });

  final PaymentOutcome outcome;
  final String? transactionId;
  final String? message;

  bool get isSuccess => outcome == PaymentOutcome.success;
}
