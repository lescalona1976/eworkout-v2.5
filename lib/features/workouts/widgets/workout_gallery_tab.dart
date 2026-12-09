import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_network_image.dart';
import '../../../design/widgets/app_segmented.dart';
import '../../../design/widgets/video/app_video_thumb.dart';
import '../../../l10n/app_localizations.dart';
import '../workout_labels.dart';
import '../workout_models.dart';
import 'workout_media_viewer.dart';

// La pestaña Galería (maqueta 2.1, cuadros 2 y 3): la de eAuction, con Cuadrícula o Lista, los filtros con su número y quién ve
// cada archivo. Los audios van separados en «durante» y «después» (Luis, 8-Dic). «Agregar» es un solo botón (cuadro 5); queda
// apagado mientras el API no tenga dónde guardar los archivos (hoy responde 503), con el aviso a la vista.
enum _Kind { all, photos, videos, audios }

class WorkoutGalleryTab extends StatefulWidget {
  const WorkoutGalleryTab({super.key, required this.item});

  final WorkoutItem item;

  @override
  State<WorkoutGalleryTab> createState() => _WorkoutGalleryTabState();
}

class _WorkoutGalleryTabState extends State<WorkoutGalleryTab> {
  bool _grid = true;
  _Kind _kind = _Kind.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final media = widget.item.media;
    int count(MediaKind kind) => media.where((file) => file.kind == kind).length;
    final shown = switch (_kind) {
      _Kind.all => media,
      _Kind.photos => media.where((file) => file.kind == MediaKind.photo).toList(),
      _Kind.videos => media.where((file) => file.kind == MediaKind.video).toList(),
      _Kind.audios => media.where((file) => file.kind == MediaKind.audio).toList(),
    };
    final audiosOnly = _kind == _Kind.audios;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.item.blocked) ...[
          AppButton(label: l10n.galleryAdd, icon: Icons.add_rounded, onPressed: null),
          const SizedBox(height: AppSpace.s),
          AppMessage(text: l10n.galleryAddSoon),
          const SizedBox(height: AppSpace.m),
        ],
        if (media.isEmpty)
          Text(l10n.galleryEmpty, style: AppText.small.copyWith(color: context.colors.muted))
        else ...[
          if (!audiosOnly) ...[
            AppSegmented<bool>(
              options: [
                (true, Icons.grid_view_rounded, l10n.galleryGrid),
                (false, Icons.view_list_rounded, l10n.galleryList),
              ],
              value: _grid,
              onChanged: (value) => setState(() => _grid = value),
            ),
            const SizedBox(height: AppSpace.s),
          ],
          Wrap(
            spacing: AppSpace.s,
            runSpacing: AppSpace.s,
            children: [
              for (final (kind, label) in [
                (_Kind.all, l10n.galleryAll(media.length)),
                (_Kind.photos, l10n.galleryPhotos(count(MediaKind.photo))),
                (_Kind.videos, l10n.galleryVideos(count(MediaKind.video))),
                (_Kind.audios, l10n.galleryAudios(count(MediaKind.audio))),
              ])
                AppChoiceChip(label: label, selected: _kind == kind, onTap: () => setState(() => _kind = kind)),
            ],
          ),
          const SizedBox(height: AppSpace.m),
          if (audiosOnly)
            WorkoutAudioList(
              files: shown,
              tagOf: (file) => _AudienceTag(audience: file.audience),
            )
          else if (_grid)
            _Grid(files: shown, media: media)
          else
            Column(
              children: [for (final file in shown) _FileRow(file: file, media: media)],
            ),
        ],
      ],
    );
  }
}

// Abrir un archivo dentro de la app, como eAuction 2.0 (Luis, 8-Dic): fotos y videos en el visor, deslizando entre los de su
// tipo; un audio, en la hoja con todos los audios y su reproductor.
void _open(BuildContext context, List<WorkoutMedia> media, WorkoutMedia file) {
  if (file.kind == MediaKind.audio) {
    showWorkoutAudiosSheet(context, [
      for (final other in media)
        if (other.kind == MediaKind.audio) other,
    ]);
    return;
  }
  openWorkoutMedia(context, media: media, file: file);
}

