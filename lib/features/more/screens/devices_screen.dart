import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/network/connectivity_controller.dart';
import '../../../core/network/load_state.dart';
import '../../../core/session/session_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_async_view.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_error_message.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_menu.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../design/widgets/app_text_field.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../me_api.dart';
import '../more_actions.dart';

// Tus aparatos con sesión y tus últimos accesos (maqueta de Más, cuadro 5), los de eAuction 2.0 (`devices_screen.dart`). Nuevo:
// la 2.3.1 no lo tenía, y la regla de una cuenta por teléfono lo necesita. Salen de `GET /me/devices` y `GET /me/logins` (los
// del último mes, hasta 20). Sin red, el estado de eAuction (`AppAsyncView`) y se recarga solo al volver la señal.
final meDevicesProvider = FutureProvider.autoDispose<List<MeDevice>>((ref) => ref.watch(meApiProvider).devices());
final meLoginsProvider = FutureProvider.autoDispose<List<MeLogin>>((ref) => ref.watch(meApiProvider).logins());

class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  // Liberar otro aparato, con tu clave (eAuction, Luis 16-Nov). El actual no lleva el botón: para ese está «Cerrar sesión».
  Future<void> _release(BuildContext context, WidgetRef ref, MeDevice device) async {
    final l10n = AppLocalizations.of(context);
    final email = ref.read(sessionProvider).user?.email;
    if (email == null) return;
    final released = await showAppSheet<bool>(
      context: context,
      builder: (_) => _ReleaseSheet(device: device, email: email),
    );
    if (released != true || !context.mounted) return;
    ref.invalidate(meDevicesProvider);
    showAppToast(context, l10n.devicesReleased);
  }

  void _reload(WidgetRef ref) {
    ref.invalidate(meDevicesProvider);
    ref.invalidate(meLoginsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final devices = ref.watch(meDevicesProvider);
    final logins = ref.watch(meLoginsProvider);
    // Al volver la señal, lo que falló por red se recarga solo (eAuction, doc 03 §4).
    ref.listen<NetworkStatus>(connectivityProvider, (previous, next) {
      if (NetworkStatus.recovered(previous, next) &&
          (isNetworkFailure(devices.error) || isNetworkFailure(logins.error))) {
        _reload(ref);
      }
    });
    String when(DateTime? at) => at == null ? '' : DateFormat.MMMd(locale).add_jm().format(at.toLocal());

    final state = loadStateOf<List<MeDevice>>(devices, isEmpty: (_) => false);
    return AppFormPage(
      title: l10n.devicesTitle,
      subtitle: devices.value == null ? null : l10n.moreDevicesCount(devices.value!.length),
      backLabel: l10n.back,
      onBack: () => Navigator.of(context).maybePop(),
      children: [
        AppAsyncView(
          state: state,
          emptyMessage: l10n.devicesEmpty,
          onRetry: () => _reload(ref),
          builder: (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppMenuGroup(
                title: l10n.devicesSection,
                children: [
                  for (final device in devices.requireValue)
                    AppMenuRow(
                      icon: Icons.smartphone_rounded,
                      label: device.current ? '${device.name} · ${l10n.devicesThis}' : device.name,
                      // Cuándo y dónde, debajo: a la derecha va el botón y no cabían los dos.
                      subtitle: [when(device.lastSeenAt), device.place].where((part) => part.isNotEmpty).join(' · '),
                      trailing: device.current
                          ? const SizedBox.shrink()
                          : AppButton(
                              label: l10n.devicesRelease,
                              icon: Icons.link_off_rounded,
                              variant: AppButtonVariant.dangerOutline,
                              size: AppButtonSize.compact,
                              expand: false,
                              onPressed: () => _release(context, ref, device),
                            ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpace.s),
              Text(l10n.devicesHint, style: AppText.small.copyWith(color: colors.muted)),
              const SizedBox(height: AppSpace.l),
              ...switch (logins) {
                AsyncValue(:final value?) when value.isEmpty => [AppMessage(text: l10n.devicesEmpty)],
                AsyncValue(:final value?) => [
                  AppMenuGroup(
                    title: l10n.loginsSection,
                    children: [
                      for (final login in value)
                        AppMenuRow(icon: Icons.place_outlined, label: when(login.at), subtitle: login.place),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s),
                  Text(l10n.loginsHint, style: AppText.small.copyWith(color: colors.muted)),
                ],
                // La misma falla que la lista de arriba: sin red o sin servidor, el mensaje grande con reintentar.
                AsyncValue(:final error?) => [
                  AppLoadFailure(state: loadStateOfError(error), onRetry: () => ref.invalidate(meLoginsProvider)),
                ],
                _ => const <Widget>[],
              },
            ],
          ),
        ),
      ],
    );
  }
}

class _ReleaseSheet extends ConsumerStatefulWidget {
  const _ReleaseSheet({required this.device, required this.email});

  final MeDevice device;
  final String email;

  @override
  ConsumerState<_ReleaseSheet> createState() => _ReleaseSheetState();
}

class _ReleaseSheetState extends ConsumerState<_ReleaseSheet> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _release() async {
    final l10n = AppLocalizations.of(context);
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(meApiProvider)
          .releaseDevice(email: widget.email, password: _password.text, deviceId: widget.device.deviceId);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = moreFailure(ref, l10n, failure, password: true);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetBody(
      title: l10n.devicesReleaseTitle(widget.device.name),
      leading: const AppSheetIcon(Icons.phonelink_erase_rounded, destructive: true),
      message: l10n.devicesReleaseHint,
      footer: AppSheetActions(
        cancelLabel: l10n.cancel,
        onCancel: () => Navigator.of(context).pop(false),
        confirmLabel: l10n.devicesRelease,
        confirmIcon: Icons.phonelink_erase_rounded,
        onConfirm: _release,
        destructive: true,
        loading: _busy,
      ),
      children: [
        Form(
          key: _form,
          child: AppTextField(
            label: l10n.passwordCurrent,
            controller: _password,
            kind: AppFieldKind.password,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _release(),
            validator: (value) => (value ?? '').isEmpty ? l10n.requiredField : null,
          ),
        ),
        if (_error != null) ...[const SizedBox(height: AppSpace.m), AppErrorMessage(text: _error!)],
      ],
    );
  }
}
