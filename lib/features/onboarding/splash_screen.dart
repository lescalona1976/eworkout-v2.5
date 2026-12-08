import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/session/session_controller.dart';
import '../../core/storage/preferences.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_logo.dart';

// El arranque (maqueta 5): el logo completo sobre blanco, igual que el nativo, dos segundos. Mientras tanto lee la sesión guardada;
// no espera a la red (eAuction, `splash_screen.dart`). Sin «?»: dura dos segundos.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await Future.wait([ref.read(sessionProvider.notifier).restore(), Future<void>.delayed(AppDuration.splashMinimum)]);
    if (!mounted) return;
    final status = ref.read(sessionProvider).status;
    context.go(ref.read(onboardingEnabledProvider) ? AppRoutes.welcome : AppRoutes.afterWelcome(status));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppPalette.launch,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final side = min(constraints.maxWidth, constraints.maxHeight) * AppSize.splashLogoFactor;
            return Center(child: AppLogo(size: min(side, AppSize.contentMaxWidth)));
          },
        ),
      ),
    );
  }
}
