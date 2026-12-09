import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_nav_bar.dart';
import '../../../design/widgets/app_network_image.dart';
import '../../../design/widgets/app_photo_status.dart';
import '../../../design/widgets/app_pill_chip.dart';
import '../../../design/widgets/app_spinner.dart';
import '../../../design/widgets/app_swatch.dart';
import '../../../l10n/app_localizations.dart';
import '../../workouts/workout_labels.dart';
import '../../workouts/workout_models.dart';
import '../../workouts/workouts_providers.dart';
import '../horse_actions.dart';
import '../horse_labels.dart';
import '../horse_models.dart';
import 'horse_widgets.dart';

// Las piezas de la ficha del caballo, entrega 3 (maqueta `sesiones/maqueta_caballos_ficha_trabajos_entrega3_20261209.html`,
// aprobada por Luis el 9-Dic): la portada, las tres cifras, los datos en grupos y la pestaña Trabajos con su lista compacta.

String _locale(BuildContext context) => Localizations.localeOf(context).toString();

// La portada: la foto a lo ancho o, sin foto, el color del pelaje con la silueta del caballo de Karelis. Encima, el nombre, el
// sexo con su símbolo, la edad y el pelaje; el nivel arriba a la izquierda y la estrella de favorito arriba a la derecha.
// Quien puede editar (Owner y Trainer) cambia la foto (maqueta de fotos y archivos, cuadros 3 a 5; Luis, 9-Dic): con foto, la
// cámara abajo a la derecha; sin foto, «Agregar foto» al centro. Bajo el nivel, el aviso «Subiendo…» o «Sin subir».
class HorseCover extends ConsumerWidget {
  const HorseCover({super.key, required this.item});

