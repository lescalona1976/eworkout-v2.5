import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_spinner.dart';

// La fila de un audio, de eAuction 2.0 (`voice_widgets.dart`, la de las notas de voz): reproducir, el nombre con su tiempo,
// la barra de avance mientras suena, el sello y el texto, y las acciones a la derecha. La que suena va con el borde dorado.
class AppAudioRow extends StatelessWidget {
  const AppAudioRow({
    super.key,
    required this.title,
    required this.time,
    required this.playLabel,
    this.playing = false,
    this.current = false,
    this.loading = false,
    this.progress,
    this.onPlay,
    this.status,
    this.detail,
    this.actions = const [],
  });

  final String title;
  final String time;
  final String playLabel;
  final bool playing;
  // La que suena o sonó la última: lleva el borde y la barra.
  final bool current;
  // La ruedita en el botón: sube o carga su duración.
  final bool loading;
  // De 0 a 1, solo en la actual.
  final double? progress;
  // Null: no se puede reproducir (el botón queda gris).
  final VoidCallback? onPlay;
  final Widget? status;
  final String? detail;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.ms),
      decoration: BoxDecoration(
        color: current ? colors.primaryContainer : colors.surfaceLow,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: current ? colors.primary : colors.surfaceLow, width: AppSize.borderWidth),
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            enabled: onPlay != null,
            label: playLabel,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: loading ? null : onPlay,
              child: Container(
                width: AppSize.playSmall,
                height: AppSize.playSmall,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: loading || onPlay == null ? colors.line : colors.primary,
                  shape: BoxShape.circle,
                ),
                child: loading
                    ? const AppSpinner()
                    : Icon(
                        playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: colors.onPrimary,
                        size: AppSize.iconXl,
                      ),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      title,
                      style: AppText.body.copyWith(color: colors.ink, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: AppSpace.s),
                    Flexible(
                      child: Text(
                        time,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.label.copyWith(color: colors.muted, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
                if (progress != null) ...[
                  const SizedBox(height: AppSpace.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: SizedBox(
                      height: AppSize.levelBar,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ColoredBox(color: colors.line),
                          FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: progress!.clamp(0.0, 1.0),
                            child: ColoredBox(color: colors.primary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (status != null) ...[const SizedBox(height: AppSpace.xs), status!],
                if (detail != null && detail!.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    detail!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.small.copyWith(color: colors.muted),
                  ),
                ],
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}
