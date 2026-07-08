import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/ancient_theme.dart';
import '../../../shared/widgets/ancient_panel.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});
  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('两次密钥不一致')));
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
          title: '修 仙 · 注 册',
          width: 420,
          height: 520,
          child: SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 20),
                    const Text('🪷', style: TextStyle(fontSize: 64)),
                    const SizedBox(height: 8),
                    const Text('凝 聚 道 基', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AncientColors.textDark, letterSpacing: 4)),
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
                    const SizedBox(height: 16),
                    AncientInput(
                      controller: _confirmController,
                      label: '确认密钥',
                      icon: Icons.lock,
                      obscure: true,
                    ),
                    if (authState.error != null) ...[
                      const SizedBox(height: 8),
                      Text(authState.error!, style: const TextStyle(color: AncientColors.accentRed, fontSize: 13)),
                    ],
                    const SizedBox(height: 24),
                    AncientBtn(
                      label: '凝 聚 道 基',
                      loading: authState.status == AuthStatus.loading,
                      onPressed: _handleRegister,
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => context.go('/login'),
                      child: const Text('已有道号？返回登录', style: TextStyle(color: AncientColors.woodLight, fontSize: 13)),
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
