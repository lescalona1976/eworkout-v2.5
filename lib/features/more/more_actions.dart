import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/api/api_failure.dart';
import '../../core/api/failure_messages.dart';
import '../../core/network/connectivity_controller.dart';
import '../../core/session/session_controller.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_message.dart';
import '../../design/widgets/app_sheet.dart';
import '../../design/widgets/app_text_field.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_rules.dart';
import 'chronometer_preferences.dart';
import 'files_api.dart';
import 'me_api.dart';

// Las acciones de Más, las de eAuction 2.0 (`more_actions.dart`): cambiar la clave, borrar la cuenta, la foto del perfil y
// limpiar la caché. Toda hoja lleva su ícono; Cancelar va con contorno y lo que borra, en rojo.

// El texto de un fallo con el estado de red de ese momento (la extensión de la 2.5 a eAuction, `failure_messages.dart`). La clave
// actual equivocada se dice claro: el API responde como al entrar (`INVALID_CREDENTIALS`).
String moreFailure(WidgetRef ref, AppLocalizations l10n, ApiFailure failure, {bool password = false}) {
  if (password && failure.hasCode(ApiFailure.invalidCredentials)) return l10n.passwordWrong;
  return failureMessage(l10n, failure, network: ref.read(connectivityProvider)) ?? l10n.errorGeneric;
}

// Cambiar la clave (`POST /me/password`). Los demás aparatos deben entrar con la nueva; este sigue dentro. Pide red: nunca va a
// una cola (en la 2.3.1 viajaba en claro en la cola y sin comprobar la actual, D-7).
Future<void> showChangePasswordSheet(BuildContext context) =>
    showAppSheet<void>(context: context, builder: (_) => const _ChangePasswordSheet());

class _ChangePasswordSheet extends ConsumerStatefulWidget {
  const _ChangePasswordSheet();

  @override
  ConsumerState<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends ConsumerState<_ChangePasswordSheet> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(meApiProvider).changePassword(current: _current.text, next: _next.text);
      if (!mounted) return;
      Navigator.of(context).pop();
      showAppToast(context, l10n.passwordChanged);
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
      title: l10n.passwordChangeTitle,
      leading: const AppSheetIcon(Icons.key_rounded),
      message: l10n.passwordChangeHint,
      footer: AppSheetActions(
        cancelLabel: l10n.cancel,
        onCancel: () => Navigator.of(context).pop(),
        confirmLabel: l10n.passwordChangeAction,
        confirmIcon: Icons.key_rounded,
        onConfirm: _save,
        loading: _busy,
      ),
      children: [
        Form(
          key: _form,
          child: Column(
            children: [
              AppTextField(
                label: l10n.passwordCurrent,
                controller: _current,
                kind: AppFieldKind.password,
                autofocus: true,
                validator: (value) => AuthRules.required(l10n, value),
              ),
              const SizedBox(height: AppSpace.m),
              AppTextField(
                label: l10n.passwordNew,
                controller: _next,
                kind: AppFieldKind.password,
                newPassword: true,
                validator: (value) => AuthRules.password(l10n, value),
              ),
              const SizedBox(height: AppSpace.m),
              AppTextField(
                label: l10n.passwordRepeat,
                controller: _repeat,
                kind: AppFieldKind.password,
                newPassword: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                validator: (value) => value == _next.text ? null : l10n.passwordMismatch,
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpace.m),
          AppMessage(text: _error!, kind: AppMessageKind.error),
        ],
      ],
    );
  }
}

// Borrar la cuenta (`DELETE /me`): el API comprueba la clave y borra todo lo suyo (02-MAS, 3.8); aquí queda olvidar la sesión y
// devolver las preferencias del cronómetro a las de fábrica. Devuelve true si se borró. Pide red.
Future<bool> showDeleteAccountSheet(BuildContext context) async =>
    await showAppSheet<bool>(context: context, builder: (_) => const _DeleteAccountSheet()) ?? false;

class _DeleteAccountSheet extends ConsumerStatefulWidget {
  const _DeleteAccountSheet();

  @override
  ConsumerState<_DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<_DeleteAccountSheet> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(meApiProvider).deleteAccount(_password.text);
      await ref.read(chronometerPreferencesProvider.notifier).reset();
      await ref.read(sessionProvider.notifier).accountDeleted();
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
      title: l10n.deleteAccountTitle,
      leading: const AppSheetIcon(Icons.delete_forever_rounded, destructive: true),
      message: l10n.deleteAccountHint,
      footer: AppSheetActions(
        cancelLabel: l10n.cancel,
        onCancel: () => Navigator.of(context).pop(false),
        confirmLabel: l10n.deleteAccountAction,
        confirmIcon: Icons.delete_forever_rounded,
        onConfirm: _delete,
        destructive: true,
        loading: _busy,
      ),
      children: [
        Form(
          key: _form,
          child: AppTextField(
            label: l10n.deleteAccountPassword,
            controller: _password,
            kind: AppFieldKind.password,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _delete(),
            validator: (value) => AuthRules.required(l10n, value),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpace.m),
          AppMessage(text: _error!, kind: AppMessageKind.error),
        ],
      ],
    );
  }
}

