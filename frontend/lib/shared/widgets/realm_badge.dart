import 'package:flutter/material.dart';
import '../../core/theme/ancient_theme.dart';

/// 境界徽章
/// 按境界名首字自动配色（练气/筑基/结丹/元婴/化神/炼虚/合体）
class RealmBadge extends StatelessWidget {
  final String realmName;
  final int subStage;
  final double size;
  final bool showGlow;

  const RealmBadge({
    super.key,
    required this.realmName,
    this.subStage = 1,
    this.size = 48,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette = RealmPalette.fromName(realmName);
    final initial = realmName.isNotEmpty ? realmName[0] : '?';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: palette.gradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: AncientColors.gold.withValues(alpha: 0.6), width: 1.2),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: palette.primary.withValues(alpha: 0.45),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          // 子阶段点（右上角小圆点表示初/中/后）
          if (subStage > 0 && realmName.isNotEmpty && realmName[0] != '练')
            Positioned(
              right: 4,
              top: 4,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  3,
                  (i) => Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.only(left: 2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < subStage ? const Color(0xFFF4D77A) : Colors.white24,
                    ),
                  ),
                ),
              ),
            ),
          Center(
            child: Text(
              initial,
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.42,
                fontWeight: FontWeight.bold,
                fontFamily: 'SimSun',
                shadows: const [
                  Shadow(color: Colors.black45, blurRadius: 2, offset: Offset(0, 1)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