  final HorseItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = watchHorsePhoto(ref, item);
    final photo = view.url;
    final canEdit = item.level.canEdit;
    final coat = coatColor(item.coat);
    final age = item.ageAt(DateTime.now());
    final line = [genderLabel(l10n, item.gender), if (age != null) l10n.horseAge(age), coatLabel(l10n, item.coat)];
    final favoriteLabel = item.isFavorite ? l10n.horseFavoriteRemove : l10n.horseFavoriteAdd;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.cover),
      child: SizedBox(
        height: AppSize.horseCover,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (photo.isNotEmpty)
              AppNetworkImage(photo, semanticLabel: item.name)
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [coat, Color.lerp(coat, AppPalette.black, 0.55)!],
                  ),
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpace.l),
                    child: Image.asset(
                      AppNavIcons.horse,
                      width: AppSize.horseCoverSilhouette,
                      color: AppPalette.coverSilhouette,
                      colorBlendMode: BlendMode.srcIn,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.35, 1],
                  colors: [Colors.transparent, AppPalette.coverShade],
                ),
              ),
            ),
            Positioned(
              top: AppSpace.s,
              left: AppSpace.s,
              child: AccessBadge(level: item.level),
            ),
            if (item.level.canSee)
              Positioned(
                top: AppSpace.s,
                right: AppSpace.s,
                child: Semantics(
                  button: true,
                  label: favoriteLabel,
                  child: Material(
                    color: AppPalette.coverGlass,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      onTap: () => toggleFavorite(context, ref, item),
                      child: SizedBox.square(
                        dimension: AppSize.control,
                        child: Icon(
                          item.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                          color: AppPalette.gold,
                          size: AppSize.iconXl,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (view.status != AppPhotoStatus.none)
              Positioned(
                top: AppSpace.s + AppSize.control,
                left: AppSpace.s,
                right: AppSpace.s,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AppPhotoStatusChip(
                    status: view.status,
                    uploadingLabel: l10n.photoUploading,
                    notUploadedLabel: l10n.photoNotUploaded,
                  ),
                ),
              ),
            if (canEdit && photo.isEmpty)
              Align(
                alignment: Alignment.center,
                child: _CoverButton(
                  label: l10n.horsePhotoAdd,
                  showLabel: true,
                  onTap: () => changeHorsePhoto(context, ref, item),
                ),
              ),
            if (canEdit && photo.isNotEmpty)
              Positioned(
                right: AppSpace.s,
                bottom: AppSpace.m,
                child: _CoverButton(label: l10n.horsePhotoChange, onTap: () => changeHorsePhoto(context, ref, item)),
              ),
            Positioned(
              left: AppSpace.m,
              right: canEdit && photo.isNotEmpty ? AppSpace.m + AppSize.control + AppSpace.s : AppSpace.m,
              bottom: AppSpace.m,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      horseName(l10n, item.name),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.headline.copyWith(color: AppPalette.white),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xxs),
                  Row(
                    children: [
                      HorseGenderIcon(item.gender, size: AppSize.iconM),
                      const SizedBox(width: AppSpace.xs),
                      Flexible(
                        child: Text(
                          line.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.small.copyWith(color: AppPalette.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// El botón sobre la foto: vidrio oscuro con borde claro y la cámara; sin foto, también con su texto («Agregar foto»).
class _CoverButton extends StatelessWidget {
  const _CoverButton({required this.label, required this.onTap, this.showLabel = false});

  final String label;
  final VoidCallback onTap;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      side: const BorderSide(color: AppPalette.coverGlassLine, width: AppSize.borderWidth),
    );
    const icon = Icon(Icons.photo_camera_outlined, color: AppPalette.white, size: AppSize.iconSmall);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: AppPalette.coverGlass,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: SizedBox(
            height: AppSize.control,
            width: showLabel ? null : AppSize.control,
            child: showLabel
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        icon,
                        const SizedBox(width: AppSpace.xs),
                        Text(label, style: AppText.chip.copyWith(color: AppPalette.white)),
                      ],
                    ),
                  )
                : const Center(child: icon),
          ),
        ),
      ),
    );
  }
}

// Las tres cifras (Luis, 9-Dic): cuántos trabajos, el último y el mejor tiempo en la distancia más trabajada. Salen de los
// trabajos que ya están en el teléfono. Tocar una abre la pestaña Trabajos.
class HorseStatsRow extends ConsumerWidget {
  const HorseStatsRow({super.key, required this.item, required this.onOpenWorkouts});

  final HorseItem item;
  final VoidCallback onOpenWorkouts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final workouts = ref.watch(horseWorkoutsProvider(item.id)).value ?? const <WorkoutItem>[];
    final stats = HorseWorkoutStats.of(workouts, workoutStart);
    final last = stats.last;
    // La misma altura para las tres, aunque una etiqueta ocupe dos líneas.
    return IntrinsicHeight(
      child: Row(
        spacing: AppSpace.s,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Stat(value: '${stats.count}', label: l10n.horseStatWorkouts, onTap: onOpenWorkouts),
          _Stat(
            value: last == null ? l10n.horseStatNone : DateFormat.MMMd(_locale(context)).format(last),
            label: l10n.horseStatLast,
            onTap: onOpenWorkouts,
          ),
          _Stat(
            value: stats.bestMs == null ? l10n.horseStatNone : formatLapTime(stats.bestMs!),
            label: l10n.horseStatBest(stats.bestDistance ?? ''),
            onTap: onOpenWorkouts,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.onTap});

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: Material(
        color: colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.field),
          side: BorderSide(color: colors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.field),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs, vertical: AppSpace.s),
            child: Column(
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.barTitle.copyWith(color: colors.ink),
                ),
                Text(
                  label.toUpperCase(),
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: AppText.counter.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Los datos en grupos: Identidad, Pedigrí y Medidas. Lo vacío no se muestra; un grupo sin nada, tampoco.
class HorseDataSections extends StatelessWidget {
  const HorseDataSections({super.key, required this.item});

  final HorseItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final horse = item.horse;
    final dob = item.dob;
    final age = item.ageAt(DateTime.now());
    String? text(String? value) => (value ?? '').trim().isEmpty ? null : value!.trim();
    String number(double value) => value == value.roundToDouble() ? value.toInt().toString() : value.toString();
    final registration = text(horse.registrationNumber);
    final breed = text(horse.breed);
    final sire = text(horse.sire);
    final dame = text(horse.dame);
    final weight = horse.weight;
    final height = horse.height;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _GroupTitle(l10n.horseGroupIdentity),
        Row(
          spacing: AppSpace.s,
          children: [
            Expanded(
              child: _Fact(
                icon: HorseGenderIcon(item.gender, size: AppSize.iconL),
                label: l10n.horseFieldGender,
                value: genderLabel(l10n, item.gender),
              ),
            ),
            Expanded(
              child: _Fact(
                icon: AppSwatch(color: coatColor(item.coat), size: AppSize.iconL),
                label: l10n.horseFieldCoat,
                value: coatLabel(l10n, item.coat),
              ),
            ),
          ],
        ),
        if (dob != null)
          _Fact(
            icon: const Icon(Icons.cake_outlined),
            label: l10n.horseFieldBirth,
            value: age == null
                ? shortDate(context, dob)
                : l10n.horseBirthAge(shortDate(context, dob), l10n.horseAge(age)),
          ),
        if (registration != null)
          _Fact(icon: const Icon(Icons.badge_outlined), label: l10n.horseFieldRegistration, value: registration),
        if (breed != null) _Fact(icon: const Icon(Icons.menu_book_outlined), label: l10n.horseFieldBreed, value: breed),
        if (sire != null || dame != null) ...[_GroupTitle(l10n.horseGroupPedigree), _Pedigree(sire: sire, dame: dame)],
        if (weight != null || height != null) ...[
          _GroupTitle(l10n.horseGroupMeasures),
          Row(
            spacing: AppSpace.s,
            children: [
              if (weight != null)
                Expanded(
                  child: _Fact(
                    icon: const Icon(Icons.monitor_weight_outlined),
                    label: l10n.horseFieldWeight,
                    value: l10n.horseWeightValue(number(weight)),
                  ),
                ),
              if (height != null)
                Expanded(
                  child: _Fact(
                    icon: const Icon(Icons.height_rounded),
                    label: l10n.horseFieldHeight,
                    value: l10n.horseHeightValue(number(height)),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpace.xs, AppSpace.m, AppSpace.xs, AppSpace.s),
    child: Text(text.toUpperCase(), style: AppText.counter.copyWith(color: context.colors.muted)),
  );
}

// Un dato con su ícono en un cuadro, la etiqueta pequeña arriba y el valor abajo.
class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label, required this.value});

  final Widget icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpace.s),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.s),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        children: [
          Container(
            width: AppSize.factIcon,
            height: AppSize.factIcon,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: colors.surfaceMid, borderRadius: BorderRadius.circular(AppRadius.s)),
            child: IconTheme(
              data: IconThemeData(color: colors.primary, size: AppSize.iconL),
              child: icon,
            ),
          ),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.counter.copyWith(color: colors.muted)),
                Text(value, style: AppText.label.copyWith(color: colors.ink)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// El padre y la madre con su símbolo, junto a la marca del caballo (maqueta: «PADRE ♂ Gran Viento»).
class _Pedigree extends StatelessWidget {
  const _Pedigree({required this.sire, required this.dame});

  final String? sire;
  final String? dame;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    Widget parent(String label, HorseGender gender, String name) => Container(
      padding: const EdgeInsets.only(left: AppSpace.sm, top: AppSpace.xs, bottom: AppSpace.xs),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: colors.line, width: AppSize.borderWidth),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppSize.pedigreeMark,
            child: Text(label.toUpperCase(), style: AppText.counter.copyWith(color: colors.muted)),
          ),
          HorseGenderIcon(gender, size: AppSize.iconM),
          const SizedBox(width: AppSpace.xs),
          Expanded(
            child: Text(name, style: AppText.label.copyWith(color: colors.ink)),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(AppSpace.sm),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        children: [
          Container(
            width: AppSize.pedigreeMark,
            height: AppSize.pedigreeMark,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: colors.primaryContainer, shape: BoxShape.circle),
            child: const AppKarelisIcon(AppNavIcons.horse, size: AppSize.iconXl),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              spacing: AppSpace.xs,
              children: [
                if (sire != null) parent(l10n.horseFieldSire, HorseGender.stallion, sire!),
                if (dame != null) parent(l10n.horseFieldDame, HorseGender.mare, dame!),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// La pestaña Trabajos: la lista compacta, del más nuevo al más viejo (Luis, 9-Dic). Tocar uno abre el carrusel en ese trabajo,
// filtrado por el caballo. Arriba, «Todos / Con archivos», como la 2.3.1 (`horseworkouts_page.dart`), y los agendados de hoy en
// adelante. Sin trabajos, el Owner y el Trainer ven «Agregar trabajo», que abre el cronómetro con el caballo.
class HorseWorkoutsTab extends ConsumerStatefulWidget {
  const HorseWorkoutsTab({super.key, required this.item});

  final HorseItem item;

  @override
  ConsumerState<HorseWorkoutsTab> createState() => _HorseWorkoutsTabState();
}

class _HorseWorkoutsTabState extends ConsumerState<HorseWorkoutsTab> {
  bool _withMedia = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final item = widget.item;
    final async = ref.watch(horseWorkoutsProvider(item.id));
    final scheduled = ref.watch(horseScheduledProvider(item.id)).value ?? const <WorkoutItem>[];
    final guestNotice = item.level.limitedHistory && item.firstAccessAt != null
        ? [
            AppMessage(text: l10n.horseGuestNotice(shortDate(context, item.firstAccessAt!))),
            const SizedBox(height: AppSpace.m),
          ]
        : const <Widget>[];
    if (!async.hasValue) return const Center(child: AppSpinner());
    final all = async.value!;
    if (all.isEmpty && scheduled.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...guestNotice,
          const SizedBox(height: AppSpace.m),
          const Center(child: AppKarelisIcon(AppNavIcons.chronometer, size: AppSize.emptyIcon)),
          const SizedBox(height: AppSpace.m),
          Text(
            item.level.canTrain ? l10n.horseWorkoutsEmptyTitle : l10n.horseWorkoutsEmptyGuestTitle,
            textAlign: TextAlign.center,
            style: AppText.title.copyWith(color: colors.ink),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            item.level.canTrain ? l10n.horseWorkoutsEmptyBody : l10n.horseWorkoutsEmptyGuestBody,
            textAlign: TextAlign.center,
            style: AppText.small.copyWith(color: colors.muted),
          ),
          if (item.level.canTrain) ...[
            const SizedBox(height: AppSpace.l),
            Center(
              child: AppButton(
                label: l10n.horseWorkoutAdd,
                icon: Icons.add_rounded,
                expand: false,
                onPressed: () => context.push(AppRoutes.chronometer, extra: item.id),
              ),
            ),
          ],
        ],
      );
    }
    final withMedia = all.where((workout) => workout.media.isNotEmpty).toList();
    final shown = _withMedia ? withMedia : all;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...guestNotice,
        Wrap(
          spacing: AppSpace.s,
          runSpacing: AppSpace.s,
          children: [
            AppPillChip(
              icon: Icons.list_rounded,
              label: l10n.horseWorkoutsAll(all.length),
              active: !_withMedia,
              onTap: () => setState(() => _withMedia = false),
            ),
            AppPillChip(
              icon: Icons.photo_library_outlined,
              label: l10n.horseWorkoutsWithMedia(withMedia.length),
              active: _withMedia,
              onTap: () => setState(() => _withMedia = true),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.m),
        for (final workout in scheduled) _ScheduledRow(workout: workout),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.l),
            child: Text(
              l10n.horseWorkoutsNoMedia,
              textAlign: TextAlign.center,
              style: AppText.small.copyWith(color: colors.muted),
            ),
          ),
        for (final workout in shown)
          HorseWorkoutRow(
            workout: workout,
            onTap: () => context.push(AppRoutes.workoutsOf(idHorse: item.id, id: workout.id)),
          ),
      ],
    );
  }
}

