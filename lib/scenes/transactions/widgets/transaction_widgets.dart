import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../app/app_surface.dart';
import '../transactions_view_model.dart';

class TransactionSummaryCard extends StatelessWidget {
  const TransactionSummaryCard({super.key, required this.viewModel});
  final TransactionsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final count = viewModel.resultCount;
    return AppSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIconTile(icon: Icons.receipt_long_rounded),
              const SizedBox(width: YellowSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Resumo do período',
                        style: YellowTypography.bodyBold),
                    const SizedBox(height: 1),
                    Text(
                      '$count movimenta${count == 1 ? 'ção' : 'ções'} no filtro',
                      style: YellowTypography.caption,
                    ),
                  ],
                ),
              ),
              CategoryBadge(
                label: '$count',
                tone: BadgeTone.info,
              ),
            ],
          ),
          const SizedBox(height: YellowSpacing.md),
          Row(
            children: [
              Expanded(
                child: TransactionSummaryValue(
                  label: 'Entradas',
                  value: viewModel.totalInText,
                  color: YellowColors.success,
                  icon: Icons.south_west_rounded,
                  tint: YellowColors.success,
                ),
              ),
              const SizedBox(width: YellowSpacing.sm),
              Expanded(
                child: TransactionSummaryValue(
                  label: 'Saídas',
                  value: viewModel.totalOutText,
                  color: YellowColors.error,
                  icon: Icons.north_east_rounded,
                  tint: YellowColors.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TransactionSummaryValue extends StatelessWidget {
  const TransactionSummaryValue({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.tint,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(YellowSpacing.sm + YellowSpacing.xs),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(YellowSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: YellowSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: YellowTypography.caption),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: YellowTypography.bodyBold.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TransactionListTile extends StatelessWidget {
  const TransactionListTile({
    super.key,
    required this.transaction,
    required this.amountText,
    required this.dateText,
    this.onTap,
  });

  final Transaction transaction;
  final String amountText;
  final String dateText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isRecharge = transaction.isRecharge;
    final color = isRecharge ? YellowColors.success : YellowColors.error;
    return AppSurface(
      margin: const EdgeInsets.only(bottom: YellowSpacing.sm),
      onTap: onTap,
      shadow: false,
      padding: const EdgeInsets.all(YellowSpacing.sm + YellowSpacing.xs),
      child: Row(
        children: [
          AppIconTile(
            icon: isRecharge
                ? Icons.arrow_downward_rounded
                : Icons.directions_bus_rounded,
            size: 42,
            radius: YellowSpacing.radiusMd,
            background: color.withValues(alpha: 0.12),
            foreground: color,
          ),
          const SizedBox(width: YellowSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(transaction.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: YellowTypography.bodyBold),
                const SizedBox(height: 1),
                Text(dateText, style: YellowTypography.caption),
              ],
            ),
          ),
          const SizedBox(width: YellowSpacing.sm),
          Text(amountText,
              style: YellowTypography.bodyBold.copyWith(color: color)),
          if (onTap != null) ...[
            const SizedBox(width: YellowSpacing.xs),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.35),
            ),
          ],
        ],
      ),
    );
  }
}

class TransactionsEmptyState extends StatelessWidget {
  const TransactionsEmptyState(
      {super.key, required this.hasFilters, required this.onClear});

  final bool hasFilters;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: YellowSpacing.xl),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 48),
          const SizedBox(height: YellowSpacing.sm),
          const Text(
            'Nenhuma movimentação com esses filtros.',
            style: YellowTypography.body,
          ),
          if (hasFilters) ...[
            const SizedBox(height: YellowSpacing.md),
            TextButton(
              onPressed: onClear,
              child: const Text('Limpar filtros'),
            ),
          ],
        ],
      ),
    );
  }
}

class TransactionsErrorState extends StatelessWidget {
  const TransactionsErrorState(
      {super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(YellowSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 56),
            const SizedBox(height: YellowSpacing.md),
            Text(message,
                textAlign: TextAlign.center, style: YellowTypography.bodyLarge),
            const SizedBox(height: YellowSpacing.lg),
            YellowButton(
              label: 'Tentar novamente',
              expanded: false,
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class TransactionDetailRow extends StatelessWidget {
  const TransactionDetailRow({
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

class TransactionAmountHero extends StatelessWidget {
  const TransactionAmountHero({super.key, required this.amount});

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
              const TransactionStatusPill(),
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

class TransactionStatusPill extends StatelessWidget {
  const TransactionStatusPill({super.key});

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

class TransactionSheetHandle extends StatelessWidget {
  const TransactionSheetHandle({super.key});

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
