import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

class ReceiptContent extends StatelessWidget {
  const ReceiptContent({
    super.key,
    required this.transaction,
    this.balanceAfter,
  });

  final Transaction transaction;
  final double? balanceAfter;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor =
        isDark ? YellowColors.darkOutline : YellowColors.neutral200;
    final noteColor =
        isDark ? YellowColors.neutral300 : YellowColors.neutral500;
    final method = transaction.description.replaceFirst('Recarga ', '');

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AmountHero(amount: transaction.amount),
        const SizedBox(height: YellowSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
            border: Border.all(color: dividerColor),
          ),
          child: Column(
            children: [
              ReceiptRow(
                icon: Icons.payments_outlined,
                label: 'Método',
                value: method,
              ),
              Divider(height: 1, thickness: 1, color: dividerColor),
              ReceiptRow(
                icon: Icons.calendar_today_outlined,
                label: 'Data',
                value: BrFormat.dateTime(transaction.date),
              ),
              Divider(height: 1, thickness: 1, color: dividerColor),
              ReceiptRow(
                icon: Icons.confirmation_number_outlined,
                label: 'ID da transação',
                value: '#${transaction.id}',
              ),
              if (balanceAfter != null) ...[
                Divider(height: 1, thickness: 1, color: dividerColor),
                ReceiptRow(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Saldo após',
                  value: BrFormat.currency(balanceAfter!),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: YellowSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, size: 15, color: noteColor),
            const SizedBox(width: YellowSpacing.sm),
            Expanded(
              child: Text(
                'Comprovante simulado para demonstração.',
                style: YellowTypography.caption.copyWith(color: noteColor),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class AmountHero extends StatelessWidget {
  const AmountHero({super.key, required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(YellowSpacing.md),
      decoration: BoxDecoration(
        color: YellowColors.blue900,
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        boxShadow: YellowShadows.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const StatusPill(),
              const Spacer(),
              Icon(
                Icons.receipt_long_rounded,
                size: 28,
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ],
          ),
          const SizedBox(height: YellowSpacing.md),
          Text(
            'Valor da recarga',
            style: YellowTypography.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.72),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: YellowSpacing.xs),
          Text(
            BrFormat.currency(amount),
            style: YellowTypography.title1.copyWith(
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: YellowSpacing.sm,
        vertical: YellowSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: YellowColors.yellow500.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(YellowSpacing.radiusPill),
        border: Border.all(
          color: YellowColors.yellow500.withValues(alpha: 0.38),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 13,
            color: YellowColors.yellow500,
          ),
          const SizedBox(width: YellowSpacing.xs),
          Text(
            'Concluída',
            style: YellowTypography.caption.copyWith(
              color: YellowColors.yellow500,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: isDark ? YellowColors.darkOutline : YellowColors.neutral300,
          borderRadius: BorderRadius.circular(YellowSpacing.radiusPill),
        ),
      ),
    );
  }
}

class ReceiptRow extends StatelessWidget {
  const ReceiptRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor =
        isDark ? YellowColors.neutral300 : YellowColors.neutral500;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: YellowSpacing.md,
        vertical: YellowSpacing.sm + YellowSpacing.xs,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: labelColor),
          const SizedBox(width: YellowSpacing.md),
          Expanded(
            child: Text(
              label,
              style: YellowTypography.caption.copyWith(color: labelColor),
            ),
          ),
          const SizedBox(width: YellowSpacing.sm),
          Flexible(
            child: Text(
              value,
              style: YellowTypography.bodyBold,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
