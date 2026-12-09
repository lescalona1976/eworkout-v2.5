import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/files/file_uploads.dart';
import '../../core/platform/app_settings.dart';
import '../../core/session/session_controller.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_menu.dart';
import '../../design/widgets/app_message.dart';
import '../../design/widgets/app_segmented.dart';
import '../../design/widgets/app_sheet.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../audio/voice_recorder.dart';
import '../horses/horse_labels.dart';
import 'widgets/voice_note_recording.dart';
import 'workout_labels.dart';
import 'workout_models.dart';

// La galería del trabajo: agregar y quitar (maqueta de Trabajos del 8-Dic, cuadros 2 y 5; maqueta de fotos y archivos del 9-Dic,
// cuadro 7). Local primero: lo elegido se copia al teléfono, se ve al instante y sube solo por la cola de archivos.

enum GallerySource { photo, video, phone }

// Lo que se puede subir y su tope (04 §4.6; 360_ARCHIVOS, P6 y P7). El tipo sale de los bytes, nunca del nombre.
// El tipo que el API firma para el m4a que graba `record` (eAuction).
const voiceNoteContentType = 'audio/mp4';

abstract final class GalleryLimits {
  static const photoBytes = 25 * 1024 * 1024;
  static const videoBytes = 500 * 1024 * 1024;
  // Las fotos de la galería: JPEG con 4096 px de lado y calidad 90 (eAuction). El selector convierte HEIC a JPEG.
  static const photoPixels = 4096.0;
  static const photoQuality = 90;
}

// El tipo de un archivo por sus primeros bytes: JPEG, PNG, WEBP, MP4 o MOV. Null si no es foto ni video que el API acepte.
({String contentType, String extension})? sniffMedia(List<int> head) {
  bool at(int offset, List<int> bytes) {
    if (head.length < offset + bytes.length) return false;
    for (var i = 0; i < bytes.length; i++) {
      if (head[offset + i] != bytes[i]) return false;
    }
    return true;
  }

  if (at(0, const [0xFF, 0xD8, 0xFF])) return (contentType: 'image/jpeg', extension: 'jpg');
  if (at(0, const [0x89, 0x50, 0x4E, 0x47])) return (contentType: 'image/png', extension: 'png');
  if (at(0, 'RIFF'.codeUnits) && at(8, 'WEBP'.codeUnits)) return (contentType: 'image/webp', extension: 'webp');
  if (at(4, 'ftyp'.codeUnits)) {
    // Los «ftyp» de HEIC son fotos que el API no acepta.
    for (final brand in const ['heic', 'heix', 'mif1', 'msf1']) {
      if (at(8, brand.codeUnits)) return null;
    }
    if (at(8, 'qt  '.codeUnits)) return (contentType: 'video/quicktime', extension: 'mov');
    return (contentType: 'video/mp4', extension: 'mp4');
  }
  return null;
}

// La hoja «Agregar» (cuadro 5): tomar foto, grabar video, grabar una nota de voz o elegir del teléfono, y quién lo ve con
// «Equipo» marcado (N4). «Privado» no se ofrece mientras el bucket sea público y conviva la 2.3.1 (doc 01, 8-Dic; P12).
// La nota de voz se graba en la misma hoja (cuadro 6) y se entrega con [onVoiceNote], que sigue vivo aunque la hoja se cierre.
Future<({GallerySource source, MediaAudience audience})?> showAddToGallerySheet(
  BuildContext context, {
  required String subtitle,
  required VoiceNoteSaved onVoiceNote,
}) => showAppSheet<({GallerySource source, MediaAudience audience})>(
  context: context,
  builder: (_) => _AddSheet(subtitle: subtitle, onVoiceNote: onVoiceNote),
);

// Lo grabado (su ruta), quién lo ve y si llegó al tope; null si se descartó.
typedef VoiceNoteSaved = void Function(String? path, MediaAudience audience, {required bool reachedLimit});

enum _AddStep { menu, recording, microphone }

class _AddSheet extends ConsumerStatefulWidget {
  const _AddSheet({required this.subtitle, required this.onVoiceNote});

  final String subtitle;
  final VoiceNoteSaved onVoiceNote;

