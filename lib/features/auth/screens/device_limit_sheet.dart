import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/api/failure_messages.dart';
import '../../../core/network/connectivity_controller.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../auth_models.dart';
import '../auth_providers.dart';

// La hoja única del límite de aparatos (eAuction `device_limit_sheet.dart`): libera el aparato elegido y entra aquí con las
// mismas credenciales. Lo guardado en el otro teléfono no se pierde. Devuelve true si la sesión quedó abierta.
Future<bool> showDeviceLimitSheet(
  BuildContext context, {
  required DeviceLimit limit,
  required String email,
  required String password,
}) async {
  final signedIn = await showAppSheet<bool>(
    context: context,
    builder: (context) => _DeviceLimitSheet(limit: limit, email: email, password: password),
  );
  return signedIn ?? false;
}

class _DeviceLimitSheet extends ConsumerStatefulWidget {
  const _DeviceLimitSheet({required this.limit, required this.email, required this.password});

  final DeviceLimit limit;
  final String email;
  final String password;

  @override
  ConsumerState<_DeviceLimitSheet> createState() => _DeviceLimitSheetState();
}

class _DeviceLimitSheetState extends ConsumerState<_DeviceLimitSheet> {
  // Elegido de entrada: el que lleva más tiempo sin usarse (el API los manda del más reciente al más viejo).
  late String? _selected = widget.limit.devices.isEmpty ? null : widget.limit.devices.last.deviceId;
  bool _busy = false;
  String? _error;

  Future<void> _release() async {
    final deviceId = _selected;
    if (deviceId == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authActionsProvider)
          .releaseAndSignIn(email: widget.email, password: widget.password, deviceId: deviceId);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = failureMessage(AppLocalizations.of(context), failure, network: ref.read(connectivityProvider));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final devices = widget.limit.devices;
    return AppSheetBody(
      title: l10n.deviceLimitTitle,
      leading: const AppSheetIcon(Icons.devices_outlined),
      message: l10n.deviceLimitBody(widget.limit.maxDevices),
      children: [
        RadioGroup<String>(
          groupValue: _selected,
          onChanged: (value) {
            if (!_busy) setState(() => _selected = value);
          },
          child: Column(
            children: [
              for (final device in devices)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.s),
                  child: _DeviceTile(
                    device: device,
                    selectable: devices.length > 1,
                    selected: device.deviceId == _selected,
                    onTap: _busy ? null : () => setState(() => _selected = device.deviceId),
                  ),
                ),
            ],
          ),
        ),
        if (_error != null) ...[
          AppMessage(text: _error!, kind: AppMessageKind.error),
          const SizedBox(height: AppSpace.s),
        ],
        const SizedBox(height: AppSpace.xs),
        AppButton(
          label: l10n.releaseAndSignIn,
          icon: Icons.login_rounded,
          loading: _busy,
          onPressed: _selected == null ? null : _release,
        ),
        const SizedBox(height: AppSpace.s),
        AppButton(
          label: l10n.cancel,
          icon: Icons.close_rounded,
          variant: AppButtonVariant.outline,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({required this.device, required this.selectable, required this.selected, required this.onTap});

  final SessionDevice device;
  final bool selectable;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final name = [device.deviceBrand, device.deviceModel].whereType<String>().where((s) => s.isNotEmpty).join(' ');
    final platform = (device.platform ?? '').toLowerCase();
    final icon = platform.contains('ios')
        ? Icons.phone_iphone
        : platform.contains('android')
        ? Icons.phone_android
        : Icons.devices_other;

    final details = [
      if (_lastSeen(context) case final date?) l10n.deviceLastUsed(date),
      if ((device.city ?? '').isNotEmpty) device.city!,
    ].join(' · ');

    return Material(
      color: colors.surfaceLow,
      borderRadius: BorderRadius.circular(AppRadius.field),
      child: InkWell(
        onTap: selectable ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.field),
        child: Container(
          padding: const EdgeInsets.all(AppSpace.m),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.field),
            border: Border.all(
              color: selectable && selected ? colors.primary : Colors.transparent,
              width: AppSize.borderWidth,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: AppSize.deviceIcon,
                height: AppSize.deviceIcon,
                decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Icon(icon, size: AppSize.iconSmall, color: colors.ink),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isNotEmpty ? name : (device.platform ?? l10n.deviceUnknown),
                      style: AppText.link.copyWith(color: colors.ink),
                    ),
                    if (details.isNotEmpty) Text(details, style: AppText.small.copyWith(color: colors.muted)),
                  ],
                ),
              ),
              if (selectable) Radio<String>(value: device.deviceId, activeColor: colors.primary),
            ],
          ),
        ),
      ),
    );
  }

  // Solo el día: la base guarda la hora del servidor, y el día basta para reconocer el aparato.
  String? _lastSeen(BuildContext context) {
    final raw = device.lastSeenAt;
    if (raw == null || raw.length < 10) return null;
    final date = DateTime.tryParse(raw.substring(0, 10));
    if (date == null) return null;
    return DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(date);
  }
}
