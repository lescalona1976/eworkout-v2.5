import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_bar_back_button.dart';
import 'app_logo.dart';
import 'app_page_bar.dart';

// La página de formulario de eAuction (`AppFormPage`), la de todas las páginas internas: el título va en la barra, con su frase
// corta, y no se repite en el cuerpo (maqueta de la cabecera, entrega 3, Luis 13-Dic). Crear cuenta, olvidé mi clave y verificar el
// correo quedan como en eAuction, con `titleInBody`: volver a la izquierda, el logo a la derecha y el título grande en el cuerpo.
class AppFormPage extends StatelessWidget {
  const AppFormPage({
    super.key,
    required this.title,
    this.subtitle,
    this.intro,
    this.titleInBody = false,
    required this.backLabel,
    required this.onBack,
    required this.children,
    this.action,
    this.onNearEnd,
  }) : assert(!titleInBody || intro == null, 'Con el título en el cuerpo, la frase es `subtitle`.');

  final String title;
  // La frase corta debajo del título, de un renglón.
  final String? subtitle;
  // Una frase larga: al empezar el cuerpo, para no cortarla en la barra.
  final String? intro;
  // Solo las páginas de acceso.
  final bool titleInBody;
  final String backLabel;
  final VoidCallback onBack;
  final List<Widget> children;
  // Un botón de 38 en la barra, a la derecha: la ayuda «?» (la ranura de eAuction).
  final Widget? action;
  // Opcional: se llama al acercarse al final, para pedir la página siguiente (la bandeja, de 50 en 50; eAuction, igual).
  final VoidCallback? onNearEnd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.screen,
      appBar: titleInBody
          ? null
          : AppPageBar(title: title, subtitle: subtitle, backLabel: backLabel, onBack: onBack, actions: [?action]),
      body: SafeArea(
        child: Column(
          children: [
            if (titleInBody)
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
                  padding: EdgeInsets.fromLTRB(
                    AppSpace.l,
                    titleInBody ? AppSpace.xs : AppSpace.l,
                    AppSpace.l,
                    AppSpace.xl,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (titleInBody) ...[
                            Semantics(
                              header: true,
                              child: Text(title, style: AppText.headline.copyWith(color: colors.ink)),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: AppSpace.xs),
                              Text(subtitle!, style: AppText.small.copyWith(color: colors.muted)),
                            ],
                            const SizedBox(height: AppSpace.l),
                          ] else if (intro != null) ...[
                            Text(intro!, style: AppText.small.copyWith(color: colors.muted)),
                            const SizedBox(height: AppSpace.l),
                          ],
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
