import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/network/connectivity_controller.dart';
import '../../../core/network/load_state.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_async_view.dart';
import '../../../design/widgets/app_avatar.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_menu.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../horse_actions.dart';
import '../horse_labels.dart';
import '../horse_models.dart';
import '../horses_api.dart';
import '../horses_providers.dart';
import '../widgets/horse_widgets.dart';

// Los usuarios del caballo (360, 4.5; maqueta, entrega 1, cuadro 8): solo el Owner los ve y los cambia (Luis, 8-Dic). En línea,
// nunca en el teléfono, por privacidad; sin correos. Cambiar el acceso es una sola llamada y nunca deja el caballo sin Owner
// (409 `LAST_OWNER`). Sin red dice «Necesita conexión», nunca «Sin usuarios».
final horseUsersProvider = FutureProvider.autoDispose.family<List<HorseUser>, String>(
  (ref, id) => ref.watch(horsesApiProvider).users(id),
);

class HorseUsersScreen extends ConsumerWidget {
  const HorseUsersScreen({super.key, required this.id});

  final String id;

  String _name(AppLocalizations l10n, HorseUser user) =>
      user.isYou ? l10n.horseUsersYou : '${user.firstName} ${user.lastName}'.trim();

  Future<void> _change(BuildContext context, WidgetRef ref, HorseItem item, HorseUser user) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showAppSheet<Object>(
      context: context,
      builder: (sheetContext) => AppSheetBody(
        title: l10n.horseUsersAccessTitle(_name(l10n, user)),
        message: l10n.horseUsersAccessHint,
        leading: const AppSheetIcon(Icons.manage_accounts_outlined),
        children: [
          AppMenuGroup(
            children: [
              for (final level in AccessLevel.values)
                AppMenuRow(
                  icon: accessIcon(level),
                  label: accessLabel(l10n, level),
                  subtitle: accessHint(l10n, level),
                  trailing: level == user.level ? Icon(Icons.check_rounded, color: context.colors.primary) : null,
                  onTap: () => Navigator.of(sheetContext).pop(level),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.m),
          AppMenuGroup(
            children: [
              AppMenuRow(
                icon: Icons.person_remove_outlined,
                label: l10n.horseUsersRemove,
                danger: true,
                onTap: () => Navigator.of(sheetContext).pop('remove'),
              ),
            ],
          ),
        ],
      ),
    );
    if (picked == null || !context.mounted) return;
    final api = ref.read(horsesApiProvider);
    try {
      if (picked is AccessLevel) {
        if (picked == user.level) return;
        await api.setUserAccess(id, user.idUser, picked);
        if (context.mounted) showAppToast(context, l10n.horseUsersChanged);
      } else {
        final confirmed = await showAppConfirmSheet(
          context: context,
          title: l10n.horseUsersRemoveTitle(horseName(l10n, item.name), _name(l10n, user)),
          message: l10n.horseUsersRemoveMessage,
          icon: Icons.person_remove_outlined,
          confirmLabel: l10n.horseUsersRemove,
          confirmIcon: Icons.person_remove_outlined,
          cancelLabel: l10n.cancel,
          destructive: true,
        );
        if (!confirmed) return;
        await api.removeUser(id, user.idUser);
        if (context.mounted) showAppToast(context, l10n.horseUsersRemoved);
      }
      ref.invalidate(horseUsersProvider(id));
      // Si me cambié a mí mismo, mi acceso baja con la sincronía.
      if (user.isYou) ref.read(syncControllerProvider.notifier).kick();
    } on ApiFailure catch (failure) {
      if (context.mounted) {
        showAppToast(
          context,
          horseFailure(l10n, failure, ref.read(connectivityProvider)),
          icon: Icons.error_outline_rounded,
          long: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final item = ref.watch(horseProvider(id)).value;
    final users = ref.watch(horseUsersProvider(id));
    ref.listen<NetworkStatus>(connectivityProvider, (previous, next) {
      if (NetworkStatus.recovered(previous, next) && isNetworkFailure(users.error)) {
        ref.invalidate(horseUsersProvider(id));
      }
    });
    final networkDown = users.hasError && !users.hasValue && isNetworkFailure(users.error);
    return AppFormPage(
      title: l10n.horseUsersTitle,
      subtitle: item == null ? null : horseName(l10n, item.name),
      backLabel: l10n.back,
      onBack: () => Navigator.of(context).maybePop(),
      children: [
        if (networkDown)
          AppStateMessage(
            icon: Icons.wifi_off_rounded,
            title: l10n.horseNeedsConnectionTitle,
            body: l10n.horseNeedsConnectionBody,
            onRetry: () => ref.invalidate(horseUsersProvider(id)),
          )
        else
          AppAsyncView(
            state: loadStateOf<List<HorseUser>>(users, isEmpty: (list) => list.isEmpty),
            emptyMessage: l10n.horseUsersEmpty,
            onRetry: () => ref.invalidate(horseUsersProvider(id)),
            builder: (context) => AppMenuGroup(
              children: [
                for (final user in users.requireValue)
                  AppMenuRow(
                    icon: Icons.person_outline_rounded,
                    glyph: AppAvatar(
                      photoUrl: user.photoUrl,
                      initials: initialsOf(user.firstName, user.lastName),
                      size: AppSize.control,
                    ),
                    label: _name(l10n, user),
                    subtitle: user.firstAccessAt == null
                        ? null
                        : l10n.horseUsersSince(shortDate(context, user.firstAccessAt!)),
                    trailing: AccessBadge(level: user.level),
                    onTap: item == null ? null : () => _change(context, ref, item, user),
                  ),
              ],
            ),
          ),
        if (item != null && item.level.canShare) ...[
          const SizedBox(height: AppSpace.l),
          AppButton(
            label: l10n.horseShare,
            icon: Icons.ios_share_rounded,
            variant: AppButtonVariant.outline,
            onPressed: () => showShareSheet(context, item),
          ),
        ],
        const SizedBox(height: AppSpace.s),
        Text(l10n.horseShareLevels, style: AppText.small.copyWith(color: colors.muted)),
      ],
    );
  }
}
