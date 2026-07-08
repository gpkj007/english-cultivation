import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/character_provider.dart';
import '../../../core/theme/ancient_theme.dart';
import '../../../shared/widgets/energy_bar.dart';
import '../../../shared/widgets/realm_badge.dart';
import '../../../shared/widgets/ancient_panel.dart';

class PracticeDashboardPage extends ConsumerWidget {
  const PracticeDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(characterProvider);
    final c = state.activeCharacter;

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
          title: '修 炼 洞 府',
          width: 800,
          height: 600,
          actions: [
            GestureDetector(
              onTap: () => context.go('/characters/info'),
              child: const Text('个人中心 ▶', style: TextStyle(color: AncientColors.gold, fontSize: 14)),
            ),
          ],
          child: c == null
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _realmCard(c.realmName, c.subStage, c.exp, c.maxExp),
                        const SizedBox(height: 12),
                        _energyCard(c.currentEnergy, c.maxEnergy, c.consecutiveDays, c.totalPracticeDays),
                        const SizedBox(height: 12),
                        const Text("今日修炼", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AncientColors.textDark, letterSpacing: 2)),
                        const SizedBox(height: 8),
                        if (c.currentEnergy <= 0)
                          _energyDepletedCard()
                        else ...[
                          _practiceTile(Icons.menu_book, '词汇', false, () => context.go('/practice/vocab')),
                          _practiceTile(Icons.hearing, '听力', false),
                          _practiceTile(Icons.auto_stories, '阅读', false),
                          _practiceTile(Icons.record_voice_over, '口语', false),
                          _practiceTile(Icons.edit, '写作', false),
                        ],
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _realmCard(String realmName, int subStage, int exp, int maxExp) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AncientColors.subPanelBg,
        border: Border.all(color: AncientColors.subBorder),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          RealmBadge(realmName: realmName, subStage: subStage),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$realmName · 第 $subStage 层', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AncientColors.textDark)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: maxExp > 0 ? exp / maxExp : 0,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation(AncientColors.accentOrange),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 4),
                Text('$exp / $maxExp 修为', style: const TextStyle(fontSize: 12, color: AncientColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _energyCard(int current, int max, int consecutive, int total) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AncientColors.subPanelBg,
        border: Border.all(color: AncientColors.subBorder),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('灵力', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AncientColors.textDark)),
          const SizedBox(height: 8),
          EnergyBar(currentEnergy: current, maxEnergy: max),
          const SizedBox(height: 4),
          Text('连续 $consecutive 天 · 累计 $total 天', style: const TextStyle(fontSize: 12, color: AncientColors.textMuted)),
        ],
      ),
    );
  }

  Widget _energyDepletedCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AncientColors.subPanelBg,
        border: Border.all(color: AncientColors.subBorder),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.orange),
          const SizedBox(width: 12),
          const Expanded(child: Text('灵力耗尽，休息恢复中...', style: TextStyle(fontSize: 14, color: AncientColors.textMuted))),
        ],
      ),
    );
  }

  Widget _practiceTile(IconData icon, String label, bool isDone, [VoidCallback? onTap]) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: Container(
        decoration: BoxDecoration(
          color: AncientColors.panelBg,
          border: Border.all(color: AncientColors.subBorder),
          borderRadius: BorderRadius.circular(4),
        ),
        child: ListTile(
          dense: true,
          leading: Icon(icon, color: isDone ? Colors.green : AncientColors.woodLight),
          title: Text(label, style: const TextStyle(color: AncientColors.textDark)),
          trailing: isDone
              ? const Icon(Icons.check_circle, color: Colors.green)
              : const Icon(Icons.chevron_right, color: AncientColors.textMuted),
          onTap: onTap ?? () {},
        ),
      ),
    );
  }
}
