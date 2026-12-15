import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/tokens.dart';
import '../../../design/track_tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_initials_circle.dart';
import '../../../design/widgets/app_pick_group.dart';
import '../../../design/widgets/app_swatch.dart';
import '../../../design/widgets/app_text_fit.dart';
import '../../../design/widgets/app_text_field.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../../chronometer/chrono_weather.dart';
import '../../horses/horse_labels.dart';
import '../../horses/horse_models.dart';
import '../../more/chronometer_preferences.dart';
import '../workout_labels.dart';
import '../workout_models.dart';
import '../workouts_providers.dart';
import 'workout_sheets.dart';

// La pestaña Datos (maqueta 2.1, cuadros 6, 7 y 13), la de eAuction 2.0 (`workout_screen.dart`, `_dataTab`): el clima de solo
// lectura; el caballo y lo que se elige, en hojas, que se guarda al elegir; el equipo, que se guarda al salir del campo; los comentarios, uno
// por persona; y Eliminar al final. Quien no puede editar (el Guest, el Trainer en uno ajeno, el bloqueado) lo ve todo sin
// cambiarlo.
class WorkoutDataTab extends ConsumerStatefulWidget {
  const WorkoutDataTab({super.key, required this.item, required this.onDeleted});

  final WorkoutItem item;
  final VoidCallback onDeleted;

  @override
  ConsumerState<WorkoutDataTab> createState() => _WorkoutDataTabState();
}

class _WorkoutDataTabState extends ConsumerState<WorkoutDataTab> {
  late final _trainer = TextEditingController(text: widget.item.workout.trainer);
  late final _jockey = TextEditingController(text: widget.item.workout.jockey);
  late final _racecourse = TextEditingController(text: widget.item.workout.racecourse);

  @override
  void didUpdateWidget(WorkoutDataTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Llegó otra versión (la bajada, otro teléfono): los campos que no estoy editando la toman.
    void sync(TextEditingController controller, String value) {
      if (controller.text != value && !FocusScope.of(context).hasFocus) controller.text = value;
    }

    sync(_trainer, widget.item.workout.trainer);
    sync(_jockey, widget.item.workout.jockey);
    sync(_racecourse, widget.item.workout.racecourse);
  }

  @override
  void dispose() {
    _trainer.dispose();
    _jockey.dispose();
    _racecourse.dispose();
    super.dispose();
  }

  Future<void> _save(Map<String, Object?> changes) async {
    final l10n = AppLocalizations.of(context);
    await ref.read(workoutsActionsProvider).updateFields(widget.item.id, changes);
    if (mounted) showAppToast(context, l10n.workoutSaved);
  }

  Future<void> _saveText(String field, TextEditingController controller, String current) async {
    final value = controller.text.trim();
    if (value == current.trim()) return;
    await _save({field: value});
  }