class _Grid extends StatelessWidget {
  const _Grid({required this.files, required this.media});

  final List<WorkoutMedia> files;
  final List<WorkoutMedia> media;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: AppSpace.s,
    crossAxisSpacing: AppSpace.s,
    childAspectRatio: 1.4,
    children: [for (final file in files) _Tile(file: file, media: media)],
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.file, required this.media});

  final WorkoutMedia file;
  final List<WorkoutMedia> media;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: '${l10n.galleryOpen} · ${audienceLabel(l10n, file.audience)}',
      child: GestureDetector(
        onTap: () => _open(context, media, file),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _MediaPreview(file: file, cacheWidth: 400, playSize: AppSize.iconXl),
              Positioned(
                left: AppSpace.s,
                bottom: AppSpace.s,
                child: _AudienceTag(audience: file.audience),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// La vista previa de un archivo, la misma en la grilla y en la lista: la foto; el cuadro del video con el triángulo encima
// (`AppVideoThumb`, de eAuction 2.0); el audio y lo demás, con su ícono.
class _MediaPreview extends StatelessWidget {
  const _MediaPreview({required this.file, required this.cacheWidth, required this.playSize});

  final WorkoutMedia file;
  final int cacheWidth;
  final double playSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return switch (file.kind) {
      MediaKind.photo => AppNetworkImage(file.url, cacheWidth: cacheWidth),
      MediaKind.video => Stack(
        fit: StackFit.expand,
        children: [
          AppVideoThumb(source: file.url),
          Center(
            child: DecoratedBox(
              decoration: const BoxDecoration(color: AppPalette.scrim, shape: BoxShape.circle),
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.xs),
                child: Icon(Icons.play_arrow_rounded, size: playSize, color: AppPalette.white),
              ),
            ),
          ),
        ],
      ),
      MediaKind.audio || MediaKind.other => ColoredBox(
        color: colors.primaryContainer,
        child: Icon(
          file.kind == MediaKind.audio ? Icons.graphic_eq_rounded : Icons.insert_drive_file_outlined,
          size: playSize,
          color: colors.onPrimaryContainer,
        ),
      ),
    };
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({required this.file, required this.media});

  final WorkoutMedia file;
  final List<WorkoutMedia> media;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final title = switch (file.kind) {
      MediaKind.photo => l10n.galleryPhoto,
      MediaKind.video => l10n.galleryVideo,
      MediaKind.audio => l10n.galleryAudio,
      MediaKind.other => l10n.galleryOpen,
    };
    final when = file.uploadedAt == null
        ? ''
        : DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_jm().format(file.uploadedAt!.toLocal());
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s),
      child: Material(
        color: colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          side: BorderSide(color: colors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          onTap: () => _open(context, media, file),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.m),
            child: Row(
              children: [
                // La misma vista previa de la grilla, en pequeño (Luis, 9-Dic): la foto, el cuadro del video o el audio.
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.s),
                  child: SizedBox.square(
                    dimension: AppSize.galleryRowThumb,
                    child: _MediaPreview(file: file, cacheWidth: 160, playSize: AppSize.iconL),
                  ),
                ),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.link.copyWith(color: colors.ink)),
                      if (when.isNotEmpty) Text(when, style: AppText.small.copyWith(color: colors.muted)),
                    ],
                  ),
                ),
                _AudienceTag(audience: file.audience),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AudienceTag extends StatelessWidget {
  const _AudienceTag({required this.audience});

  final MediaAudience audience;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final ink = audience == MediaAudience.private ? colors.error : colors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: AppSpace.xxs),
      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(audienceIcon(audience), size: AppSize.iconSmall, color: ink),
          const SizedBox(width: AppSpace.xs),
          Text(audienceLabel(l10n, audience), style: AppText.label.copyWith(color: ink)),
        ],
      ),
    );
  }
}
