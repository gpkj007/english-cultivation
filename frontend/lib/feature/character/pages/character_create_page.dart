import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/providers/character_provider.dart';

/// 角色创建页 —— 修仙风（与角色中心风格统一）
/// "开辟新道号"
class CharacterCreatePage extends ConsumerStatefulWidget {
  const CharacterCreatePage({super.key});
  @override
  ConsumerState<CharacterCreatePage> createState() => _CharacterCreatePageState();
}

class _CharacterCreatePageState extends ConsumerState<CharacterCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _selectedGrade = '7';
  String _selectedTextbook = 'pep';
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleCreate() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final result = await ref.read(characterProvider.notifier).createCharacter(
          name: _nameController.text.trim(),
          grade: int.parse(_selectedGrade),
          textbookVer: _selectedTextbook,
        );
    setState(() => _loading = false);
    if (result != null && mounted) {
      context.go('/practice');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('开辟新道号'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.go('/characters'),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              children: [
                // 顶部装饰
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 72.w,
                        height: 72.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppTheme.purpleGoldGradient,
                          boxShadow: [
                            BoxShadow(color: AppTheme.gold.withValues(alpha: 0.4), blurRadius: 16),
                          ],
                        ),
                        child: Icon(Icons.auto_awesome, color: AppTheme.bgDarkest, size: 32.w),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        '道号一经立定 · 不可轻改',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppTheme.textSecondary,
                          letterSpacing: 2,
                          fontFamily: 'PingFang SC',
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 28.h),
                _LabeledField(
                  label: '修士道号',
                  child: TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: '请输入道号（2-12 字）',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    style: const TextStyle(color: AppTheme.textPrimary),
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.isEmpty) return '道号不可为空';
                      if (s.length < 2) return '道号至少 2 字';
                      if (s.length > 12) return '道号不可超过 12 字';
                      return null;
                    },
                    textInputAction: TextInputAction.done,
                  ),
                ),
                SizedBox(height: 20.h),
                _LabeledField(
                  label: '入学年段',
                  child: _GradeSelector(
                    value: _selectedGrade,
                    onChanged: (v) => setState(() => _selectedGrade = v),
                  ),
                ),
                SizedBox(height: 20.h),
                _LabeledField(
                  label: '教材版本',
                  child: _TextbookSelector(
                    value: _selectedTextbook,
                    onChanged: (v) => setState(() => _selectedTextbook = v),
                  ),
                ),
                if (ref.watch(characterProvider).error != null) ...[
                  SizedBox(height: 16.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.error.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: AppTheme.error, size: 18.sp),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            ref.watch(characterProvider).error!,
                            style: TextStyle(color: AppTheme.error, fontSize: 13.sp),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 32.h),
                SizedBox(
                  height: 50.h,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppTheme.goldGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.gold.withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextButton(
                      onPressed: _loading ? null : _handleCreate,
                      style: TextButton.styleFrom(
                        foregroundColor: AppTheme.bgDarkest,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _loading
                          ? SizedBox(
                              width: 22.w,
                              height: 22.w,
                              child: const CircularProgressIndicator(strokeWidth: 2, color: AppTheme.bgDarkest),
                            )
                          : Text(
                              '开辟洞府',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 8,
                                fontFamily: 'PingFang SC',
                              ),
                            ),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Center(
                  child: TextButton(
                    onPressed: () => context.go('/characters'),
                    child: Text(
                      '返回道号册',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13.sp,
                        fontFamily: 'PingFang SC',
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  const _LabeledField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 8.h),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppTheme.goldLight,
              letterSpacing: 2,
              fontFamily: 'PingFang SC',
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// 年段选择器（学段分组）
class _GradeSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const _GradeSelector({required this.value, required this.onChanged});

  static const _groups = <(String, List<(int, String)>)>[
    ('小学', [
      (3, '三年级'),
      (4, '四年级'),
      (5, '五年级'),
      (6, '六年级'),
    ]),
    ('初中', [
      (7, '七年级'),
      (8, '八年级'),
      (9, '九年级'),
    ]),
    ('高中', [
      (10, '高一'),
      (11, '高二'),
      (12, '高三'),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final selected = int.tryParse(value) ?? 7;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppTheme.bgDarkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _groups.map((g) {
          return Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 4.w, bottom: 6.h),
                  child: Text(
                    g.$1,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppTheme.textHint,
                      letterSpacing: 2,
                      fontFamily: 'PingFang SC',
                    ),
                  ),
                ),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: g.$2.map((item) {
                    final isSelected = selected == item.$1;
                    return GestureDetector(
                      onTap: () => onChanged(item.$1.toString()),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          gradient: isSelected ? AppTheme.goldGradient : null,
                          color: isSelected ? null : AppTheme.bgDarkElevated,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? AppTheme.gold : AppTheme.border,
                          ),
                        ),
                        child: Text(
                          item.$2,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: isSelected ? AppTheme.bgDarkest : AppTheme.textSecondary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            fontFamily: 'PingFang SC',
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// 教材版本选择器
class _TextbookSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const _TextbookSelector({required this.value, required this.onChanged});

  static const _options = <(String, String)>[
    ('pep', '人教版'),
    ('waiyan', '外研版'),
    ('oxford', '牛津版'),
    ('bsd', '北师大版'),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: _options.map((o) {
        final isSelected = value == o.$1;
        return GestureDetector(
          onTap: () => onChanged(o.$1),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            decoration: BoxDecoration(
              gradient: isSelected ? AppTheme.purpleGoldGradient : null,
              color: isSelected ? null : AppTheme.bgDarkCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? AppTheme.purpleQi : AppTheme.border,
              ),
            ),
            child: Text(
              o.$2,
              style: TextStyle(
                fontSize: 13.sp,
                color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontFamily: 'PingFang SC',
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
