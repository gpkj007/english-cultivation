import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/models/character_models.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/character_provider.dart';
import '../../../shared/widgets/realm_badge.dart';

/// 角色中心 —— 修仙风
/// "道号册"：管理一个账号下多个修士角色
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

  Future<void> _logout() async {
    await ref.read(authProvider.notifier).logout();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(characterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('道号册'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, size: 20),
            tooltip: '退出登录',
            onPressed: _logout,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: RefreshIndicator(
            color: AppTheme.gold,
            backgroundColor: AppTheme.bgDarkElevated,
            onRefresh: () => ref.read(characterProvider.notifier).loadCharacters(),
            child: state.loading && state.characters.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.characters.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [_buildEmpty()],
                      )
                    : ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 96.h),
                        children: [
                          _buildStatsBar(state.characters.length),
                          SizedBox(height: 16.h),
                          ...state.characters.map((c) {
                            final isActive = state.activeCharacter?.id == c.id;
                            return Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: _CharacterCard(
                                character: c,
                                isActive: isActive,
                                onTap: () {
                                  ref.read(characterProvider.notifier).activateCharacter(c.id);
                                  context.go('/practice');
                                },
                              ),
                            );
                          }),
                          // 新建角色入口
                          _CreateCard(onTap: () => context.go('/characters/create')),
                        ],
                      ),
          ),
        ),
      ),
      floatingActionButton: state.characters.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/characters/create'),
              icon: const Icon(Icons.add),
              label: const Text('新立道号', style: TextStyle(fontFamily: 'PingFang SC')),
            )
          : null,
    );
  }

  Widget _buildStatsBar(int count) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppTheme.bgDarkElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Icon(Icons.menu_book, color: AppTheme.goldLight, size: 18.sp),
          SizedBox(width: 8.w),
          Text(
            '洞府修炼之人',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.sp, fontFamily: 'PingFang SC'),
          ),
          const Spacer(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              gradient: AppTheme.goldGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '道友 $count 人',
              style: TextStyle(
                color: AppTheme.bgDarkest,
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                fontFamily: 'PingFang SC',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.6,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88.w,
              height: 88.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.bgDarkElevated,
                border: Border.all(color: AppTheme.border),
              ),
              child: Icon(Icons.self_improvement, size: 44.w, color: AppTheme.gold),
            ),
            SizedBox(height: 20.h),
            Text(
              '尚未开辟洞府',
              style: TextStyle(
                fontSize: 18.sp,
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
                fontFamily: 'PingFang SC',
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              '立一道号，开启修仙之路',
              style: TextStyle(fontSize: 13.sp, color: AppTheme.textSecondary, fontFamily: 'PingFang SC'),
            ),
            SizedBox(height: 24.h),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppTheme.goldGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: AppTheme.gold.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4)),
                ],
              ),
              child: TextButton.icon(
                onPressed: () => context.go('/characters/create'),
                icon: Icon(Icons.add, color: AppTheme.bgDarkest, size: 18.sp),
                label: Text(
                  '立道号',
                  style: TextStyle(
                    color: AppTheme.bgDarkest,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 4,
                    fontFamily: 'PingFang SC',
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 14.h),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 单个角色卡片
class _CharacterCard extends StatelessWidget {
  final CharacterSummary character;
  final bool isActive;
  final VoidCallback onTap;
  const _CharacterCard({required this.character, required this.isActive, required this.onTap});

  String get _subStageLabel {
    final s = character.subStage;
    if (s <= 0) return '';
    // 练气期为 X 层
    if (character.realmName.isNotEmpty && character.realmName[0] == '练') {
      return '第 $s 层';
    }
    const labels = ['初期', '中期', '后期'];
    return labels.length >= s ? labels[s - 1] : '';
  }

  String get _gradeLabel {
    const names = ['', '', '', '三年级', '四年级', '五年级', '六年级', '七年级', '八年级', '九年级', '高一', '高二', '高三'];
    return character.grade >= 0 && character.grade < names.length ? names[character.grade] : '${character.grade}年级';
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: AppTheme.bgDarkElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive ? AppTheme.gold.withValues(alpha: 0.8) : AppTheme.border,
              width: isActive ? 1.5 : 1,
            ),
            boxShadow: isActive
                ? [BoxShadow(color: AppTheme.gold.withValues(alpha: 0.15), blurRadius: 16, spreadRadius: 1)]
                : null,
          ),
          child: Row(
            children: [
              RealmBadge(realmName: character.realmName, subStage: character.subStage, size: 52.w),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            character.name,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                              fontFamily: 'PingFang SC',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (character.spiritRoot.isNotEmpty) ...[
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: AppTheme.purpleQi.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppTheme.purpleQi.withValues(alpha: 0.5)),
                            ),
                            child: Text(
                              character.spiritRoot,
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: AppTheme.purpleQi,
                                fontFamily: 'PingFang SC',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 4.h,
                      children: [
                        _Chip(label: character.realmName),
                        if (_subStageLabel.isNotEmpty) _Chip(label: _subStageLabel),
                        _Chip(label: _gradeLabel),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    // 灵力进度
                    Row(
                      children: [
                        Icon(Icons.bolt, color: AppTheme.goldLight, size: 12.sp),
                        SizedBox(width: 4.w),
                        Text(
                          '灵力 ${character.exp}',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppTheme.textHint,
                            fontFamily: 'PingFang SC',
                          ),
                        ),
                        const Spacer(),
                        if (isActive)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: AppTheme.success.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '当前修炼',
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: AppTheme.success,
                                fontFamily: 'PingFang SC',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Icon(Icons.chevron_right, color: AppTheme.textHint, size: 22.sp),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 11.sp,
        color: AppTheme.textSecondary,
        fontFamily: 'PingFang SC',
      ),
    );
  }
}

/// 新建角色卡片（虚位）
class _CreateCard extends StatelessWidget {
  final VoidCallback onTap;
  const _CreateCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 18.h),
          decoration: BoxDecoration(
            color: AppTheme.bgDarkElevated.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.border,
              width: 1,
              style: BorderStyle.solid,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_circle_outline, color: AppTheme.gold, size: 18.sp),
              SizedBox(width: 8.w),
              Text(
                '再立一道号',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppTheme.goldLight,
                  fontFamily: 'PingFang SC',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


