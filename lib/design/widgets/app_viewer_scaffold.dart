import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_bar_back_button.dart';
import 'app_button.dart';
import 'app_logo.dart';
import 'app_spinner.dart';
import 'app_text_fit.dart';

// La pantalla de todo visor (CLAUDE.md, «Visores: siempre `AppViewerScaffold`, con compartir»), de eAuction 2.0
// (`app_viewer_scaffold.dart`) con la cabecera de eWorkout: volver, el logo, el título con su subtítulo y, a la derecha,
// compartir, siempre. Las acciones propias del visor van a su lado, si las hay.
class AppViewerScaffold extends StatelessWidget {
  const AppViewerScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.onShare,
    required this.shareTooltip,
    this.sharing = false,
    this.actions = const [],
    required this.body,
  });

  final String title;
  final String? subtitle;
  // Compartir recibe dónde está el botón: el iPad ancla ahí su ventana de compartir. Sin nada que compartir todavía (la
  // ayuda mientras carga), null: el botón se ve apagado.
  final void Function(Rect origin)? onShare;
  final String shareTooltip;
  // Mientras se prepara lo que se comparte (se descarga el archivo).
  final bool sharing;
  final List<Widget> actions;
  final Widget body;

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
                  AppBarBackButton(onPressed: () => Navigator.of(context).maybePop()),
                  const SizedBox(width: AppSpace.s),
                  const AppHeaderLogo(),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    // Como el título de las demás barras, crece hasta 1,3; uno largo toma otro renglón y no se corta.
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: AppSize.barTextMaxScale,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            header: true,
                            child: AppWordText(
                              title,
                              maxLines: hasLargeText(context) ? 3 : 2,
                              style: AppText.title.copyWith(color: colors.ink),
                            ),
                          ),
                          if (subtitle != null)
                            AppWordText(subtitle!, maxLines: 2, style: AppText.label.copyWith(color: colors.muted)),
                        ],
                      ),
                    ),
                  ),
                  for (final action in actions) ...[action, const SizedBox(width: AppSpace.s)],
                  Builder(
                    builder: (buttonContext) => sharing
                        ? const SizedBox.square(
                            dimension: AppSize.control,
                            child: Center(child: AppSpinner()),
                          )
                        : AppIconButton(
                            icon: Icons.share_outlined,
                            semanticLabel: shareTooltip,
                            onPressed: onShare == null
                                ? null
                                : () {
                                    final box = buttonContext.findRenderObject()! as RenderBox;
                                    onShare!(box.localToGlobal(Offset.zero) & box.size);
                                  },
                          ),
                  ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