  Future<void> _pick(String field, String title, IconData icon, List<(String, String)> options, String current) async {
    final picked = await showWorkoutOptionSheet(context, title: title, icon: icon, options: options, current: current);
    if (picked != null && picked != current) await _save({field: picked});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final item = widget.item;
    final workout = item.workout;
    final editable = item.canEdit;
    final prefs = ref.watch(chronometerPreferencesProvider);
    final color = workoutColor(workout.customColor) ?? AppChronometerPalette.fromArgb(prefs.workoutColor);
    Widget field(String label, String name, TextEditingController controller, String current) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.m),
      child: Focus(
        onFocusChange: (focused) {
          if (!focused) _saveText(name, controller, current);
        },
        child: AppTextField(label: label, controller: controller, kind: AppFieldKind.name, enabled: editable),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.weatherTitle.toUpperCase(), style: AppText.label.copyWith(color: colors.muted)),
        const SizedBox(height: AppSpace.xs),
        WorkoutWeatherGrid(weather: item.weather, date: item.date),
        const SizedBox(height: AppSpace.l),
        AppPickGroup(
          children: [
            // El caballo, primero (Luis, 9-Dic; maqueta «Cambiar caballo», cuadros 1 y 6): quien edita lo cambia; sin caballo,
            // quien lo hizo lo asigna. Los demás lo ven sin flecha. La cabecera sigue llevando a la ficha.
            AppPickRow(
              label: l10n.workoutFieldHorse,
              value: item.horseless ? l10n.workoutNoHorse : horseName(l10n, item.horseName),
              leading: WorkoutHorseAvatar(item: item, size: AppSize.iconXl),
              onTap: item.canChangeHorse || item.canAssign ? () => showAssignHorseSheet(context, item) : null,
            ),
            AppPickRow(
              label: l10n.workoutFieldDistance,
              value: workoutStart(item),
              onTap: editable
                  ? () => _pick('distance', l10n.workoutFieldDistance, Icons.flag_outlined, [
                      for (final distance in WorkoutValues.distances) (distance, distanceShort(distance)),
                    ], workout.distance)
                  : null,
            ),
            AppPickRow(
              label: l10n.workoutFieldSurface,
              value: workout.surface,
              onTap: editable
                  ? () => _pick('surface', l10n.workoutFieldSurface, Icons.landscape_outlined, [
                      for (final surface in WorkoutValues.surfaces) (surface, surface),
                    ], workout.surface)
                  : null,
            ),
            AppPickRow(
              label: l10n.workoutFieldCondition,
              value: capitalized(workout.trackCondition),
              onTap: editable
                  ? () => _pick('trackCondition', l10n.workoutFieldCondition, Icons.water_drop_outlined, [
                      for (final condition in WorkoutValues.trackConditions) (condition, capitalized(condition)),
                    ], workout.trackCondition)
                  : null,
            ),
            AppPickRow(
              label: l10n.workoutFieldType,
              value: workout.workoutType,
              onTap: editable
                  ? () => _pick('workoutType', l10n.workoutFieldType, Icons.speed_rounded, [
                      for (final type in WorkoutValues.types) (type, type),
                    ], workout.workoutType)
                  : null,
            ),
            AppPickRow(
              label: l10n.workoutFieldColor,
              leading: AppSwatch(color: color, size: AppSize.iconM),
              onTap: editable
                  ? () async {
                      final picked = await showWorkoutColorSheet(context, current: color.toARGB32());
                      if (picked != null && picked != color.toARGB32()) await _save({'customColor': '$picked'});
                    }
                  : null,
            ),
          ],
        ),
        const SizedBox(height: AppSpace.m),
        field(l10n.workoutFieldTrainer, 'trainer', _trainer, workout.trainer),
        field(l10n.workoutFieldJockey, 'jockey', _jockey, workout.jockey),
        field(l10n.workoutFieldRacecourse, 'racecourse', _racecourse, workout.racecourse),
        const SizedBox(height: AppSpace.s),
        // Lo recibido por enlace: no comenta ni ve comentarios (reglas del 8-Dic).
        if (item.received == null) _Comments(item: item),
        if (item.canDelete) ...[
          const SizedBox(height: AppSpace.l),
          AppButton(
            label: l10n.workoutDelete,
            icon: Icons.delete_outline_rounded,
            variant: AppButtonVariant.dangerOutline,
            onPressed: () async {
              if (await showDeleteWorkoutSheet(context, ref, item)) widget.onDeleted();
            },
          ),
        ],
      ],
    );
  }
}

// El clima al tomarlo (cuadro 6), la cuadrícula de eAuction (`_WeatherGrid`): cada dato con su ícono y su color pastel. Los cuatro
// de la maqueta: temperatura con el cielo, humedad, viento y la hora. Se ve en °F y mph, como el renglón del cronómetro (doc 01,
// 9-Dic, «El clima, fase 2»); la base lo guarda en °C y km/h.
class WorkoutWeatherGrid extends StatelessWidget {
  const WorkoutWeatherGrid({super.key, required this.weather, required this.date});