  @override
  ConsumerState<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends ConsumerState<_AddSheet> {
  MediaAudience _audience = MediaAudience.team;
  _AddStep _step = _AddStep.menu;
  bool _starting = false;
  String? _notice;
  VoiceRecorder? _recorder;
  String? _path;

  // Pide el micrófono y arranca. Sin permiso, la hoja lleva a los ajustes; si no arranca, lo dice aquí mismo.
  Future<void> _startVoice() async {
    if (_starting) return;
    setState(() {
      _starting = true;
      _notice = null;
    });
    final failed = AppLocalizations.of(context).voiceStartFailed;
    final queue = ref.read(fileUploadsProvider);
    final recorder = ref.read(voiceRecorderProvider)();
    try {
      if (!await recorder.hasPermission()) {
        await releaseRecorder(recorder);
        if (mounted) setState(() => _step = _AddStep.microphone);
        return;
      }
      final path = await queue.newRecordingPath();
      await recorder.start(path);
      if (!mounted) {
        await recorder.cancel();
        await releaseRecorder(recorder);
        return;
      }
      setState(() {
        _recorder = recorder;
        _path = path;
        _step = _AddStep.recording;
      });
    } catch (error) {
      debugPrint('addToGallery.voice => $error');
      await releaseRecorder(recorder);
      if (mounted) setState(() => _notice = failed);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  void _voiceFinished(String? path, {required bool reachedLimit}) {
    widget.onVoiceNote(path, _audience, reachedLimit: reachedLimit);
    // Si la hoja ya se cerró (tocar fuera, salir), no hay nada que cerrar.
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    switch (_step) {
      case _AddStep.recording:
        return VoiceNoteRecording(
          recorder: _recorder!,
          path: _path!,
          subtitle: widget.subtitle,
          onFinished: _voiceFinished,
        );
      case _AddStep.microphone:
        return VoiceMicrophoneMissing(
          onOpenSettings: () {
            Navigator.of(context).pop();
            ref.read(appSettingsProvider)();
          },
        );
      case _AddStep.menu:
        break;
    }
    void pick(GallerySource source) => Navigator.of(context).pop((source: source, audience: _audience));
    return AppSheetBody(
      title: l10n.galleryAddTitle,
      leading: const AppSheetIcon(Icons.add_rounded),
      message: l10n.galleryAddHint,
      children: [
        if (_notice case final notice?) ...[
          AppMessage(text: notice, kind: AppMessageKind.error),
          const SizedBox(height: AppSpace.m),
        ],
        AppMenuGroup(
          children: [
            AppMenuRow(
              icon: Icons.photo_camera_outlined,
              label: l10n.galleryTakePhoto,
              onTap: () => pick(GallerySource.photo),
            ),
            AppMenuRow(
              icon: Icons.videocam_outlined,
              label: l10n.galleryRecordVideo,
              onTap: () => pick(GallerySource.video),
            ),
            AppMenuRow(icon: Icons.mic_none_rounded, label: l10n.galleryRecordVoice, onTap: _startVoice),
            AppMenuRow(
              icon: Icons.photo_library_outlined,
              label: l10n.galleryFromPhone,
              onTap: () => pick(GallerySource.phone),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.l),
        Text(l10n.galleryWhoSees, style: AppText.overline.copyWith(color: context.colors.muted)),
        const SizedBox(height: AppSpace.s),
        AppSegmented<MediaAudience>(
          options: [
            for (final audience in const [MediaAudience.public, MediaAudience.team])
              (audience, audienceIcon(audience), audienceLabel(l10n, audience)),
          ],
          value: _audience,
          onChanged: (value) => setState(() => _audience = value),
        ),
        const SizedBox(height: AppSpace.s),
        AppMessage(text: l10n.galleryAudienceHint),
      ],
    );
  }
}

// Abre «Agregar», toma o elige y deja cada archivo en la cola. Lo que no es foto ni video, o pasa del tope, no entra y se dice.
Future<void> addToGallery(BuildContext context, WidgetRef ref, WorkoutItem item) async {
  final l10n = AppLocalizations.of(context);
  final idUser = ref.read(sessionProvider).user?.id;
  if (idUser == null || !item.canAddFiles) return;
  // Mientras elige, puede salir de la pantalla: la cola y su motor se toman antes.
  final queue = ref.read(fileUploadsProvider);
  final controller = ref.read(fileUploadControllerProvider.notifier);
  final subtitle = item.horseless ? l10n.workoutNoHorse : horseName(l10n, item.horseName);
  // La nota de voz llega cuando termina de grabar, aunque la hoja ya se haya cerrado: se mueve a la cola y sube sola.
  Future<void> voiceNote(String? path, MediaAudience audience, {required bool reachedLimit}) async {
    if (path == null) {
      if (context.mounted) showAppToast(context, l10n.voiceDiscarded, icon: Icons.delete_outline_rounded);
      return;
    }
    try {
      final file = File(path);
      if (!await file.exists() || await file.length() == 0) return;
      await queue.addFile(
        idUser: idUser,
        idWorkout: item.id,
        source: file,
        contentType: voiceNoteContentType,
        extension: 'm4a',
        audience: audience.name,
        // Grabada desde la galería, el trabajo ya pasó. La del cronómetro, mientras corre, será `during`.
        moment: 'after',
        move: true,
      );
      controller.kick();
      if (context.mounted) {
        showAppToast(
          context,
          reachedLimit ? l10n.voiceLimitReached : l10n.voiceSaved,
          icon: Icons.check_circle_outline_rounded,
          long: reachedLimit,
        );
      }
    } catch (error) {
      debugPrint('addToGallery.voiceNote => $error');
    }
  }

  final choice = await showAddToGallerySheet(
    context,
    subtitle: subtitle,
    onVoiceNote: (path, audience, {required reachedLimit}) =>
        unawaited(voiceNote(path, audience, reachedLimit: reachedLimit)),
  );
  if (choice == null) return;
  final picker = ImagePicker();
  final picked = switch (choice.source) {
    GallerySource.photo => [
      ?await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: GalleryLimits.photoPixels,
        imageQuality: GalleryLimits.photoQuality,
      ),
    ],
    GallerySource.video => [?await picker.pickVideo(source: ImageSource.camera)],
    GallerySource.phone => await picker.pickMultipleMedia(
      maxWidth: GalleryLimits.photoPixels,
      imageQuality: GalleryLimits.photoQuality,
    ),
  };
  if (picked.isEmpty) return;
  var added = 0;
  var rejected = 0;
  for (final file in picked) {
    try {
      final source = File(file.path);
      final head = await source.openRead(0, 16).fold<List<int>>([], (all, chunk) => all..addAll(chunk));
      final kind = sniffMedia(head);
      final size = await source.length();
      final limit = kind?.contentType.startsWith('video/') ?? false
          ? GalleryLimits.videoBytes
          : GalleryLimits.photoBytes;
      if (kind == null || size > limit) {
        rejected++;
        continue;
      }
      await queue.addFile(
        idUser: idUser,
        idWorkout: item.id,
        source: source,
        contentType: kind.contentType,
        extension: kind.extension,
        audience: choice.audience.name,
      );
      added++;
    } catch (error) {
      debugPrint('addToGallery => $error');
      rejected++;
    }
  }
  controller.kick();
  if (!context.mounted) return;
  // Un aviso tapa al anterior: si algo no entró, ese es el que se lee.
  if (rejected > 0) {
    showAppToast(context, l10n.galleryRejected(rejected), icon: Icons.error_outline_rounded, long: true);
  } else if (added > 0) {
    showAppToast(context, l10n.galleryAdded(added), icon: Icons.check_circle_outline_rounded);
  }
}

// Quitar un archivo, con su hoja de confirmar: lo que espera se olvida; lo que está en la nube se quita al subir.
Future<void> removeFromGallery(
  BuildContext context,
  WidgetRef ref,
  WorkoutItem item, {
  WorkoutMedia? file,
  PendingFile? pending,
}) async {
  final l10n = AppLocalizations.of(context);
  final idUser = ref.read(sessionProvider).user?.id;
  if (idUser == null) return;
  final confirmed = await showAppConfirmSheet(
    context: context,
    title: l10n.galleryDeleteTitle,
    message: l10n.galleryDeleteBody,
    icon: Icons.delete_outline_rounded,
    confirmLabel: l10n.galleryDelete,
    confirmIcon: Icons.delete_outline_rounded,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
  if (!confirmed || !context.mounted) return;
  // Al quitarlo, su cuadro desaparece y con él este `context` y este `ref`: se toma todo antes. Es local, el aviso va primero.
  final queue = ref.read(fileUploadsProvider);
  final controller = ref.read(fileUploadControllerProvider.notifier);
  showAppToast(context, l10n.galleryRemoved, icon: Icons.delete_outline_rounded);
  await queue.removeWorkoutFile(idUser: idUser, idWorkout: item.id, pendingId: pending?.id, ref: file?.ref);
  controller.kick();
}