// Cerrar sesión con algo sin subir a la cuenta: hoy, las preferencias del cronómetro cambiadas sin señal. Se avisa antes (CLAUDE.md:
// nunca se pierde lo hecho sin advertir). Siguen en el teléfono y suben al volver a entrar con esta cuenta; si entra otra, mandan
// las de la otra. Devuelve true si el usuario confirma.
Future<bool> confirmSignOutWithPending(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAppConfirmSheet(
    context: context,
    title: l10n.signOutPendingTitle,
    message: l10n.signOutPendingBody,
    icon: Icons.cloud_upload_outlined,
    confirmLabel: l10n.signOut,
    confirmIcon: Icons.logout_rounded,
    cancelLabel: l10n.cancel,
  );
}

// Qué hacer con la foto del perfil.
enum AvatarChoice { camera, gallery, remove }

Future<AvatarChoice?> showAvatarSheet(BuildContext context, {required bool hasPhoto}) => showAppSheet<AvatarChoice>(
  context: context,
  builder: (sheetContext) {
    final l10n = AppLocalizations.of(sheetContext);
    return AppSheetBody(
      title: l10n.profilePhoto,
      leading: const AppSheetIcon(Icons.photo_camera_outlined),
      message: l10n.profilePhotoHint,
      children: [
        AppButton(
          label: l10n.profilePhotoCamera,
          icon: Icons.photo_camera_outlined,
          variant: AppButtonVariant.outline,
          onPressed: () => Navigator.of(sheetContext).pop(AvatarChoice.camera),
        ),
        const SizedBox(height: AppSpace.s),
        AppButton(
          label: l10n.profilePhotoGallery,
          icon: Icons.photo_library_outlined,
          variant: AppButtonVariant.outline,
          onPressed: () => Navigator.of(sheetContext).pop(AvatarChoice.gallery),
        ),
        if (hasPhoto) ...[
          const SizedBox(height: AppSpace.s),
          AppButton(
            label: l10n.profilePhotoRemove,
            icon: Icons.delete_outline_rounded,
            variant: AppButtonVariant.dangerOutline,
            onPressed: () => Navigator.of(sheetContext).pop(AvatarChoice.remove),
          ),
        ],
      ],
    );
  },
);

// La foto del perfil: de sobra para un círculo, y liviana para subir (eAuction).
abstract final class _Avatar {
  static const maxPixels = 1024.0;
  static const jpegQuality = 85;
}

// Toma o elige la foto y la sube (`/files`, destino `avatar`). Devuelve el `profileMedia` nuevo, o null si no se eligió nada.
Future<Object?> pickAndUploadAvatar(WidgetRef ref, AvatarChoice choice) async {
  final picked = await ImagePicker().pickImage(
    source: choice == AvatarChoice.camera ? ImageSource.camera : ImageSource.gallery,
    maxWidth: _Avatar.maxPixels,
    imageQuality: _Avatar.jpegQuality,
  );
  if (picked == null) return null;
  final bytes = await picked.readAsBytes();
  return ref.read(filesApiProvider).uploadAvatar(bytes: bytes, contentType: 'image/jpeg');
}

const _bytesPerKilobyte = 1024;

// La caché: la carpeta temporal (las fotos elegidas, lo compartido) y las imágenes en memoria, como eAuction. Lo guardado en el
// teléfono (drift, las preferencias, la sesión) no se toca.
Future<int> cacheBytes() async {
  try {
    final folder = await getTemporaryDirectory();
    var total = 0;
    await for (final entity in folder.list(recursive: true, followLinks: false)) {
      if (entity is File) total += await entity.length();
    }
    return total;
  } catch (_) {
    return 0;
  }
}

Future<int> clearCache() async {
  final before = await cacheBytes();
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
  try {
    final folder = await getTemporaryDirectory();
    await for (final entity in folder.list(followLinks: false)) {
      try {
        await entity.delete(recursive: true);
      } catch (_) {
        // Un archivo en uso se queda.
      }
    }
  } catch (_) {}
  final after = await cacheBytes();
  return before - after < 0 ? 0 : before - after;
}

// «38 MB»: el tamaño legible.
String readableBytes(int bytes) {
  const units = ['B', 'KB', 'MB', 'GB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= _bytesPerKilobyte && unit < units.length - 1) {
    value /= _bytesPerKilobyte;
    unit++;
  }
  return '${value < 10 && unit > 0 ? value.toStringAsFixed(1) : value.round()} ${units[unit]}';
}
