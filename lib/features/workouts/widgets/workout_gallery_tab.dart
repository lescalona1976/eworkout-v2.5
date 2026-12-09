import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/files/file_uploads.dart';
import '../../../core/network/connectivity_controller.dart';

import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_network_image.dart';
import '../../../design/widgets/app_segmented.dart';
import '../../../design/widgets/app_spinner.dart';
import '../../../design/widgets/video/app_video_thumb.dart';
import '../../../l10n/app_localizations.dart';
import '../../more/more_actions.dart';
import '../workout_files.dart';
import '../workout_labels.dart';
import '../workout_models.dart';
import 'workout_media_viewer.dart';

// La pestaña Galería (maqueta 2.1, cuadros 2 y 3): la de eAuction, con Cuadrícula o Lista, los filtros con su número y quién ve
// cada archivo. Los audios van separados en «durante» y «después» (Luis, 8-Dic). «Agregar» es un solo botón (cuadro 5) para quien
// edita el trabajo. Lo agregado se ve al instante, antes de subir, con su estado (maqueta de fotos y archivos, cuadro 7):
// subiendo con su avance, «Sin subir», o un archivo grande que espera el Wi-Fi con «Subir ahora». Arriba, cuántos faltan.
enum _Kind { all, photos, videos, audios }

class WorkoutGalleryTab extends ConsumerStatefulWidget {
  const WorkoutGalleryTab({super.key, required this.item});

  final WorkoutItem item;

  @override
  ConsumerState<WorkoutGalleryTab> createState() => _WorkoutGalleryTabState();
}

class _WorkoutGalleryTabState extends ConsumerState<WorkoutGalleryTab> {
  bool _grid = true;
  _Kind _kind = _Kind.all;

  bool _passes(MediaKind kind) => switch (_kind) {
    _Kind.all => true,
    _Kind.photos => kind == MediaKind.photo,
    _Kind.videos => kind == MediaKind.video,
    _Kind.audios => kind == MediaKind.audio,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = widget.item;
    final pending = ref.watch(pendingWorkoutFilesProvider(item.id)).value ?? const <PendingFile>[];
    // Lo que se quitó y espera la red ya no se ve.
    final removing = {
      for (final file in pending)
        if (file.removing) file.row.ref,
    };
    final uploads = [
      for (final file in pending)
        if (!file.removing && file.file != null) file,
    ];
    final media = [
      for (final file in item.media)
        if (!removing.contains(file.ref) && !removing.contains(file.url)) file,
    ];
    MediaKind kindOf(PendingFile file) => mediaKindOf(file.file ?? '', file.contentType);
    int count(MediaKind kind) =>
        media.where((file) => file.kind == kind).length + uploads.where((file) => kindOf(file) == kind).length;
    final shown = media.where((file) => _passes(file.kind)).toList();
    final shownUploads = uploads.where((file) => _passes(kindOf(file))).toList();
    final audiosOnly = _kind == _Kind.audios;
    final total = media.length + uploads.length;
    final wifi = ref.watch(onWifiProvider).value ?? true;
    final waitingWifi = uploads.where((file) => _waitsWifi(file, wifi)).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item.canAddFiles) ...[
          AppButton(label: l10n.galleryAdd, icon: Icons.add_rounded, onPressed: () => addToGallery(context, ref, item)),
          const SizedBox(height: AppSpace.m),
        ],
        if (uploads.isNotEmpty) ...[
          _QueueBar(count: uploads.length, waitingWifi: waitingWifi),
          const SizedBox(height: AppSpace.m),
        ],
        if (total == 0)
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
                (_Kind.all, l10n.galleryAll(total)),
                (_Kind.photos, l10n.galleryPhotos(count(MediaKind.photo))),
                (_Kind.videos, l10n.galleryVideos(count(MediaKind.video))),
                (_Kind.audios, l10n.galleryAudios(count(MediaKind.audio))),
              ])
                AppChoiceChip(label: label, selected: _kind == kind, onTap: () => setState(() => _kind = kind)),
            ],
          ),
          const SizedBox(height: AppSpace.m),
          if (audiosOnly) ...[
            // Las notas que esperan subir, arriba, con su estado; las subidas, en sus dos grupos.
            for (final file in shownUploads) _PendingRow(item: item, file: file, wifi: wifi),
            WorkoutAudioList(
              files: shown,
              tagOf: (file) => _AudienceTag(audience: file.audience),
            ),
          ] else if (_grid)
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpace.s,
              crossAxisSpacing: AppSpace.s,
              childAspectRatio: 1.4,
              children: [
                for (final file in shownUploads) _PendingTile(item: item, file: file, wifi: wifi),
                for (final file in shown) _Tile(item: item, file: file, media: media),
              ],
            )
          else
            Column(
              children: [
                for (final file in shownUploads) _PendingRow(item: item, file: file, wifi: wifi),
                for (final file in shown) _FileRow(item: item, file: file, media: media),
              ],
            ),
        ],
      ],
    );
  }
}

