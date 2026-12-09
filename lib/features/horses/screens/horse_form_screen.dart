import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/files/file_uploads.dart';

import '../../../core/session/profile_photo.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_collapse.dart';
import '../../../design/widgets/app_form_page.dart';
import '../../../design/widgets/app_help_button.dart';
import '../../../design/widgets/app_initials_circle.dart';
import '../../../design/widgets/app_menu.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_photo_status.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../design/widgets/app_swatch.dart';
import '../../../design/widgets/app_text_field.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../../help/help_models.dart';
import '../../help/help_viewer.dart';
import '../../more/chronometer_preferences.dart';
import '../../photos/photo_actions.dart';
import '../horse_labels.dart';
import '../horse_models.dart';
import '../horses_providers.dart';
import '../horses_repository.dart';
import '../widgets/horse_widgets.dart';

// Agregar o editar un caballo (360, 4.4; maqueta, entrega 1, cuadros 5 y 6), con `AppFormPage`. El sexo y el pelaje en hoja,
// nunca en combo; peso y alzada en «Más datos», cerrado; sin «Mi tipo de acceso» (el creador es Owner). Todo va a drift y a
// la cola: funciona igual sin red. La foto que ya tiene se ve arriba, como en el perfil; cambiarla espera al almacenamiento de
// archivos (Luis, 8-Dic). Desde el 9-Dic la foto se cambia aquí (maqueta de fotos y archivos, cuadro 1): al editar, entra a la
// cola al momento, como la del perfil; en un caballo nuevo, se guarda con él al tocar Guardar.
class HorseFormScreen extends ConsumerStatefulWidget {
  const HorseFormScreen({super.key, this.id});

  // Sin id, un caballo nuevo.
  final String? id;

  @override
  ConsumerState<HorseFormScreen> createState() => _HorseFormScreenState();
}

