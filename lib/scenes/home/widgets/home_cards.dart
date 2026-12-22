import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../app/app_surface.dart';
import '../home_view_model.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.greetingName,
    required this.updatedLabel,
    required this.onProfile,
  });

  final String greetingName;
  final String? updatedLabel;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = greetingName.trim().isEmpty
        ? 'E'
        : greetingName.trim()[0].toUpperCase();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CARTÃO ESTUDANTIL',
                style: YellowTypography.caption.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? YellowColors.yellow500
                      : YellowColors.orange600,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: YellowSpacing.xs),
              Text(
                'Olá, $greetingName',
                style: YellowTypography.title1,
              ),
              const SizedBox(height: YellowSpacing.xxs),
              Text(
                'Confira o saldo e o histórico do seu cartão.',
                style: YellowTypography.body.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.68),
                ),
              ),
              if (updatedLabel != null) ...[
                const SizedBox(height: YellowSpacing.xs),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: scheme.onSurface.withValues(alpha: 0.48),
                    ),
                    const SizedBox(width: YellowSpacing.xs),
                    Text(
                      updatedLabel!,
                      style: YellowTypography.caption.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: YellowSpacing.md),
        Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onProfile,
            child: Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: YellowColors.yellow500,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? YellowColors.darkOutline
                      : YellowColors.neutral0,
                  width: 2,
                ),
                boxShadow: YellowShadows.sm,
              ),
              child: Text(
                initial,
                style: YellowTypography.title3.copyWith(
                  color: YellowColors.blue900,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class HomeBalanceCard extends StatelessWidget {
  const HomeBalanceCard({
    super.key,
    required this.balanceText,
    required this.holderName,
    required this.cardNumber,
    required this.statusLabel,
    required this.cardTypeLabel,
    required this.isActive,
  });

  final String balanceText;
  final String holderName;
  final String cardNumber;
  final String statusLabel;
  final String cardTypeLabel;
  final bool isActive;

  String get _maskedCardNumber {
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '••••';
    final last4 =
        digits.length >= 4 ? digits.substring(digits.length - 4) : digits;
    return '•••• $last4';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [YellowColors.blue900, YellowColors.blue700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(YellowSpacing.radiusXl),
        boxShadow: YellowShadows.lg,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(YellowSpacing.radiusXl),
        child: Stack(
          children: [
            Positioned(
              right: -46,
              top: -58,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: YellowColors.yellow500.withValues(alpha: 0.16),
                ),
              ),
            ),
            Positioned(
              right: 34,
              top: 24,
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: YellowColors.orange500.withValues(alpha: 0.14),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(YellowSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: YellowColors.yellow500,
                          borderRadius:
                              BorderRadius.circular(YellowSpacing.radiusMd),
                        ),
                        child: const Icon(
                          Icons.directions_bus_rounded,
                          color: YellowColors.blue900,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: YellowSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cartão $cardTypeLabel',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: YellowTypography.bodyBold.copyWith(
                                color: YellowColors.neutral0,
                              ),
                            ),
                            Text(
                              'Cartão de transporte',
                              style: YellowTypography.caption.copyWith(
                                color: YellowColors.neutral0
                                    .withValues(alpha: 0.58),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: YellowSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: YellowSpacing.sm + 2,
                          vertical: YellowSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: YellowColors.neutral0.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(
                            YellowSpacing.radiusPill,
                          ),
                          border: Border.all(
                            color:
                                YellowColors.neutral0.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? YellowColors.yellow500
                                    : YellowColors.orange500,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: YellowSpacing.xs + 1),
                            Text(
                              statusLabel,
                              style: YellowTypography.caption.copyWith(
                                color: YellowColors.neutral0,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: YellowSpacing.xl),
                  Text(
                    'Saldo disponível',
                    style: YellowTypography.caption.copyWith(
                      color: YellowColors.neutral0.withValues(alpha: 0.68),
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: YellowSpacing.xs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      balanceText,
                      style: YellowTypography.display.copyWith(
                        color: YellowColors.neutral0,
                        letterSpacing: -0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: YellowSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TITULAR',
                              style: YellowTypography.caption.copyWith(
                                color: YellowColors.neutral0
                                    .withValues(alpha: 0.45),
                                fontSize: 10,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: YellowSpacing.xxs),
                            Text(
                              holderName.isEmpty ? 'Titular' : holderName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: YellowTypography.bodyBold.copyWith(
                                color: YellowColors.neutral0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: YellowSpacing.md),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'CARTÃO',
                            style: YellowTypography.caption.copyWith(
                              color:
                                  YellowColors.neutral0.withValues(alpha: 0.45),
                              fontSize: 10,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: YellowSpacing.xxs),
                          Text(
                            _maskedCardNumber,
                            style: YellowTypography.bodyBold.copyWith(
                              color: YellowColors.neutral0,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeShortcut extends StatelessWidget {
  const HomeShortcut({
    super.key,
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppSurface(
      onTap: onTap,
      shadow: false,
      padding: const EdgeInsets.symmetric(
        horizontal: YellowSpacing.sm + 2,
        vertical: YellowSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconTile(icon: icon, size: 38, radius: YellowSpacing.radiusSm),
              const Spacer(),
              Icon(
                Icons.arrow_outward_rounded,
                size: 14,
                color: scheme.onSurface.withValues(alpha: 0.32),
              ),
            ],
          ),
          const SizedBox(height: YellowSpacing.sm + 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: YellowTypography.bodyBold,
          ),
          const SizedBox(height: 1),
          Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: YellowTypography.caption.copyWith(
              color: scheme.onSurface.withValues(alpha: 0.52),
            ),
          ),
        ],
      ),
    );
  }
}

class LowBalanceBanner extends StatelessWidget {
  const LowBalanceBanner(
      {super.key, required this.message, required this.onRecharge});

  final String message;
  final VoidCallback onRecharge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(YellowSpacing.md),
      decoration: BoxDecoration(
        color: YellowColors.error.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        border: Border.all(color: YellowColors.error.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  color: YellowColors.error),
              const SizedBox(width: YellowSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saldo baixo',
                      style: YellowTypography.bodyBold
                          .copyWith(color: YellowColors.error),
                    ),
                    const SizedBox(height: YellowSpacing.xxs),
                    Text(
                      message,
                      style: YellowTypography.caption.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: YellowSpacing.sm),
          YellowButton(
            label: 'Recarregar agora',
            icon: Icons.add_card_rounded,
            onPressed: onRecharge,
          ),
        ],
      ),
    );
  }
}

class BalancePlannerCard extends StatelessWidget {
  const BalancePlannerCard(
      {super.key, required this.viewModel, this.onRecharge});

  final HomeViewModel viewModel;
  final VoidCallback? onRecharge;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final highlight = isDark ? YellowColors.blue900 : YellowColors.blue100;
    final headlineColor = isDark ? YellowColors.neutral0 : YellowColors.blue900;
    final subtitleColor =
        isDark ? YellowColors.neutral300 : YellowColors.blue700;

    return AppSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIconTile(icon: Icons.insights_rounded),
              const SizedBox(width: YellowSpacing.md),
              const Expanded(
                child: Text('Planejador de saldo',
                    style: YellowTypography.bodyBold),
              ),
              if (viewModel.isLowBalance)
                const CategoryBadge(
                  label: 'Saldo baixo',
                  tone: BadgeTone.danger,
                )
              else
                const CategoryBadge(
                  label: 'Estimativa',
                  tone: BadgeTone.info,
                ),
            ],
          ),
          const SizedBox(height: YellowSpacing.md),
          Container(
            padding: const EdgeInsets.all(YellowSpacing.md),
            decoration: BoxDecoration(
              color: highlight,
              borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: YellowColors.yellow500,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.route_rounded,
                    color: YellowColors.blue900,
                    size: 21,
                  ),
                ),
                const SizedBox(width: YellowSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        viewModel.plannerHeadline,
                        style: YellowTypography.title2.copyWith(
                          color: headlineColor,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: YellowSpacing.xxs),
                      Text(
                        viewModel.plannerSubtitle,
                        style: YellowTypography.body.copyWith(
                          color: subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: YellowSpacing.sm),
          Text(
            'Baseado nas passagens dos últimos 30 dias.',
            style: YellowTypography.caption.copyWith(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.55),
            ),
          ),
          if (onRecharge != null) ...[
            const SizedBox(height: YellowSpacing.md),
            YellowButton(
              label:
                  'Recarregar ${BrFormat.currency(viewModel.suggestedRecharge)}',
              icon: Icons.add_card_rounded,
              onPressed: onRecharge,
            ),
          ],
        ],
      ),
    );
  }
}
