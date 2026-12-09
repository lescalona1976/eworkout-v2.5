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
  const GestureStrip({super.key, required this.phase, required this.isFull, required this.autosave});

  final ChronometerPhase phase;
  final bool isFull;
  final bool autosave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final items = switch (phase) {
      ChronometerPhase.ready => [(ChronoGesture.tap, l10n.chronoGestureStart, l10n.chronoGestureTap)],
      ChronometerPhase.running => [
        if (!isFull) (ChronoGesture.tap, l10n.chronoGestureLap, l10n.chronoGestureTap),
        (
          ChronoGesture.swipeUp,
          autosave ? l10n.chronoGestureSave : l10n.chronoGestureStop,
          l10n.chronoGestureSwipeUp,
        ),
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
          children: [
            for (final (index, (gesture, label, hint)) in items.indexed) ...[
              if (index > 0) VerticalDivider(width: AppSize.hairline, thickness: AppSize.hairline, color: colors.line),
              Expanded(
                child: Semantics(
                  label: '$label, $hint',
                  excludeSemantics: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: AppSpace.s),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureIcon(gesture),
                        const SizedBox(width: AppSpace.s),
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: ChronoText.gesture.copyWith(color: colors.ink),
                              ),
                              Text(
                                hint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: ChronoText.gestureHint.copyWith(color: colors.muted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