// Un archivo grande sin Wi-Fi, que el usuario no mandó a subir con datos.
bool _waitsWifi(PendingFile file, bool wifi) => file.row.size > bigFileBytes && !file.row.allowCellular && !wifi;

enum _UploadState { uploading, waitingWifi, notUploaded }

({_UploadState state, double? progress}) _uploadState(WidgetRef ref, PendingFile file, bool wifi) {
  final progress = ref.watch(fileUploadControllerProvider)[file.id];
  if (progress != null) return (state: _UploadState.uploading, progress: progress);
  if (_waitsWifi(file, wifi)) return (state: _UploadState.waitingWifi, progress: null);
  if (file.tried || ref.watch(connectivityProvider).isDown) return (state: _UploadState.notUploaded, progress: null);
  return (state: _UploadState.uploading, progress: null);
}

// «3 archivos por subir · 1 espera el Wi-Fi».
class _QueueBar extends StatelessWidget {
  const _QueueBar({required this.count, required this.waitingWifi});

  final int count;
  final int waitingWifi;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final text = [l10n.galleryQueue(count), if (waitingWifi > 0) l10n.galleryQueueWifi(waitingWifi)].join(' · ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.s),
      decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: BorderRadius.circular(AppRadius.tile)),
      child: Row(
        children: [
          Icon(Icons.cloud_upload_outlined, size: AppSize.iconSmall, color: colors.onPrimaryContainer),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: Text(text, style: AppText.label.copyWith(color: colors.onPrimaryContainer)),
          ),
        ],
      ),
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

class _Tile extends ConsumerWidget {
  const _Tile({required this.item, required this.file, required this.media});

  final WorkoutItem item;
  final WorkoutMedia file;
  final List<WorkoutMedia> media;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.tile),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            button: true,
            label: '${l10n.galleryOpen} · ${audienceLabel(l10n, file.audience)}',
            child: GestureDetector(
              onTap: () => _open(context, media, file),
              child: _MediaPreview(source: file.url, kind: file.kind, cacheWidth: 400, playSize: AppSize.iconXl),
            ),
          ),
          Positioned(
            left: AppSpace.s,
            bottom: AppSpace.s,
            child: _AudienceTag(audience: file.audience),
          ),
          if (item.canRemoveFile(file))
            Positioned(
              top: AppSpace.xs,
              right: AppSpace.xs,
              child: _DeleteButton(onTap: () => removeFromGallery(context, ref, item, file: file)),
            ),
        ],
      ),
    );
  }
}

// Lo agregado que espera subir, en la cuadrícula: la vista previa desde el teléfono y, encima, su estado.
class _PendingTile extends ConsumerWidget {
  const _PendingTile({required this.item, required this.file, required this.wifi});

  final WorkoutItem item;
  final PendingFile file;
  final bool wifi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = mediaKindOf(file.file!, file.contentType);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.tile),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _MediaPreview(source: Uri.file(file.file!).toString(), kind: kind, cacheWidth: 400, playSize: AppSize.iconXl),
          const ColoredBox(color: AppPalette.scrim),
          Padding(
            padding: const EdgeInsets.all(AppSpace.s),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _PendingStatus(file: file, wifi: wifi, onDark: true),
              ),
            ),
          ),
          Positioned(
            top: AppSpace.xs,
            right: AppSpace.xs,
            child: _DeleteButton(onTap: () => removeFromGallery(context, ref, item, pending: file)),
          ),
        ],
      ),
    );
  }
}

// El estado de lo que espera: el anillo con su avance, la nube tachada, o el Wi-Fi con «Subir ahora».
class _PendingStatus extends ConsumerWidget {
  const _PendingStatus({required this.file, required this.wifi, required this.onDark});

