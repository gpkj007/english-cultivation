import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/character_provider.dart';
import '../../../shared/widgets/energy_bar.dart';
import '../../../shared/widgets/realm_badge.dart';

class PracticeDashboardPage extends ConsumerWidget {
  const PracticeDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(characterProvider);
    final c = state.activeCharacter;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cultivation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.go('/characters'),
          ),
        ],
      ),
      body: c == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Row(
                          children: [
                            RealmBadge(realmName: c.realmName, subStage: c.subStage),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${c.realmName} · Layer ${c.subStage}',
                                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                  SizedBox(height: 8.h),
                                  LinearProgressIndicator(
                                    value: c.maxExp > 0 ? c.exp / c.maxExp : 0,
                                    backgroundColor: Colors.grey[200],
                                    minHeight: 8,
                                  ),
                                  SizedBox(height: 4.h),
                                  Text('${c.exp} / ${c.maxExp} EXP',
                                      style: TextStyle(fontSize: 12.sp, color: Colors.grey[600])),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Energy', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
                            SizedBox(height: 8.h),
                            EnergyBar(currentEnergy: c.currentEnergy, maxEnergy: c.maxEnergy),
                            SizedBox(height: 4.h),
                            Text('Consecutive: ${c.consecutiveDays}d  Total: ${c.totalPracticeDays}d',
                                style: TextStyle(fontSize: 12.sp, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text("Today's Practice", style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                    SizedBox(height: 12.h),
                    if (c.currentEnergy <= 0)
                      Card(
                        color: Colors.grey[100],
                        child: Padding(
                          padding: EdgeInsets.all(16.w),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.orange[700]),
                              SizedBox(width: 12.w),
                              Expanded(child: Text('Energy depleted. Rest to recover.', style: TextStyle(fontSize: 14.sp))),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      _PracticeTile(icon: Icons.menu_book, label: 'Vocabulary', isDone: false, onTap: () {}),
                      _PracticeTile(icon: Icons.hearing, label: 'Listening', isDone: false, onTap: () {}),
                      _PracticeTile(icon: Icons.auto_stories, label: 'Reading', isDone: false, onTap: () {}),
                      _PracticeTile(icon: Icons.record_voice_over, label: 'Speaking', isDone: false, onTap: () {}),
                      _PracticeTile(icon: Icons.edit, label: 'Writing', isDone: false, onTap: () {}),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}

class _PracticeTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDone;
  final VoidCallback onTap;
  const _PracticeTile({required this.icon, required this.label, required this.isDone, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: isDone ? Colors.green : null),
        title: Text(label),
        trailing: isDone ? const Icon(Icons.check_circle, color: Colors.green) : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
