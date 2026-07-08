import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../core/providers/auth_provider.dart';
import 'theme/app_theme.dart';
import 'router.dart';

class EnglishCultivationApp extends ConsumerStatefulWidget {
  const EnglishCultivationApp({super.key});
  @override
  ConsumerState<EnglishCultivationApp> createState() => _EnglishCultivationAppState();
}

class _EnglishCultivationAppState extends ConsumerState<EnglishCultivationApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(authProvider.notifier).tryAutoLogin());
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    ref.listen<AuthState>(authProvider, (prev, next) {
      if (prev?.status != next.status && next.status != AuthStatus.uninitialized) {
        router.refresh();
      }
    });

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MaterialApp.router(
          title: 'English Cultivation',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          routerConfig: router,
        );
      },
    );
  }
}
