import 'package:flutter/material.dart';

import '../tokens.dart';

// La grabación de una nota de voz, de eAuction 2.0 (`voice_widgets.dart`): el círculo rojo que late y el nivel de la voz.

// El círculo rojo que late mientras graba; tocarlo termina. Sin animación si el teléfono pide menos movimiento.
class AppRecordPulse extends StatefulWidget {
  const AppRecordPulse({super.key, required this.semanticLabel, required this.onPressed});

  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  State<AppRecordPulse> createState() => _AppRecordPulseState();
}

class _AppRecordPulseState extends State<AppRecordPulse> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: AppDuration.recordPulse);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _pulse.stop() : _pulse.repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.semanticLabel,
    child: GestureDetector(
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) => Container(
          width: AppSize.recordPulse,
          height: AppSize.recordPulse,
          decoration: BoxDecoration(
            color: AppPalette.record,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color.lerp(AppPalette.recordGlow, AppPalette.record.withAlpha(0), _pulse.value)!,
                spreadRadius: AppSize.recordPulseSpread * _pulse.value,
              ),
            ],
          ),
          child: child,
        ),
        child: const Icon(Icons.stop_rounded, size: AppSize.iconJumbo, color: AppPalette.white),
      ),
    ),
  );
}

// El nivel de la voz: barras de 0 a 1, la más nueva a la derecha.
class AppLevelMeter extends StatelessWidget {
  const AppLevelMeter({super.key, required this.levels, this.bars = 24});

  final List<double> levels;
  final int bars;

  @override
  Widget build(BuildContext context) {
    final shown = [...List.filled(bars, 0.0), ...levels].sublist(levels.length);
    return ExcludeSemantics(
      child: SizedBox(
        height: AppSize.levelMeter,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final level in shown)
              Container(
                width: AppSize.levelBar,
                height: AppSize.levelBar + (AppSize.levelMeter - AppSize.levelBar) * level.clamp(0.0, 1.0),
                margin: const EdgeInsets.symmetric(horizontal: AppSize.levelGap),
                decoration: BoxDecoration(
                  color: AppPalette.record.withAlpha(level > 0 ? 220 : 70),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
