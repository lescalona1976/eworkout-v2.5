import '../../../design/widgets/app_help_button.dart';
import '../../help/help_models.dart';
import '../../help/help_viewer.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_failure.dart';
import '../../../core/session/biometrics.dart';
import '../../../core/files/file_uploads.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/storage/preferences.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_avatar.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_error_message.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_photo_status.dart';
import '../../../design/widgets/app_switch.dart';
import '../../../design/widgets/app_text_field.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_rules.dart';
import '../../auth/screens/biometric_method.dart';
import '../../photos/photo_actions.dart';
import '../me_api.dart';
import '../more_actions.dart';

// Tu perfil (maqueta de Más, cuadro 2), el de eAuction 2.0 (`profile_screen.dart`): la foto, el nombre, el apellido, el correo y
// el teléfono, y entrar con Face ID o la huella. Solo se envía lo que cambió (en la 2.3.1 se mandaba todo, con la clave). El
// teléfono es opcional. El correo se ve pero no se edita (Luis, 8-Dic): es con lo que se entra; para cambiarlo, se pide por
// Soporte. Pide red para guardar.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final user = ref.read(sessionProvider).user;
    _firstName = TextEditingController(text: user?.firstName ?? '');
    _lastName = TextEditingController(text: user?.lastName ?? '');
    _email = TextEditingController(text: user?.email ?? '');
    _phone = TextEditingController(text: user?.phoneNumber ?? '');
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final user = ref.read(sessionProvider).user;
    if (user == null || !(_form.currentState?.validate() ?? false)) return;
    final changes = <String, Object?>{
      if (_firstName.text.trim() != user.firstName) 'firstName': _firstName.text.trim(),
      if (_lastName.text.trim() != user.lastName) 'lastName': _lastName.text.trim(),
      if (_phone.text.trim() != user.phoneNumber) 'phoneNumber': _phone.text.trim(),
    };
    if (changes.isEmpty) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final updated = await ref.read(meApiProvider).updateProfile(changes);
      await ref.read(sessionProvider.notifier).updateUser(updated);
      if (!mounted) return;
      setState(() => _busy = false);
      showAppToast(context, l10n.profileSaved);
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = moreFailure(ref, l10n, failure);
        });
      }
    }
  }

  // Tu foto por la cola de archivos (decisión del 9-Dic, punto 2): se ve al instante y sube sola, también sin señal.
  Future<void> _photo() async {
    final l10n = AppLocalizations.of(context);
    final user = ref.read(sessionProvider).user;
    if (user == null) return;
    await changePhoto(
      context,
      ref,
      purpose: FilePurpose.avatar,
      target: user.id,
      title: l10n.profilePhoto,
      message: l10n.profilePhotoHint,
      shownHasPhoto: watchAvatar(ref, user).url.isNotEmpty,
      serverHasPhoto: user.hasPhoto,
    );
  }

  Future<void> _biometric(bool value) async {
    final l10n = AppLocalizations.of(context);
    if (value && !await ref.read(biometricsProvider).authenticate(l10n.biometricEnableReason)) return;
    await ref.read(biometricEnabledProvider.notifier).set(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(sessionProvider).user;
    final kind = ref.watch(biometricKindProvider).value ?? BiometricKind.none;
    final biometric = ref.watch(biometricEnabledProvider);
    return AppFormPage(
      title: l10n.profileTitle,
      subtitle: l10n.profileSubtitle,
      action: AppHelpButton(semanticLabel: l10n.help, onPressed: () => openHelp(context, HelpTopic.profile)),
      backLabel: l10n.back,
      onBack: () => Navigator.of(context).maybePop(),
      children: [
        Center(
          child: Builder(
            builder: (context) {
              final photo = watchAvatar(ref, user);
              return AppPhotoStatusFrame(
                size: AppSize.avatarProfile,
                status: photo.status,
                label: photo.status == AppPhotoStatus.uploading ? l10n.photoUploading : l10n.photoNotUploaded,
                child: AppAvatar(
                  photoUrl: photo.url,
                  initials: initialsOf(user?.firstName, user?.lastName),
                  size: AppSize.avatarProfile,
                  onEdit: _photo,
                  editLabel: l10n.profilePhoto,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpace.l),
        Form(
          key: _form,
          child: Column(
            children: [
              AppTextField(
                label: l10n.profileFirstName,
                controller: _firstName,
                kind: AppFieldKind.name,
                validator: (value) => AuthRules.required(l10n, value),
              ),
              const SizedBox(height: AppSpace.m),
              AppTextField(
                label: l10n.profileLastName,
                controller: _lastName,
                kind: AppFieldKind.name,
                validator: (value) => AuthRules.required(l10n, value),
              ),
              const SizedBox(height: AppSpace.m),
              AppTextField(label: l10n.email, controller: _email, kind: AppFieldKind.email, enabled: false),
              const SizedBox(height: AppSpace.xs),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(l10n.profileEmailReadOnly, style: AppText.small.copyWith(color: context.colors.muted)),
              ),
              const SizedBox(height: AppSpace.m),
              AppTextField(
                label: l10n.profilePhone,
                controller: _phone,
                kind: AppFieldKind.phone,
                textInputAction: TextInputAction.done,
              ),
            ],
          ),
        ),
        if (kind != BiometricKind.none) ...[
          const SizedBox(height: AppSpace.m),
          AppSwitchRow(
            label: l10n.profileBiometric(biometricMethodName(l10n, kind)),
            value: biometric,
            onChanged: _biometric,
          ),
        ],
        if (_error != null) ...[const SizedBox(height: AppSpace.m), AppErrorMessage(text: _error!)],
        const SizedBox(height: AppSpace.l),
        AppButton(label: l10n.profileSave, icon: Icons.check_rounded, loading: _busy, onPressed: _save),
      ],
    );
  }
}
