import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../app/app_surface.dart';

class StatementEntry extends StatelessWidget {
  const StatementEntry({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppSurface(
      onTap: onTap,
      padding: const EdgeInsets.all(YellowSpacing.md),
      shadow: false,
      child: Row(
        children: [
          const AppIconTile(icon: Icons.receipt_long_rounded),
          const SizedBox(width: YellowSpacing.md),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ver extrato completo', style: YellowTypography.bodyBold),
                SizedBox(height: 1),
                Text('Filtros por período e tipo',
                    style: YellowTypography.caption),
              ],
            ),
          ),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color:
                  isDark ? YellowColors.darkOutline : YellowColors.neutral100,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.chevron_right_rounded, size: 19),
          ),
        ],
      ),
    );
  }
}

class TransactionTile extends StatelessWidget {
  const TransactionTile({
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

class HomeErrorState extends StatelessWidget {
  const HomeErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.offline = false,
  });

  final String message;
  final VoidCallback onRetry;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final title =
        offline ? 'Você está sem conexão' : 'Não foi possível carregar';
    final description =
        offline ? 'Verifique sua internet e tente novamente.' : message;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(YellowSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: YellowColors.error.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                offline ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
                size: 34,
                color: YellowColors.error,
              ),
            ),
            const SizedBox(height: YellowSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: YellowTypography.title3,
            ),
            const SizedBox(height: YellowSpacing.xs),
            Text(
              description,
              textAlign: TextAlign.center,
              style: YellowTypography.body,
            ),
            if (offline) ...[
              const SizedBox(height: YellowSpacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: YellowTypography.caption,
              ),
            ],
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

class RefreshErrorBanner extends StatelessWidget {
  const RefreshErrorBanner({
    super.key,
    required this.message,
    required this.offline,
    required this.onRetry,
  });

  final String message;
  final bool offline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(YellowSpacing.md),
      decoration: BoxDecoration(
        color: YellowColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        border: Border.all(color: YellowColors.error.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            offline ? Icons.wifi_off_rounded : Icons.sync_problem_rounded,
            color: YellowColors.error,
          ),
          const SizedBox(width: YellowSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offline
                      ? 'Sem conexão. Exibindo dados anteriores.'
                      : 'Não foi possível atualizar.',
                  style: YellowTypography.bodyBold
                      .copyWith(color: YellowColors.error),
                ),
                const SizedBox(height: YellowSpacing.xxs),
                Text(message, style: YellowTypography.caption),
              ],
            ),
          ),
          const SizedBox(width: YellowSpacing.sm),
          TextButton(
            onPressed: onRetry,
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}
