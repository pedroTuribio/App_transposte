import 'balance.dart';
import 'transaction.dart';

class RechargeResult {
  const RechargeResult({
    required this.balance,
    required this.transaction,
  });

  final Balance balance;
  final Transaction transaction;

  factory RechargeResult.fromJson(Map<String, dynamic> json) {
    return RechargeResult(
      balance: Balance.fromJson(json['balance']),
      transaction: Transaction.fromJson(
        (json['transaction'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}
