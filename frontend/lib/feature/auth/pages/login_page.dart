import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/ancient_theme.dart';
import '../../../shared/widgets/ancient_panel.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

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
          title: '修 仙 · 登 录',
          width: 420,
          height: 480,
          child: SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 20),
                    const Text('🌿', style: TextStyle(fontSize: 64)),
                    const SizedBox(height: 8),
                    const Text('English Cultivation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AncientColors.textDark, letterSpacing: 2)),
                    const SizedBox(height: 30),
                    AncientInput(
                      controller: _phoneController,
                      label: '道号 / 手机',
                      icon: Icons.phone,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    AncientInput(
                      controller: _passwordController,
                      label: '密 钥',
                      icon: Icons.lock,
                      obscure: true,
                    ),
                    if (authState.error != null) ...[
                      const SizedBox(height: 8),
                      Text(authState.error!, style: const TextStyle(color: AncientColors.accentRed, fontSize: 13)),
                    ],
                    const SizedBox(height: 24),
                    AncientBtn(
                      label: '踏入仙途',
                      loading: authState.status == AuthStatus.loading,
                      onPressed: _handleLogin,
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => context.go('/register'),
                      child: const Text('尚无道号？即刻注册', style: TextStyle(color: AncientColors.woodLight, fontSize: 13)),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
