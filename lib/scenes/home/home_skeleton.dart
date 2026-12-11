import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Placeholder animado exibido enquanto o resumo e o histórico carregam.
class HomeSkeleton extends StatefulWidget {
  const HomeSkeleton({super.key});

  @override
  State<HomeSkeleton> createState() => _HomeSkeletonState();
}

class _HomeSkeletonState extends State<HomeSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(
    begin: 0.35,
    end: 0.75,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Carregando seus dados',
      container: true,
      child: FadeTransition(
        opacity: _opacity,
        child: ListView(
          key: const Key('home-skeleton'),
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(YellowSpacing.lg),
          children: [
            const _SkeletonBox(width: 150, height: 30),
            const SizedBox(height: YellowSpacing.xs),
            const _SkeletonBox(width: 230, height: 16),
            const SizedBox(height: YellowSpacing.lg),
            const _SkeletonBox(
              height: 178,
              radius: YellowSpacing.radiusXl,
            ),
            const SizedBox(height: YellowSpacing.lg),
            const Row(
              children: [
                Expanded(child: _SkeletonBox(height: 96)),
                SizedBox(width: YellowSpacing.sm),
                Expanded(child: _SkeletonBox(height: 96)),
                SizedBox(width: YellowSpacing.sm),
                Expanded(child: _SkeletonBox(height: 96)),
              ],
            ),
            const SizedBox(height: YellowSpacing.lg),
            const _SkeletonBox(height: 150),
            const SizedBox(height: YellowSpacing.lg),
            const _SkeletonBox(width: 110, height: 22),
            const SizedBox(height: YellowSpacing.md),
            const _SkeletonBox(height: 68),
            const SizedBox(height: YellowSpacing.sm),
            const _SkeletonBox(height: 68),
            const SizedBox(height: YellowSpacing.sm),
            const _SkeletonBox(height: 68),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    this.width,
    required this.height,
    this.radius = YellowSpacing.radiusLg,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark ? YellowColors.darkOutline : YellowColors.neutral200,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
