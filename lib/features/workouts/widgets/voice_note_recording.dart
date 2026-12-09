import 'dart:async';

import 'package:flutter/material.dart';

import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_record.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../audio/voice_recorder.dart';

// La hoja «Agregar» mientras graba una nota de voz (maqueta de archivos, cuadro 6), la de eAuction 2.0
// (`voice_notes_sheet.dart`): el botón rojo que late, el tiempo con su tope, el nivel de la voz, «Descartar» y «Listo».
// Lo grabado nunca se pierde: tocar el botón, «Listo», cerrar la hoja, una llamada o salir de la app lo guardan.
class VoiceNoteRecording extends StatefulWidget {
  const VoiceNoteRecording({
    super.key,
    required this.recorder,
    required this.path,
    required this.subtitle,
    required this.onFinished,
  });

  // Ya grabando: la hoja pidió el permiso y la arrancó.
  final VoiceRecorder recorder;
  final String path;
  final String subtitle;
  // La ruta de lo grabado, o null si se descartó; y si llegó al tope.
  final void Function(String? path, {required bool reachedLimit}) onFinished;

  @override
  State<VoiceNoteRecording> createState() => _VoiceNoteRecordingState();
}

class _VoiceNoteRecordingState extends State<VoiceNoteRecording> with WidgetsBindingObserver {
  // `tick` cuenta también los tics que llegaron tarde: el reloj no se atrasa.
  static const _tick = Duration(milliseconds: 200);

  Duration _elapsed = Duration.zero;
  List<double> _levels = const [];
  Timer? _ticker;
  StreamSubscription<double>? _levelsSub;
  StreamSubscription<void>? _interruptionsSub;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = Timer.periodic(_tick, (timer) {
      final elapsed = _tick * timer.tick;
      if (mounted) setState(() => _elapsed = elapsed);
      if (elapsed >= AppDuration.voiceNoteMax) _finish(reachedLimit: true);
    });
    _levelsSub = widget.recorder.levels().listen((level) {
      if (!mounted) return;
      final kept = _levels.length >= 24 ? _levels.sublist(_levels.length - 23) : _levels;
      setState(() => _levels = [...kept, level]);
    });
    // Una llamada u otra app que toma el audio: se guarda lo grabado hasta ahí.
    _interruptionsSub = widget.recorder.interruptions().listen((_) => _finish());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Cerrar la hoja mientras graba guarda lo grabado, como «Listo».
    _finish();
    super.dispose();
  }

  // La app pasa a segundo plano mientras graba: se guarda lo grabado hasta ahí (eAuction, 360 del 11-Nov).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) _finish();
  }

  Future<void> _finish({bool discard = false, bool reachedLimit = false}) async {
    if (_finished) return;
    _finished = true;
    _ticker?.cancel();
    unawaited(_levelsSub?.cancel());
    unawaited(_interruptionsSub?.cancel());
    final recorder = widget.recorder;
    String? saved;
    try {
      if (discard) {
        await recorder.cancel();
      } else {
        saved = await recorder.stop() ?? widget.path;
      }
    } catch (error) {
      debugPrint('VoiceNoteRecording.finish => $error');
      // Lo que alcanzó a escribirse se guarda igual.
      if (!discard) saved = widget.path;
    } finally {
      await releaseRecorder(recorder);
    }
    widget.onFinished(saved, reachedLimit: reachedLimit);
  }

  static String _clock(Duration duration) {
    final seconds = duration.inSeconds;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return AppSheetBody(
      title: l10n.voiceRecording,
      message: widget.subtitle,
      leading: const AppSheetIcon(Icons.mic_rounded, destructive: true),
      footer: Row(
        children: [
          Expanded(
            child: AppButton(
              label: l10n.voiceDiscard,
              icon: Icons.close_rounded,
              variant: AppButtonVariant.outline,
              onPressed: () => _finish(discard: true),
            ),
          ),
          const SizedBox(width: AppSpace.m),
          Expanded(
            child: AppButton(label: l10n.voiceDone, icon: Icons.check_rounded, onPressed: _finish),
          ),
        ],
      ),
      children: [
        const SizedBox(height: AppSpace.s),
        Center(
          child: AppRecordPulse(semanticLabel: l10n.voiceStop, onPressed: _finish),
        ),
        const SizedBox(height: AppSpace.l),
        Center(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: _clock(_elapsed)),
                TextSpan(
                  text: '  ${l10n.voiceOfMax(_clock(AppDuration.voiceNoteMax))}',
                  style: AppText.small.copyWith(color: colors.muted),
                ),
              ],
            ),
            style: AppText.headline.copyWith(color: colors.ink, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
        const SizedBox(height: AppSpace.s),
        Center(child: AppLevelMeter(levels: _levels)),
        const SizedBox(height: AppSpace.m),
        AppMessage(text: l10n.voiceRecordingHint),
      ],
    );
  }
}

// La misma hoja cuando falta el permiso del micrófono: llevar a los ajustes del teléfono, como eAuction.
class VoiceMicrophoneMissing extends StatelessWidget {
  const VoiceMicrophoneMissing({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppSheetBody(
      title: l10n.voiceMicTitle,
      message: l10n.voiceMicHint,
      leading: const AppSheetIcon(Icons.mic_off_outlined, destructive: true),
      children: [
        AppButton(label: l10n.voiceOpenSettings, icon: Icons.settings_outlined, onPressed: onOpenSettings),
        const SizedBox(height: AppSpace.s),
        AppButton(
          label: l10n.cancel,
          icon: Icons.close_rounded,
          variant: AppButtonVariant.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
