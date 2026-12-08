import 'package:flutter/material.dart';

import '../../../app/config.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_logo.dart';
import '../../../l10n/app_localizations.dart';

// Acerca de (maqueta de Más, cuadro 10), el de eAuction 2.0 (`about_screen.dart`): el logo, la versión de `AppConfig` (en la
// 2.3.1 se escribía a mano, D-17), lo que hace la app, los cuatro párrafos legales de Gelfenstein Farm (los de eAuction, que son
// los de la 1.0 de las dos apps) y las licencias de código abierto.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  // «2.5.0+250» se lee «2.5.0 (250)».
  static String get version {
    final parts = AppConfig.appVersion.split('+');
    return parts.length == 2 ? '${parts[0]} (${parts[1]})' : AppConfig.appVersion;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final paragraph = AppText.small.copyWith(color: colors.ink);
    return AppFormPage(
      title: l10n.aboutTitle,
      subtitle: l10n.aboutVersion(version),
      backLabel: l10n.back,
      onBack: () => Navigator.of(context).maybePop(),
      children: [
        const Center(child: AppLogo(size: AppSize.logoHero)),
        const SizedBox(height: AppSpace.l),
        // Todos los párrafos con la misma letra y el mismo interlineado, el `small` de eAuction (Luis, 8-Dic).
        for (final text in [
          l10n.aboutWhat,
          l10n.aboutParagraph1,
          l10n.aboutParagraph2,
          l10n.aboutParagraph3,
          l10n.aboutParagraph4,
        ]) ...[Text(text, style: paragraph), const SizedBox(height: AppSpace.m)],
        const SizedBox(height: AppSpace.s),
        AppButton(
          label: l10n.aboutLicenses,
          icon: Icons.description_outlined,
          variant: AppButtonVariant.outline,
          onPressed: () => showLicensePage(
            context: context,
            applicationName: l10n.appName,
            applicationVersion: version,
            applicationIcon: const Padding(
              padding: EdgeInsets.all(AppSpace.m),
              child: AppLogo(size: AppSize.logoHero),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.l),
        Center(
          child: Text(
            l10n.aboutCopyright('${DateTime.now().year}'),
            style: AppText.small.copyWith(color: colors.muted),
          ),
        ),
      ],
    );
  }
}