class _HorseFormScreenState extends ConsumerState<HorseFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _registration = TextEditingController();
  final _sire = TextEditingController();
  final _dame = TextEditingController();
  final _weight = TextEditingController();
  final _height = TextEditingController();
  HorseGender _gender = HorseGender.unassigned;
  late UnassignedCoat _coat;
  // El color tal como está en la base: si no se toca el pelaje, no se reescribe (el `''` y el `Unknown`, 360, 4.4).
  String? _originalColor;
  bool _coatTouched = false;
  DateTime? _dob;
  // La foto que tenía al abrir (la lista `media` de la base); solo se muestra. La que vale es la del caballo en vivo
  // (`_currentMedia`): al terminar de subir una foto nueva, la cola la suelta y el caballo ya trae la nueva. Con la copia
  // de la apertura, la edición volvía a la foto vieja (Luis, 9-Dic, en el iPhone).
  String? _media;
  bool _moreData = false;
  bool _loaded = false;
  bool _busy = false;
  bool _nameTaken = false;
  // La foto elegida para un caballo nuevo, y su copia temporal para verla, hasta Guardar.
  Uint8List? _newPhoto;
  String _newPhotoPreview = '';

  bool get _editing => widget.id != null;

  @override
  void initState() {
    super.initState();
    // Nuevo: el pelaje viene de la preferencia del cronómetro, como la 2.3.1.
    _coat = ref.read(chronometerPreferencesProvider).unassignedHorseColor;
    // El aviso suave del nombre repetido, mientras se escribe.
    _name.addListener(() => _checkName(_name.text));
    if (_editing) {
      _load();
    } else {
      _loaded = true;
    }
  }

  Future<void> _load() async {
    final row = await ref.read(horsesRepositoryProvider).horseRow(widget.id!);
    if (!mounted) return;
    if (row != null) {
      _name.text = row.name;
      _registration.text = row.registrationNumber ?? '';
      _sire.text = row.sire ?? '';
      _dame.text = row.dame ?? '';
      _weight.text = _numberText(row.weight);
      _height.text = _numberText(row.height);
      _gender = HorseGender.parse(row.gender);
      _coat = coatOf(row.color);
      _originalColor = row.color;
      _dob = DateTime.tryParse(row.dob ?? '');
      _media = row.media;
      _moreData = row.weight != null || row.height != null;
    }
    setState(() => _loaded = true);
  }

  static String _numberText(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble() ? value.toInt().toString() : value.toString();
  }

  @override
  void dispose() {
    for (final controller in [_name, _registration, _sire, _dame, _weight, _height]) {
      controller.dispose();
    }
    super.dispose();
  }

  static double? _parse(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

  String? _validateNumber(String? text, double max, String message) {
    final value = (text ?? '').trim();
    if (value.isEmpty) return null;
    final number = _parse(value);
    return number == null || number < 0 || number > max ? message : null;
  }

  Future<void> _checkName(String text) async {
    final taken = text.trim().length >= 2 && await ref.read(horsesActionsProvider).nameTaken(text, exceptId: widget.id);
    if (mounted && taken != _nameTaken) setState(() => _nameTaken = taken);
  }

  Future<void> _photo() async {
    final l10n = AppLocalizations.of(context);
    if (_editing) {
      await changePhoto(
        context,
        ref,
        purpose: FilePurpose.horse,
        target: widget.id!,
        title: l10n.horsePhoto,
        message: l10n.horsePhotoHint,
        shownHasPhoto: _shownPhoto().url.isNotEmpty,
        serverHasPhoto: profilePhotoUrl(_currentMedia(watch: false)).isNotEmpty,
      );
      return;
    }
    final picked = await choosePhoto(
      context,
      title: l10n.horsePhoto,
      message: l10n.horsePhotoHint,
      hasPhoto: _newPhoto != null,
    );
    if (picked == null || !mounted) return;
    final bytes = picked.bytes;
    var preview = '';
    if (bytes != null) {
      final file = File(
        '${(await getTemporaryDirectory()).path}/horse_new_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await file.writeAsBytes(bytes, flush: true);
      preview = Uri.file(file.path).toString();
    }
    if (!mounted) return;
    setState(() {
      _newPhoto = bytes;
      _newPhotoPreview = preview;
    });
  }

  // La foto que se ve: la nueva sin guardar, o la del caballo (la que espera en el teléfono manda).
  // La foto del caballo en vivo; mientras la base no contesta, la de la apertura.
  String? _currentMedia({bool watch = true}) {
    final provider = horseProvider(widget.id!);
    final live = watch ? ref.watch(provider) : ref.read(provider);
    return live.value?.horse.media ?? _media;
  }

  PhotoView _shownPhoto() => _editing
      ? watchPhoto(ref, purpose: FilePurpose.horse, target: widget.id!, serverUrl: profilePhotoUrl(_currentMedia()))
      : (url: _newPhotoPreview, status: AppPhotoStatus.none);

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    String? optional(TextEditingController controller) =>
        controller.text.trim().isEmpty ? null : controller.text.trim();
    final draft = HorseDraft(
      name: _name.text.trim(),
      gender: _gender.code,
      color: _coatTouched || !_editing ? _coat.code : _originalColor,
      registrationNumber: optional(_registration),
      sire: optional(_sire),
      dame: optional(_dame),
      dob: _dob == null ? null : isoDate(_dob!),
      weight: _parse(_weight.text),
      height: _parse(_height.text),
    );
    setState(() => _busy = true);
    final actions = ref.read(horsesActionsProvider);
    if (_editing) {
      await actions.update(widget.id!, draft);
      if (!mounted) return;
      showAppToast(context, l10n.horseSaved);
      Navigator.of(context).maybePop();
    } else {
      final id = await actions.create(draft);
      // La foto espera en la cola a que el caballo exista en la nube, y sube sola.
      final photo = _newPhoto;
      if (photo != null) {
        await queuePhoto(ref, purpose: FilePurpose.horse, target: id, bytes: photo, serverHasPhoto: false);
      }
      if (!mounted) return;
      showAppToast(context, l10n.horseCreated(draft.name));
      // El alta devuelve el id del caballo nuevo: Asignar (Trabajos) lo asigna de una vez (Luis, 8-Dic). Caballos lo ignora.
      Navigator.of(context).maybePop(id);
    }
  }

  Future<void> _pickGender() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showAppSheet<HorseGender>(
      context: context,
      builder: (sheetContext) => AppSheetBody(
        title: l10n.horseFieldGender,
        leading: const AppSheetIcon(Icons.wc_rounded),
        children: [
          AppMenuGroup(
            children: [
              for (final gender in HorseGender.values)
                AppMenuRow(
                  icon: Icons.circle_outlined,
                  glyph: HorseGenderIcon(gender),
                  label: genderLabel(l10n, gender),
                  trailing: gender == _gender ? Icon(Icons.check_rounded, color: context.colors.primary) : null,
                  onTap: () => Navigator.of(sheetContext).pop(gender),
                ),
            ],
          ),
        ],
      ),
    );
    if (picked != null) setState(() => _gender = picked);
  }

  Future<void> _pickCoat() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showAppSheet<UnassignedCoat>(
      context: context,
      builder: (sheetContext) => AppSheetBody(
        title: l10n.horseFieldCoat,
        message: l10n.horseCoatHint,
        leading: const AppSheetIcon(Icons.palette_outlined),
        children: [
          AppMenuGroup(
            children: [
              for (final coat in UnassignedCoat.values)
                AppMenuRow(
                  icon: Icons.circle,
                  glyph: AppSwatch(color: coatColor(coat), selected: coat == _coat),
                  label: coatLabel(l10n, coat),
                  trailing: coat == _coat ? Icon(Icons.check_rounded, color: context.colors.primary) : null,
                  onTap: () => Navigator.of(sheetContext).pop(coat),
                ),
            ],
          ),
        ],
      ),
    );
    if (picked != null) {
      setState(() {
        _coat = picked;
        _coatTouched = true;
      });
    }
  }

  // La fecha en hoja, con el calendario (toda selección va en hoja). Desde 1990: hay un caballo anterior al 2000 (360, 4.4).
  Future<void> _pickDob() async {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final picked = await showAppSheet<DateTime?>(
      context: context,
      builder: (sheetContext) => AppSheetBody(
        title: l10n.horseFieldBirth,
        leading: const AppSheetIcon(Icons.cake_outlined),
        footer: AppButton(
          label: l10n.horseClearDate,
          icon: Icons.event_busy_outlined,
          variant: AppButtonVariant.outline,
          // Un día imposible quiere decir «sin fecha».
          onPressed: () => Navigator.of(sheetContext).pop(DateTime(0)),
        ),
        children: [
          SizedBox(
            height: AppSize.datePickerHeight,
            child: CalendarDatePicker(
              initialDate: _dob ?? DateTime(now.year - 2, now.month, now.day),
              firstDate: DateTime(1990),
              lastDate: now,
              onDateChanged: (date) => Navigator.of(sheetContext).pop(date),
            ),
          ),
        ],
      ),
    );
    if (picked == null) return;
    setState(() => _dob = picked.year == 0 ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return AppFormPage(
      title: _editing ? l10n.horseEditTitle : l10n.horseNewTitle,
      subtitle: l10n.horseFormSubtitle,
      backLabel: l10n.back,
      onBack: () => Navigator.of(context).maybePop(),
      action: AppHelpButton(semanticLabel: l10n.help, onPressed: () => openHelp(context, HelpTopic.horse)),
      children: [
        if (!_loaded)
          const SizedBox.shrink()
        else
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // La foto del caballo arriba, como la del perfil (Luis, 8-Dic): la que ya tiene en el bucket, o sus iniciales
                // sobre el color del pelaje, que siguen al nombre y al pelaje mientras se escriben. Cambiarla llega con el
                // almacenamiento de archivos de Trabajos (doc 01, 8-Dic).
                Center(
                  child: ListenableBuilder(
                    listenable: _name,
                    builder: (context, _) {
                      final photo = _shownPhoto();
                      return AppPhotoStatusFrame(
                        size: AppSize.avatarProfile,
                        status: photo.status,
                        label: photo.status == AppPhotoStatus.uploading ? l10n.photoUploading : l10n.photoNotUploaded,
                        child: AppInitialsCircle(
                          initials: horseInitials(_name.text),
                          color: coatColor(_coat),
                          size: AppSize.avatarProfile,
                          photoUrl: photo.url,
                          onEdit: _photo,
                          editLabel: l10n.horsePhoto,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpace.l),
                AppTextField(
                  label: l10n.horseName,
                  controller: _name,
                  kind: AppFieldKind.name,
                  validator: (text) => (text ?? '').trim().length < 2 ? l10n.horseNameRequired : null,
                ),
                if (_nameTaken) ...[const SizedBox(height: AppSpace.s), AppMessage(text: l10n.horseNameTaken)],
                const SizedBox(height: AppSpace.l),
                AppMenuGroup(
                  children: [
                    AppMenuRow(
                      icon: Icons.wc_rounded,
                      glyph: HorseGenderIcon(_gender),
                      label: l10n.horseGender,
                      value: genderLabel(l10n, _gender),
                      onTap: _pickGender,
                    ),
                    AppMenuRow(
                      icon: Icons.palette_outlined,
                      glyph: AppSwatch(color: coatColor(_coat), size: AppSize.iconXl),
                      label: l10n.horseCoat,
                      value: coatLabel(l10n, _coat),
                      onTap: _pickCoat,
                    ),
                    AppMenuRow(
                      icon: Icons.cake_outlined,
                      label: l10n.horseBirth,
                      value: _dob == null ? l10n.horseOptional : shortDate(context, _dob!),
                      onTap: _pickDob,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.l),
                AppTextField(label: l10n.horseRegistration, controller: _registration),
                const SizedBox(height: AppSpace.m),
                AppTextField(label: l10n.horseSire, controller: _sire, kind: AppFieldKind.name),
                const SizedBox(height: AppSpace.m),
                AppTextField(label: l10n.horseDame, controller: _dame, kind: AppFieldKind.name),
                const SizedBox(height: AppSpace.l),
                AppMenuGroup(
                  children: [
                    AppMenuRow(
                      icon: Icons.straighten_rounded,
                      label: l10n.horseMoreData,
                      trailing: Icon(
                        _moreData ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                        color: colors.muted,
                      ),
                      onTap: () => setState(() => _moreData = !_moreData),
                    ),
                  ],
                ),
                AppCollapse(
                  visible: _moreData,
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpace.m),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: l10n.horseWeight,
                            controller: _weight,
                            kind: AppFieldKind.decimal,
                            validator: (text) => _validateNumber(text, 9999.99, l10n.horseWeightInvalid),
                          ),
                        ),
                        const SizedBox(width: AppSpace.m),
                        Expanded(
                          child: AppTextField(
                            label: l10n.horseHeight,
                            controller: _height,
                            kind: AppFieldKind.decimal,
                            textInputAction: TextInputAction.done,
                            validator: (text) => _validateNumber(text, 99.99, l10n.horseHeightInvalid),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: l10n.cancel,
                        icon: Icons.close_rounded,
                        variant: AppButtonVariant.outline,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    const SizedBox(width: AppSpace.m),
                    Expanded(
                      child: AppButton(
                        label: l10n.horseSave,
                        icon: Icons.check_rounded,
                        loading: _busy,
                        onPressed: _save,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
