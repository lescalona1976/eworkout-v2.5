import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/files/file_uploads.dart';
import '../../../core/platform/app_settings.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../design/widgets/app_spinner.dart';
import '../../../design/widgets/app_switch.dart';
import '../../../design/widgets/app_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../audio/voice_recorder.dart';
import '../../workouts/widgets/voice_note_recording.dart';
import '../chrono_services.dart';

// La nota de voz y el comentario del cronómetro (fase 4; maqueta del cronómetro, entrega 2, cuadros 6 y 7). Todavía no hay
// trabajo: lo grabado y lo escrito quedan con el cronómetro y van a cada trabajo de la sesión al guardar.

/// Lo grabado (su ruta) y si llegó al tope; la ruta es null si se descartó.
typedef ChronoNoteFinished = void Function(String? path, {required bool reachedLimit});

/// La nota de voz sin el reloj corriendo (cuadro 7): la hoja de grabar de la galería, sin el menú. Pide el micrófono y graba
/// al abrirse. Lo grabado llega por [onNote], que sigue vivo aunque la hoja se cierre (cerrarla también guarda).
Future<void> showChronoNoteSheet(
  BuildContext context, {
  required String subtitle,
  required ChronoNoteFinished onNote,
}) => showAppSheet<void>(
  context: context,
  builder: (_) => _NoteSheet(subtitle: subtitle, onNote: onNote),
);

enum _NoteStep { starting, recording, microphone, failed }

class _NoteSheet extends ConsumerStatefulWidget {
  const _NoteSheet({required this.subtitle, required this.onNote});

  final String subtitle;
  final ChronoNoteFinished onNote;

  @override
  ConsumerState<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends ConsumerState<_NoteSheet> {
  _NoteStep _step = _NoteStep.starting;
  VoiceRecorder? _recorder;
  String? _path;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final queue = ref.read(fileUploadsProvider);
    final recorder = ref.read(voiceRecorderProvider)();
    try {
      if (!await recorder.hasPermission()) {
        await releaseRecorder(recorder);
        if (mounted) setState(() => _step = _NoteStep.microphone);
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
        _step = _NoteStep.recording;
      });
    } catch (error) {
      debugPrint('chronoNote.start => $error');
      await releaseRecorder(recorder);
      if (mounted) setState(() => _step = _NoteStep.failed);
    }
  }

  void _finished(String? path, {required bool reachedLimit}) {
    widget.onNote(path, reachedLimit: reachedLimit);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (_step) {
      _NoteStep.recording => VoiceNoteRecording(
        recorder: _recorder!,
        path: _path!,
        subtitle: widget.subtitle,
        onFinished: _finished,
      ),
      _NoteStep.microphone => VoiceMicrophoneMissing(
        onOpenSettings: () {
          Navigator.of(context).pop();
          ref.read(appSettingsProvider)();
        },
      ),
      _NoteStep.failed => AppSheetBody(
        title: l10n.chronometerToolNote,
        leading: const AppSheetIcon(Icons.mic_none_rounded),
        children: [AppMessage(text: l10n.voiceStartFailed, kind: AppMessageKind.error)],
      ),
      _NoteStep.starting => AppSheetBody(
        title: l10n.chronometerToolNote,
        leading: const AppSheetIcon(Icons.mic_none_rounded),
        children: const [Center(child: AppSpinner())],
      ),
    };
  }
}

/// Lo que devuelve la hoja del comentario: el comentario nuevo, o null si se quitó.
typedef ChronoCommentChoice = ({ChronoComment? comment});

/// El comentario del trabajo (cuadro 6): la hoja de la ficha, con «Visible para todos». Devuelve null si se cerró sin tocar.
Future<ChronoCommentChoice?> showChronoCommentSheet(
  BuildContext context, {
  required String subtitle,
  ChronoComment? current,
}) => showAppSheet<ChronoCommentChoice>(
  context: context,
  builder: (_) => _CommentSheet(subtitle: subtitle, current: current),
);

class _CommentSheet extends StatefulWidget {
  const _CommentSheet({required this.subtitle, required this.current});

  final String subtitle;
  final ChronoComment? current;

  @override
  State<_CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<_CommentSheet> {
  late final _text = TextEditingController(text: widget.current?.text ?? '');
  late bool _visible = widget.current?.visible ?? false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    if (_text.text.trim().isEmpty) return;
    Navigator.of(context).pop((comment: ChronoComment(text: _text.text, visible: _visible)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return AppSheetBody(
      title: l10n.commentYours,
      message: l10n.chronoCommentWith(widget.subtitle),
      leading: const AppSheetIcon(Icons.chat_bubble_outline_rounded),
      children: [
        AppTextField(label: l10n.commentField, controller: _text, kind: AppFieldKind.multiline, autofocus: true),
        const SizedBox(height: AppSpace.s),
        AppSwitchRow(
          label: l10n.commentVisibleSwitch,
          value: _visible,
          onChanged: (value) => setState(() => _visible = value),
        ),
        Text(l10n.commentVisibleHint, style: AppText.small.copyWith(color: colors.muted)),
        const SizedBox(height: AppSpace.l),
        AppButton(label: l10n.chronoCommentSave, icon: Icons.check_rounded, onPressed: _save),
        if (widget.current != null) ...[
          const SizedBox(height: AppSpace.s),
          AppButton(
            label: l10n.chronoCommentRemove,
            icon: Icons.delete_outline_rounded,
            variant: AppButtonVariant.dangerOutline,
            onPressed: () => Navigator.of(context).pop((comment: null)),
          ),
        ],
      ],
    );
  }
}

/// «Archivo grande» (maqueta del cronómetro, entrega 2; como eAuction `confirmBigUpload`): el video pasa de 25 MB y no hay
/// Wi-Fi. True: subir con datos móviles. «Dejar sin subir» no lo pierde: queda con el trabajo y sube solo con Wi-Fi.
Future<bool> confirmChronoBigUpload(BuildContext context, int size) async {
  final l10n = AppLocalizations.of(context);
  final decimal = Localizations.localeOf(context).languageCode == 'es' ? ',' : '.';
  final answer = await showAppSheet<bool>(
    context: context,
    builder: (sheet) => AppSheetBody(
      title: l10n.chronoBigFileTitle,
      // Con la línea que dice dónde cambiarlo, para no preguntar cada vez.
      message: '${l10n.chronoBigFileBody(fileSizeLabel(size, decimalSeparator: decimal))}\n\n${l10n.chronoBigFileHint}',
      leading: const AppSheetIcon(Icons.insert_drive_file_outlined),
      children: [
        AppButton(
          label: l10n.chronoBigFileUpload,
          icon: Icons.cloud_upload_outlined,
          onPressed: () => Navigator.of(sheet).pop(true),
        ),
        const SizedBox(height: AppSpace.s),
        AppButton(
          label: l10n.chronoBigFileLater,
          icon: Icons.close_rounded,
          variant: AppButtonVariant.outline,
          onPressed: () => Navigator.of(sheet).pop(false),
        ),
      ],
    ),
  );
  return answer == true;
}

/// El tamaño para leer: en MB hasta 1 GB, luego en GB con un decimal (eAuction `fileSizeLabel`).
String fileSizeLabel(int bytes, {required String decimalSeparator}) {
  final mb = bytes / (1024 * 1024);
  if (mb < 1024) return '${mb.round()} MB';
  return '${(mb / 1024).toStringAsFixed(1).replaceAll('.', decimalSeparator)} GB';
}
