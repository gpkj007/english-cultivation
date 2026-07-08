import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/character_provider.dart';
import '../../../core/theme/ancient_theme.dart';
import '../../../shared/widgets/ancient_panel.dart';
import '../../../shared/widgets/realm_badge.dart';

class CharacterListPage extends ConsumerStatefulWidget {
  const CharacterListPage({super.key});
  @override
  ConsumerState<CharacterListPage> createState() => _CharacterListPageState();
}

class _CharacterListPageState extends ConsumerState<CharacterListPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(characterProvider.notifier).loadCharacters());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(characterProvider);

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
          title: '选 择 化 身',
          width: 600,
          height: 500,
          actions: [
            GestureDetector(
              onTap: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
              child: const Text('退出登录', style: TextStyle(color: AncientColors.gold, fontSize: 14)),
            ),
          ],
          child: state.loading
              ? const Center(child: CircularProgressIndicator())
              : state.characters.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🧘', style: TextStyle(fontSize: 80)),
                          const SizedBox(height: 16),
                          const Text('尚无化身', style: TextStyle(fontSize: 18, color: AncientColors.textMuted)),
                          const SizedBox(height: 24),
                          AncientBtn(label: '创 建 化 身', onPressed: () => context.go('/characters/create')),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(25),
                      child: ListView.builder(
                        itemCount: state.characters.length,
                        itemBuilder: (_, i) {
                          final c = state.characters[i];
                          final isActive = state.activeCharacter?.id == c.id;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AncientColors.subPanelBg,
                              border: Border.all(color: isActive ? AncientColors.gold : AncientColors.subBorder, width: isActive ? 2 : 1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: () {
                                ref.read(characterProvider.notifier).activateCharacter(c.id);
                                context.go('/characters/info');
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    RealmBadge(realmName: c.realmName, subStage: c.subStage),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(c.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AncientColors.textDark)),
                                              if (c.spiritRoot.isNotEmpty) ...[
                                                const SizedBox(width: 8),
                                                Text('[${c.spiritRoot}]', style: const TextStyle(fontSize: 12, color: AncientColors.textMuted)),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text('Grade ${c.grade} · ${c.realmName}', style: const TextStyle(fontSize: 14, color: AncientColors.textMuted)),
                                          if (isActive)
                                            const Padding(
                                              padding: EdgeInsets.only(top: 4),
                                              child: Text('当前化身', style: TextStyle(fontSize: 12, color: Color(0xFF155724))),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right, color: AncientColors.textMuted),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ),
    );
  }
}
