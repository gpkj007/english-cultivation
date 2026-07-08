import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/ancient_theme.dart';

/// 精力条（修仙风）
/// 与表模型 §2.3 精力→倍率映射对齐：充盈/轻度/中度/重度/力竭
class EnergyBar extends StatelessWidget {
  final int currentEnergy;
  final int maxEnergy;
  final double height;
  final bool showLabel;

  const EnergyBar({
    super.key,
    required this.currentEnergy,
    required this.maxEnergy,
    this.height = 10,
    this.showLabel = true,
  });

  double get _ratio => maxEnergy > 0 ? (currentEnergy / maxEnergy).clamp(0.0, 1.0) : 0.0;

  /// 疲劳等级文案（与表模型对齐）
  String get _fatigueLabel {
    if (_ratio > 0.8) return '精力充沛';
    if (_ratio > 0.6) return '略有疲意';
    if (_ratio > 0.3) return '灵气过半';
    if (_ratio > 0.05) return '身心俱疲';
    return '灵力枯竭';
  }

  /// 渐变色按精力区间
  LinearGradient get _gradient {
    if (_ratio > 0.6) {
      return const LinearGradient(colors: [Color(0xFF66BB6A), Color(0xFF43A047)]);
    }
    if (_ratio > 0.3) {
      return const LinearGradient(colors: [Color(0xFFFFB74D), Color(0xFFFB8C00)]);
    }
    return const LinearGradient(colors: [Color(0xFFE57373), Color(0xFFC62828)]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: Stack(
            children: [
              Container(
                height: height,
                decoration: BoxDecoration(
                  color: AncientColors.subBorder,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
              // 进度
              FractionallySizedBox(
                widthFactor: _ratio,
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    gradient: _gradient,
                    boxShadow: [
                      BoxShadow(
                        color: _gradient.colors.first.withValues(alpha: 0.5),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showLabel) ...[
          SizedBox(height: 6.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _fatigueLabel,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AncientColors.textMuted,
                  fontFamily: 'PingFang SC',
                ),
              ),
              Text(
                '$currentEnergy / $maxEnergy',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AncientColors.textMuted,
                  fontFamily: 'PingFang SC',
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
