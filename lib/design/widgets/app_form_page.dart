import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_bar_back_button.dart';
import 'app_logo.dart';

// La página de formulario de eAuction (`AppFormPage`): la barra con «volver» a la izquierda y el logo de cabecera a la derecha,
// el título, el texto y el formulario. La usan olvidé mi clave, crear cuenta y verificar el correo. Sin foto (maqueta 4).
class AppFormPage extends StatelessWidget {
  const AppFormPage({
    super.key,
    required this.title,
    this.subtitle,
    required this.backLabel,
    required this.onBack,
    required this.children,
    this.action,
    this.onNearEnd,
  });

  final String title;
  final String? subtitle;
  final String backLabel;
  final VoidCallback onBack;
  final List<Widget> children;
  // Un botón de 38 en la barra, antes del logo: la ayuda «?» (la ranura de eAuction).
  final Widget? action;
  // Opcional: se llama al acercarse al final, para pedir la página siguiente (la bandeja, de 50 en 50; eAuction, igual).
  final VoidCallback? onNearEnd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.screen,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.m, AppSpace.xs, AppSpace.l, AppSpace.xs),
              child: Row(
                children: [
                  AppBarBackButton(onPressed: onBack, label: backLabel),
                  const Spacer(),
                  if (action != null) ...[action!, const SizedBox(width: AppSpace.s)],
                  const AppHeaderLogo(),
                ],
              ),
            ),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  final metrics = notification.metrics;
                  if (onNearEnd != null &&
                      notification.depth == 0 &&
                      metrics.extentAfter < AppSize.loadMoreViewports * metrics.viewportDimension) {
                    onNearEnd!();
                  }
                  return false;
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.xs, AppSpace.l, AppSpace.xl),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(title, style: AppText.headline.copyWith(color: colors.ink)),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: AppSpace.xs),
                            Text(subtitle!, style: AppText.small.copyWith(color: colors.muted)),
                          ],
                          const SizedBox(height: AppSpace.l),
                          ...children,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