  final WorkoutWeather? weather;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final data = weather;
    if (data == null) return Text(l10n.weatherNone, style: AppText.small.copyWith(color: colors.muted));
    final tones = WeatherPalette.of(context);
    String number(double? value) => value == null ? '—' : value.toStringAsFixed(0);
    final condition = (data.condition ?? '').isEmpty ? '' : ' · ${l10n.chronoWeatherCondition(data.condition!)}';
    final direction = (data.windDirection ?? '').isEmpty ? '' : ' ${l10n.chronoWindDirection(data.windDirection!)}';
    final cells = [
      (
        Icons.thermostat_rounded,
        tones.temperature,
        l10n.weatherTemperature,
        '${number(data.temperature == null ? null : fahrenheit(data.temperature!))} °F$condition',
      ),
      (Icons.water_drop_outlined, tones.humidity, l10n.weatherHumidity, '${number(data.humidity)} %'),
      (
        Icons.air_rounded,
        tones.wind,
        l10n.weatherWind,
        '${number(data.windSpeed == null ? null : milesPerHour(data.windSpeed!))} mph$direction',
      ),
      (Icons.schedule_rounded, tones.recorded, l10n.weatherTime, workoutTime(context, data.recordedAt ?? date)),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpace.m),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(color: colors.line),
      ),
      child: Wrap(
        runSpacing: AppSpace.m,
        children: [
          for (final (icon, tone, label, value) in cells)
            FractionallySizedBox(
              // De dos en dos; con la letra grande del teléfono, uno por renglón.
              widthFactor: hasLargeText(context) ? 1 : 0.5,
              child: Row(
                children: [
                  Container(
                    width: AppSize.weatherTile,
                    height: AppSize.weatherTile,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: tone.background, borderRadius: BorderRadius.circular(AppRadius.s)),
                    child: Icon(icon, size: AppSize.iconL, color: tone.icon),
                  ),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppWordText(label, style: AppText.label.copyWith(color: colors.muted)),
                        AppWordText(
                          value,
                          style: AppText.small.copyWith(color: colors.ink, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// Los comentarios (cuadro 7): el mío primero, con «Solo yo» o «Visible»; los visibles de los demás. El privado ajeno no llega.
class _Comments extends ConsumerWidget {
  const _Comments({required this.item});

  final WorkoutItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final comments = ref.watch(workoutCommentsProvider(item.id)).value ?? const <WorkoutComment>[];
    final mine = comments.where((comment) => comment.mine).firstOrNull;
    final others = comments.where((comment) => !comment.mine).toList();
    // El creador escribe el suyo con permiso de editar; los demás, si pueden comentar (el bloqueado no).
    final canWrite = item.mine ? item.canEdit : item.canComment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.commentsTitle.toUpperCase(), style: AppText.label.copyWith(color: colors.muted)),
        const SizedBox(height: AppSpace.s),
        if (mine != null)
          _CommentCard(
            comment: mine,
            title: l10n.commentYours,
            onTap: canWrite ? () => showCommentSheet(context, ref, item, mine) : null,
          )
        else if (canWrite)
          AppButton(
            label: l10n.commentAdd,
            icon: Icons.add_comment_outlined,
            variant: AppButtonVariant.outline,
            onPressed: () => showCommentSheet(context, ref, item, null),
          ),
        for (final comment in others) ...[
          const SizedBox(height: AppSpace.s),
          _CommentCard(comment: comment, title: comment.name),
        ],
      ],
    );
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({required this.comment, required this.title, this.onTap});

  final WorkoutComment comment;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final tag = comment.visible ? l10n.commentVisible : l10n.commentOnlyMe;
    final tagColor = comment.visible ? colors.primary : colors.error;
    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.tile),
        side: BorderSide(color: colors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.tile),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppInitialsCircle(
                    initials: horseInitials(comment.name.isEmpty ? '?' : comment.name),
                    color: colors.primary,
                    size: AppSize.iconXl,
                  ),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    child: Text(title, style: AppText.link.copyWith(color: colors.ink)),
                  ),
                  Icon(
                    comment.visible ? Icons.visibility_outlined : Icons.lock_outline_rounded,
                    size: AppSize.iconSmall,
                    color: tagColor,
                  ),
                  const SizedBox(width: AppSpace.xs),
                  Text(tag, style: AppText.label.copyWith(color: tagColor)),
                ],
              ),
              const SizedBox(height: AppSpace.s),
              Text(comment.text, style: AppText.body.copyWith(color: colors.ink)),
            ],
          ),
        ),
      ),
    );
  }
}
