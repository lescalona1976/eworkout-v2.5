import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../design/tokens.dart';
import '../../../design/track_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../chronometer_controller.dart';

// La franja de las manitos (doc 01, 9-Dic; maqueta del cronómetro, entrega 2): qué hace cada gesto en este momento, como
// la barra de indicadores de la 2.3.1 y la franja de eAuction 2.0. Las manitos son las de la 2.3.1, de Hugeicons
// (`assets/icons/hugeicons/`, licencia MIT en esa carpeta). No hay botones de «Terminar»: los gestos se reconocen en
// toda la pantalla.

/// Un gesto del cronómetro.
enum ChronoGesture {
  tap('gesture_tap'),
  swipeUp('gesture_swipe_up'),
  swipeDown('gesture_swipe_down');

  const ChronoGesture(this._file);

  final String _file;

  String get asset => 'assets/icons/hugeicons/$_file.svg';
}

/// La manito de un gesto, del color que se pida (sin color, el principal).
class GestureIcon extends StatelessWidget {
  const GestureIcon(this.gesture, {super.key, this.size = AppSize.iconHero, this.color});

  final ChronoGesture gesture;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    gesture.asset,
    width: size,
    height: size,
    excludeFromSemantics: true,
    colorFilter: ColorFilter.mode(color ?? context.colors.primary, BlendMode.srcIn),
  );
}

class GestureStrip extends StatelessWidget {
  const GestureStrip({
    super.key,
    required this.phase,
    required this.isFull,
    required this.autosave,
    this.volumeKeys = false,
  });

  final ChronometerPhase phase;
  final bool isFull;
  final bool autosave;

  /// Con los botones de volumen encendidos, cada gesto dice también su botón (fase 3, propuesta B; Luis, 10-Dic).
  final bool volumeKeys;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    // Cada gesto con su botón de volumen: tocar es subir; deslizar, bajar.
    final items = switch (phase) {
      ChronometerPhase.ready => [(ChronoGesture.tap, l10n.chronoGestureStart, l10n.chronoGestureTap)],
      ChronometerPhase.running => [
        if (!isFull) (ChronoGesture.tap, l10n.chronoGestureLap, l10n.chronoGestureTap),
        (ChronoGesture.swipeUp, autosave ? l10n.chronoGestureSave : l10n.chronoGestureStop, l10n.chronoGestureSwipeUp),
      ],
      ChronometerPhase.stopped => [(ChronoGesture.swipeDown, l10n.chronoGestureSave, l10n.chronoGestureSwipeDown)],
      ChronometerPhase.finished => <(ChronoGesture, String, String)>[],
    };
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, (gesture, label, hint)) in items.indexed) ...[
              if (index > 0) VerticalDivider(width: AppSize.hairline, thickness: AppSize.hairline, color: colors.line),
              Expanded(
                child: _GestureCell(
                  gesture: gesture,
                  label: label,
                  hint: hint,
                  alone: items.length == 1,
                  volume: !volumeKeys
                      ? null
                      : gesture == ChronoGesture.tap
                      ? (Icons.volume_up_rounded, l10n.chronoGestureVolumeUp)
                      : (Icons.volume_down_rounded, l10n.chronoGestureVolumeDown),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Una celda de la franja (maqueta del volumen, entrega 1 corregida): el título arriba y, debajo, un renglón por manera de
// hacerlo, cada uno con su dibujo a la izquierda. Los dibujos van en una misma columna, y el título y los textos empiezan en
// la misma línea.
class _GestureCell extends StatelessWidget {
  const _GestureCell({
    required this.gesture,
    required this.label,
    required this.hint,
    required this.alone,
    this.volume,
  });

  final ChronoGesture gesture;
  final String label;
  final String hint;

  /// El único gesto: tiene todo el ancho, y sus dos maneras van en un renglón (maqueta del reloj, 13-Dic).
  final bool alone;
  final (IconData, String)? volume;

  static const _iconColumn = AppSize.iconXl;
  static const _gap = AppSpace.sm;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hintStyle = ChronoText.gestureHint.copyWith(color: colors.muted);
    Widget row(Widget icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: _iconColumn,
          height: _iconColumn,
          child: Center(child: icon),
        ),
        const SizedBox(width: _gap),
        Flexible(
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: hintStyle),
        ),
      ],
    );
    final volume = this.volume;
    final ways = [
      row(GestureIcon(gesture, size: _iconColumn), hint),
      if (volume != null) row(Icon(volume.$1, size: AppSize.iconSmall, color: colors.primary), volume.$2),
    ];
    return Semantics(
      label: [label, hint, ?volume?.$2].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: AppSpace.s),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: _iconColumn + _gap),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ChronoText.gesture.copyWith(color: colors.ink),
                ),
              ),
              const SizedBox(height: AppSpace.xxs),
              if (alone)
                Wrap(spacing: AppSpace.m, runSpacing: AppSpace.xxs, children: ways)
              else
                for (final (index, way) in ways.indexed) ...[if (index > 0) const SizedBox(height: AppSpace.xxs), way],
            ],
          ),
        ),
      ),
    );
  }
}