  final PendingFile file;
  final bool wifi;
  // Sobre la foto (blanco) o en la fila de la lista (los colores del tema).
  final bool onDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final ink = onDark ? AppPalette.white : colors.ink;
    final (:state, :progress) = _uploadState(ref, file, wifi);
    final text = AppText.label.copyWith(color: ink);
    final hint = AppText.small.copyWith(color: onDark ? AppPalette.white : colors.muted);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: onDark ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: switch (state) {
        _UploadState.uploading => [
          AppSpinner(size: AppSpinnerSize.medium, value: progress, color: onDark ? AppPalette.white : null),
          const SizedBox(height: AppSpace.xs),
          Text(
            progress == null ? l10n.galleryUploading : '${l10n.galleryUploading} · ${(progress * 100).round()} %',
            style: text,
          ),
        ],
        _UploadState.notUploaded => [
          Icon(Icons.cloud_off_rounded, color: onDark ? AppPalette.white : colors.error, size: AppSize.iconXl),
          const SizedBox(height: AppSpace.xs),
          Text(l10n.galleryNotUploaded, style: text),
          Text(l10n.galleryNotUploadedHint, style: hint),
        ],
        _UploadState.waitingWifi => [
          Icon(Icons.wifi_rounded, color: ink, size: AppSize.iconXl),
          const SizedBox(height: AppSpace.xs),
          Text(l10n.galleryWaitWifi(readableBytes(file.row.size)), style: text),
          const SizedBox(height: AppSpace.xs),
          AppButton(
            label: l10n.galleryUploadNow,
            icon: Icons.cloud_upload_outlined,
            variant: AppButtonVariant.outline,
            expand: false,
            onPressed: () => ref.read(fileUploadControllerProvider.notifier).uploadNow(file.id),
          ),
        ],
      },
    );
  }
}

// La papelera sobre un cuadro: abre la hoja de confirmar.
class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.galleryDelete,
      excludeSemantics: true,
      child: Material(
        color: AppPalette.scrim,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox.square(
            dimension: AppSize.control,
            child: Icon(Icons.delete_outline_rounded, color: AppPalette.white, size: AppSize.iconSmall),
          ),
        ),
      ),
    );
  }
}

// La vista previa de un archivo, la misma en la grilla y en la lista: la foto; el cuadro del video con el triángulo encima
// (`AppVideoThumb`, de eAuction 2.0); el audio y lo demás, con su ícono.
class _MediaPreview extends StatelessWidget {
  const _MediaPreview({required this.source, required this.kind, required this.cacheWidth, required this.playSize});

  // La URL del bucket, o `file://` si espera en el teléfono.
  final String source;
  final MediaKind kind;
  final int cacheWidth;
  final double playSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final local = source.startsWith('file://');
    return switch (kind) {
      MediaKind.photo => AppNetworkImage(source, cacheWidth: cacheWidth),
      MediaKind.video => Stack(
        fit: StackFit.expand,
        children: [
          AppVideoThumb(source: local ? Uri.parse(source).toFilePath() : source, isFile: local),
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
          kind == MediaKind.audio ? Icons.graphic_eq_rounded : Icons.insert_drive_file_outlined,
          size: playSize,
          color: colors.onPrimaryContainer,
        ),
      ),
    };
  }
}

class _FileRow extends ConsumerWidget {
  const _FileRow({required this.item, required this.file, required this.media});

  final WorkoutItem item;
  final WorkoutMedia file;
  final List<WorkoutMedia> media;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                    child: _MediaPreview(source: file.url, kind: file.kind, cacheWidth: 160, playSize: AppSize.iconL),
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
                if (item.canRemoveFile(file)) ...[
                  const SizedBox(width: AppSpace.xs),
                  AppIconButton(
                    icon: Icons.delete_outline_rounded,
                    semanticLabel: l10n.galleryDelete,
                    onPressed: () => removeFromGallery(context, ref, item, file: file),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Lo que espera subir, en la lista: la vista previa, su estado y quitarlo.
class _PendingRow extends ConsumerWidget {
  const _PendingRow({required this.item, required this.file, required this.wifi});

  final WorkoutItem item;
  final PendingFile file;
  final bool wifi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.card,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          border: Border.all(color: colors.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.m),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.s),
                child: SizedBox.square(
                  dimension: AppSize.galleryRowThumb,
                  child: _MediaPreview(
                    source: Uri.file(file.file!).toString(),
                    kind: mediaKindOf(file.file!, file.contentType),
                    cacheWidth: 160,
                    playSize: AppSize.iconL,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.m),
              Expanded(
                child: _PendingStatus(file: file, wifi: wifi, onDark: false),
              ),
              AppIconButton(
                icon: Icons.delete_outline_rounded,
                semanticLabel: l10n.galleryDelete,
                onPressed: () => removeFromGallery(context, ref, item, pending: file),
              ),
            ],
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
