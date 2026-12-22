import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../app/app_surface.dart';

class ProfileHero extends StatelessWidget {
  const ProfileHero({
    super.key,
    required this.name,
    required this.initials,
    required this.cpf,
    required this.cardType,
  });

  final String name;
  final String initials;
  final String cpf;
  final String cardType;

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
              right: -36,
              top: -46,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: YellowColors.yellow500.withValues(alpha: 0.16),
                ),
              ),
            ),
            Positioned(
              right: 28,
              bottom: -30,
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: YellowColors.orange500.withValues(alpha: 0.12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(YellowSpacing.lg),
              child: Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: YellowColors.yellow500,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: YellowColors.neutral0.withValues(alpha: 0.18),
                        width: 3,
                      ),
                    ),
                    child: Text(
                      initials,
                      style: YellowTypography.title2.copyWith(
                        color: YellowColors.blue900,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: YellowSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: YellowTypography.title2.copyWith(
                            color: YellowColors.neutral0,
                          ),
                        ),
                        const SizedBox(height: YellowSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: YellowSpacing.sm,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color:
                                YellowColors.yellow500.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(
                              YellowSpacing.radiusPill,
                            ),
                            border: Border.all(
                              color: YellowColors.yellow500
                                  .withValues(alpha: 0.36),
                            ),
                          ),
                          child: Text(
                            'Cartão $cardType',
                            style: YellowTypography.caption.copyWith(
                              color: YellowColors.yellow500,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: YellowSpacing.sm),
                        Text(
                          cpf,
                          style: YellowTypography.caption.copyWith(
                            color:
                                YellowColors.neutral0.withValues(alpha: 0.62),
                          ),
                        ),
                      ],
                    ),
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

class ProfileInfoTile extends StatelessWidget {
  const ProfileInfoTile({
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
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: YellowSpacing.md,
        vertical: YellowSpacing.sm + YellowSpacing.xs,
      ),
      child: Row(
        children: [
          AppIconTile(icon: icon, size: 38),
          const SizedBox(width: YellowSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: YellowTypography.caption),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: YellowTypography.bodyBold,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileActionTile extends StatelessWidget {
  const ProfileActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: AppIconTile(icon: icon, size: 38),
      title: Text(title, style: YellowTypography.bodyBold),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(YellowSpacing.radiusXl),
        ),
      ),
    );
  }
}
