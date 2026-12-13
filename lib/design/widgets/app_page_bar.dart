import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_bar_back_button.dart';
import 'app_logo.dart';

// La barra de arriba de las páginas internas: volver, el logo y el título a la izquierda, con su frase corta debajo, y los botones a
// la derecha (maqueta de la cabecera, entrega 3, Luis 13-Dic). El título va solo aquí: no se repite en el cuerpo y no se va al
// bajar. La barra de las seis pantallas principales es `AppMenuBar`.
class AppPageBar extends StatelessWidget implements PreferredSizeWidget {
  const AppPageBar({
    super.key,
    required this.title,
    this.subtitle,
    this.backLabel,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  // Una frase corta, de un renglón. La que no cabe va en el cuerpo (`AppFormPage.intro`).
  final String? subtitle;
  final String? backLabel;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppBar(
      backgroundColor: colors.card,
      surfaceTintColor: colors.card,
      automaticallyImplyLeading: false,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadius.bar))),
      centerTitle: false,
      titleSpacing: AppSpace.s,
      leadingWidth: AppSize.control + AppSpace.l,
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(start: AppSpace.l),
        child: Center(
          child: AppBarBackButton(onPressed: onBack, label: backLabel),
        ),
      ),
      title: Row(
        children: [
          const AppHeaderLogo(),
          const SizedBox(width: AppSpace.s),
          // Un título largo, o la letra grande del teléfono, se achica lo justo: nunca se corta.
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: kToolbarHeight),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Semantics(
                            header: true,
                            child: Text(title, maxLines: 1, style: AppText.barTitle.copyWith(color: colors.ink)),
                          ),
                        ),
                      ),
                      // La frase también se achica; solo el nombre muy largo de un caballo termina en «…».
                      if (subtitle case final subtitle?)
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: constraints.maxWidth * AppSize.barTextMaxScale),
                              child: Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.label.copyWith(color: colors.muted),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        for (final (index, action) in actions.indexed) ...[if (index > 0) const SizedBox(width: AppSpace.s), action],
        SizedBox(width: actions.isEmpty ? AppSpace.s : AppSpace.l),
      ],
    );
  }
}
