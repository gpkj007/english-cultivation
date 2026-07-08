import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/character_provider.dart';
import '../../../core/theme/ancient_theme.dart';
import '../../../shared/widgets/ancient_panel.dart';

class CharacterInfoPage extends ConsumerWidget {
  const CharacterInfoPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final charState = ref.watch(characterProvider);
    final c = charState.activeCharacter;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [AncientColors.bgRadial1, AncientColors.bgRadial2],
          ),
        ),
        child: AncientPanel(
          title: '玩 家 个 人 中 心',
          actions: [
            GestureDetector(
              onTap: () => context.go('/practice'),
              child: const Text('◀ 返回', style: TextStyle(color: AncientColors.gold, fontSize: 14)),
            ),
          ],
          child: c == null
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.all(25),
                  child: Row(
                    children: [
                      _leftColumn(context, c.realmName, c.subStage, c.name, c.grade),
                      const SizedBox(width: 25),
                      _middleColumn(c.name, c.realmName, c.subStage, c.exp, c.maxExp, c.currentEnergy, c.maxEnergy, c.spiritRoot, c.grade),
                      const SizedBox(width: 25),
                      _rightColumn(context, c.consecutiveDays, c.totalPracticeDays, c.breakthroughCount),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _leftColumn(BuildContext context, String realmName, int subStage, String name, int grade) {
    return Expanded(
      flex: 11,
      child: Container(
        decoration: BoxDecoration(
          color: AncientColors.leftColumnBg,
          border: Border.all(color: AncientColors.imgBorder),
          borderRadius: BorderRadius.circular(6),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 20, offset: Offset.zero)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            const Text('🧘', style: TextStyle(fontSize: 120)),
            const SizedBox(height: 16),
            Text(realmName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AncientColors.textDark, letterSpacing: 4)),
            Text('第 $subStage 层', style: const TextStyle(fontSize: 14, color: AncientColors.textMuted)),
            const Spacer(),
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              child: AncientBtn(
                label: '开 始 修 炼',
                onPressed: () => context.go('/practice'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _middleColumn(String name, String realmName, int subStage, int exp, int maxExp, int currentEnergy, int maxEnergy, String spiritRoot, int grade) {
    return Expanded(
      flex: 10,
      child: AncientSubPanel(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 55, height: 55,
                  decoration: BoxDecoration(
                    color: AncientColors.imgBorder,
                    shape: BoxShape.circle,
                    border: Border.all(color: AncientColors.woodBorder, width: 2),
                  ),
                  child: const Center(child: Text('👤', style: TextStyle(fontSize: 28))),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AncientColors.textDark)),
                    Text('境界: $realmName · 第 $subStage 层', style: const TextStyle(fontSize: 12, color: AncientColors.textMuted)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 15),
            const Divider(height: 1, color: AncientColors.subBorder),
            const SizedBox(height: 15),
            _buildAttrItem('⚔️ 核心战力', _formatPower(exp)),
            _buildAttrItem('❤️ 修为值', '$exp / $maxExp'),
            _buildAttrItem('💧 灵力', '$currentEnergy / $maxEnergy'),
            _buildAttrItem('🌿 灵根', spiritRoot.isEmpty ? '无' : spiritRoot),
            _buildAttrItem('🏫 年级', 'Grade $grade'),
          ],
        ),
      ),
    );
  }

  Widget _rightColumn(BuildContext context, int consecutiveDays, int totalDays, int breakthroughs) {
    return Expanded(
      flex: 10,
      child: AncientSubPanel(
        title: '修 炼 纪 录',
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _taskItem('☀️ 连续修炼', '$consecutiveDays 天', 'ongoing'),
            const SizedBox(height: 10),
            _taskItem('📅 累计修炼', '$totalDays 天', 'done'),
            const SizedBox(height: 10),
            _taskItem('💥 突破次数', '$breakthroughs 次', breakthroughs > 0 ? 'done' : 'ongoing'),
            const SizedBox(height: 10),
            _taskItem('🎯 每日目标', '完成 5 项修炼', 'ongoing'),
            const SizedBox(height: 20),
            const Spacer(),
            AncientBtn(
              label: '开 始 修 炼',
              onPressed: () => context.go('/practice'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttrItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: AncientColors.subTitleBg.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(4),
          border: const Border(left: BorderSide(color: AncientColors.leftBorder, width: 4)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AncientStyles.attrLabel),
            Text(value, style: label.contains('战力') ? AncientStyles.attrValuePower : AncientStyles.attrValue),
          ],
        ),
      ),
    );
  }

  Widget _taskItem(String title, String desc, String status) {
    final isDone = status == 'done';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AncientColors.panelBg,
        border: Border.all(color: AncientColors.subBorder),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AncientColors.textDark)),
              const SizedBox(height: 2),
              Text(desc, style: const TextStyle(fontSize: 11, color: AncientColors.textMuted)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isDone ? const Color(0xFFD4EDDA) : const Color(0xFFFFF3CD),
              border: Border.all(color: isDone ? const Color(0xFFC3E6CB) : const Color(0xFFFFEEBA)),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Text(
              isDone ? '已达成' : '进行中',
              style: TextStyle(fontSize: 11, color: isDone ? const Color(0xFF155724) : const Color(0xFF856404)),
            ),
          ),
        ],
      ),
    );
  }

  String _formatPower(int exp) {
    if (exp >= 10000) return '${(exp / 10000).toStringAsFixed(1)}万';
    return exp.toString();
  }
}
