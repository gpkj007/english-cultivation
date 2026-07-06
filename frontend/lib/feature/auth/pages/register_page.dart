import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/providers/auth_provider.dart';

/// 注册页 —— 修仙风沉浸式（与登录页风格统一）
/// "立道号"
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});
  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _agreeTerms = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;
    if (phone.isEmpty || password.isEmpty) return;
    if (password != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('两次心法密钥不一致')),
      );
      return;
    }
    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先勾选仙门规约')),
      );
      return;
    }
    ref.read(authProvider.notifier).register(phone, password);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    ref.listen<AuthState>(authProvider, (prev, next) {
      if (next.status == AuthStatus.authenticated) {
        context.go('/characters');
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('立道号'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 28.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 24.h),
                  _buildHeader(),
                  SizedBox(height: 32.h),
                  _buildForm(authState),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 72.w,
          height: 72.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppTheme.purpleGoldGradient,
            boxShadow: [
              BoxShadow(
                color: AppTheme.gold.withValues(alpha: 0.4),
                blurRadius: 16,
              ),
            ],
          ),
          child: Icon(Icons.auto_awesome, color: AppTheme.bgDarkest, size: 32.w),
        ),
        SizedBox(height: 14.h),
        Text(
          '开辟洞府',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
            letterSpacing: 6,
            fontFamily: 'PingFang SC',
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          '立道号 · 入仙籍 · 修万法',
          style: TextStyle(
            fontSize: 12.sp,
            color: AppTheme.textSecondary,
            letterSpacing: 3,
            fontFamily: 'PingFang SC',
          ),
        ),
      ],
    );
  }

  Widget _buildForm(AuthState authState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LabeledField(
          label: '道号通联',
          child: TextField(
            controller: _phoneController,
            decoration: const InputDecoration(
              hintText: '请输入手机号',
              prefixIcon: Icon(Icons.phone_iphone),
            ),
            keyboardType: TextInputType.phone,
            style: const TextStyle(color: AppTheme.textPrimary),
            textInputAction: TextInputAction.next,
          ),
        ),
        SizedBox(height: 16.h),
        _LabeledField(
          label: '心法密钥',
          child: TextField(
            controller: _passwordController,
            decoration: InputDecoration(
              hintText: '请设置密码（不少于 6 位）',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            obscureText: _obscurePassword,
            style: const TextStyle(color: AppTheme.textPrimary),
            textInputAction: TextInputAction.next,
          ),
        ),
        SizedBox(height: 16.h),
        _LabeledField(
          label: '再诵密钥',
          child: TextField(
            controller: _confirmController,
            decoration: const InputDecoration(
              hintText: '请再次输入密码',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            obscureText: _obscurePassword,
            style: const TextStyle(color: AppTheme.textPrimary),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _handleRegister(),
          ),
        ),
        if (authState.error != null) ...[
          SizedBox(height: 12.h),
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
                    authState.error!,
                    style: TextStyle(color: AppTheme.error, fontSize: 13.sp),
                  ),
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: 16.h),
        // 仙门规约
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 24.w,
              height: 24.w,
              child: Checkbox(
                value: _agreeTerms,
                onChanged: (v) => setState(() => _agreeTerms = v ?? false),
                checkColor: AppTheme.bgDarkest,
                fillColor: WidgetStateProperty.all(_agreeTerms ? AppTheme.gold : AppTheme.bgDarkCard),
                side: const BorderSide(color: AppTheme.border),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: '我已阅读并接受 ',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.sp, fontFamily: 'PingFang SC'),
                  children: [
                    TextSpan(
                      text: '《仙门规约》',
                      style: TextStyle(color: AppTheme.goldLight, fontSize: 12.sp),
                    ),
                    TextSpan(
                      text: ' 与 ',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.sp),
                    ),
                    TextSpan(
                      text: '《隐私护道法》',
                      style: TextStyle(color: AppTheme.goldLight, fontSize: 12.sp),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 24.h),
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
              onPressed: authState.status == AuthStatus.loading ? null : _handleRegister,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.bgDarkest,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: authState.status == AuthStatus.loading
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
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '已有道号？',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.sp, fontFamily: 'PingFang SC'),
            ),
            TextButton(
              onPressed: () => context.go('/login'),
              child: Text(
                '返回山门',
                style: TextStyle(
                  color: AppTheme.goldLight,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'PingFang SC',
                ),
              ),
            ),
          ],
        ),
      ],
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
