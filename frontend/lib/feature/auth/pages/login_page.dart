import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/providers/auth_provider.dart';

/// 登录页 —— 修仙风沉浸式
/// "踏入仙门"
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    if (phone.isEmpty || password.isEmpty) return;
    ref.read(authProvider.notifier).login(phone, password);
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
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: MediaQuery.sizeOf(context).height - MediaQuery.paddingOf(context).vertical),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 28.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 60.h),
                    _buildHeader(),
                    SizedBox(height: 48.h),
                    _buildForm(authState),
                    SizedBox(height: 24.h),
                  ],
                ),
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
        // 太极/葫芦图标（用 CustomPaint 绘制简洁符）
        Container(
          width: 96.w,
          height: 96.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppTheme.purpleGoldGradient,
            boxShadow: [
              BoxShadow(
                color: AppTheme.purpleQi.withValues(alpha: 0.5),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: CustomPaint(painter: _TaijiPainter()),
        ),
        SizedBox(height: 20.h),
        Text(
          '英语修仙',
          style: TextStyle(
            fontSize: 30.sp,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
            letterSpacing: 6,
            fontFamily: 'PingFang SC',
            shadows: const [
              Shadow(color: AppTheme.gold, blurRadius: 12),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'English Cultivation',
          style: TextStyle(
            fontSize: 13.sp,
            color: AppTheme.goldLight,
            letterSpacing: 2,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          '一念修仙，万卷成道',
          style: TextStyle(
            fontSize: 13.sp,
            color: AppTheme.textSecondary,
            letterSpacing: 4,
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
        // 手机号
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
        // 密码
        _LabeledField(
          label: '心法密钥',
          child: TextField(
            controller: _passwordController,
            decoration: InputDecoration(
              hintText: '请输入密码',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            obscureText: _obscurePassword,
            style: const TextStyle(color: AppTheme.textPrimary),
            onSubmitted: (_) => _handleLogin(),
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
        SizedBox(height: 28.h),
        // 登录按钮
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
              onPressed: authState.status == AuthStatus.loading ? null : _handleLogin,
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
                      '踏入仙门',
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
              '尚未拜入仙门？',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.sp, fontFamily: 'PingFang SC'),
            ),
            TextButton(
              onPressed: () => context.go('/register'),
              child: Text(
                '立道号',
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

/// 字段标签 + 输入框包装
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

/// 简化太极图绘制
class _TaijiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.32;

    // 外圈
    final outerPaint = Paint()
      ..color = AppTheme.bgDarkest
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, r, outerPaint);

    // S 形分割（用两个小圆近似）
    final blackPaint = Paint()..color = AppTheme.bgDarkest;
    final whitePaint = Paint()..color = AppTheme.goldLight;

    // 上半黑
    canvas.drawArc(Rect.fromCircle(center: center, radius: r), -math.pi / 2, math.pi, true, blackPaint);
    // 右小圆（白）
    canvas.drawCircle(Offset(center.dx, center.dy - r / 2), r / 2, whitePaint);
    // 左小圆（黑）
    canvas.drawCircle(Offset(center.dx, center.dy + r / 2), r / 2, blackPaint);
    // 鱼眼
    canvas.drawCircle(Offset(center.dx, center.dy - r / 2), r / 8, blackPaint);
    canvas.drawCircle(Offset(center.dx, center.dy + r / 2), r / 8, whitePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