// Un agendado: informativo, en un recuadro de borde gris. Se cronometra desde el cronómetro cuando llegue el calendario.
class _ScheduledRow extends StatelessWidget {
  const _ScheduledRow({required this.workout});

  final WorkoutItem workout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final details = [
      if (workout.workout.workoutType.isNotEmpty) workout.workout.workoutType,
      if (workoutStart(workout).isNotEmpty) l10n.workoutDistanceValue(workoutStart(workout)),
      if (workout.workout.surface.isNotEmpty) workout.workout.surface,
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpace.s),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.s),
      decoration: BoxDecoration(
        color: colors.surfaceMid,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(color: colors.line, width: AppSize.borderWidth),
      ),
      child: Row(
        children: [
          const AppKarelisIcon(AppNavIcons.calendar, size: AppSize.iconXl),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.horseScheduledTitle(workoutWhen(context, workout.date, utcOffset: workout.workout.utcOffset)),
                  style: AppText.label.copyWith(color: colors.ink),
                ),
                if (details.isNotEmpty) Text(details, style: AppText.small.copyWith(color: colors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Una fila compacta: el día, la distancia y la pista, el tipo en su color, los lapsos, los archivos y el tiempo total. Punto
// dorado si es nuevo para mí; estrella si es favorito.
class HorseWorkoutRow extends StatelessWidget {
  const HorseWorkoutRow({super.key, required this.workout, required this.onTap});

  final WorkoutItem workout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final date = workout.date;
    final locale = _locale(context);
    final title = [
      if (workoutStart(workout).isNotEmpty) l10n.workoutDistanceValue(workoutStart(workout)),
      if (workout.workout.surface.isNotEmpty) workout.workout.surface,
      if (workout.workout.racecourse.trim().isNotEmpty) workout.workout.racecourse.trim(),
    ].join(' · ');
    int count(MediaKind kind) => workout.media.where((file) => file.kind == kind).length;
    final photos = count(MediaKind.photo);
    final videos = count(MediaKind.video);
    final audios = count(MediaKind.audio);
    Widget meta(IconData icon, int value) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSize.iconS, color: colors.muted),
        const SizedBox(width: AppSpace.xxs),
        Text('$value', style: AppText.counter.copyWith(color: colors.muted)),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s),
      child: Semantics(
        button: true,
        label: l10n.horseWorkoutOpen(workoutWhen(context, date, utcOffset: workout.workout.utcOffset)),
        child: Material(
          color: colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.field),
            side: BorderSide(color: colors.line),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.field),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.s),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: AppSize.dayBadgeWidth,
                        height: AppSize.dayBadgeHeight,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.surfaceMid,
                          borderRadius: BorderRadius.circular(AppRadius.s),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              date == null ? '—' : DateFormat.d(locale).format(date),
                              style: AppText.barTitle.copyWith(color: colors.ink),
                            ),
                            if (date != null)
                              Text(
                                DateFormat.MMM(locale).format(date).replaceAll('.', '').toUpperCase(),
                                style: AppText.counter.copyWith(color: colors.muted),
                              ),
                          ],
                        ),
                      ),
                      if (workout.isNew)
                        Positioned(
                          left: -AppSpace.xxs,
                          top: -AppSpace.xxs,
                          child: Semantics(
                            label: l10n.horseWorkoutNew,
                            child: Container(
                              width: AppSize.newDot,
                              height: AppSize.newDot,
                              decoration: BoxDecoration(
                                color: colors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: colors.card, width: AppSize.borderWidth),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title.isEmpty ? workoutWhen(context, date, utcOffset: workout.workout.utcOffset) : title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.label.copyWith(color: colors.ink),
                        ),
                        const SizedBox(height: AppSpace.xxs),
                        Row(
                          spacing: AppSpace.s,
                          children: [
                            if (workout.workout.workoutType.isNotEmpty) _TypeTag(type: workout.workout.workoutType),
                            Flexible(
                              child: Text(
                                l10n.workoutLapsCount(workout.laps.length),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.counter.copyWith(color: colors.muted),
                              ),
                            ),
                            if (photos > 0) meta(Icons.image_outlined, photos),
                            if (videos > 0) meta(Icons.play_circle_outline_rounded, videos),
                            if (audios > 0) meta(Icons.mic_none_rounded, audios),
                            if (workout.isFavorite)
                              Icon(Icons.star_rounded, size: AppSize.iconS, color: colors.primary),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.s),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        workout.totalMs > 0 ? formatLapTime(workout.totalMs) : '—',
                        style: AppText.barTitle.copyWith(
                          color: colors.ink,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(l10n.horseWorkoutTotal.toUpperCase(), style: AppText.counter.copyWith(color: colors.muted)),
                    ],
                  ),
                  Icon(Icons.chevron_right_rounded, color: colors.outline),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// El tipo en su color (maqueta: Breezing, Gallop, Handily y Work), con los contenedores del esquema para que sirva en claro y
// en oscuro.
class _TypeTag extends StatelessWidget {
  const _TypeTag({required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, ink) = switch (type) {
      'Breezing' => (colors.errorContainer, colors.error),
      'Gallop' => (colors.secondaryContainer, colors.onSecondaryContainer),
      'Handily' => (colors.tertiaryContainer, colors.ink),
      _ => (colors.primaryContainer, colors.onPrimaryContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.xs)),
      child: Text(type.toUpperCase(), style: AppText.counter.copyWith(color: ink)),
    );
  }
}
