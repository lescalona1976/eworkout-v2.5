import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_message.dart';
import '../../../design/widgets/app_network_image.dart';
import '../../../design/widgets/app_segmented.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../workout_labels.dart';
import '../workout_models.dart';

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
            _Audios(files: shown)
          else if (_grid)
            _Grid(files: shown)
          else
            Column(children: [for (final file in shown) _FileRow(file: file)]),
        ],
      ],
    );
  }
}

// Abrir un archivo: por ahora, en el visor del teléfono. El visor propio (`AppViewerScaffold`, con compartir) llega con los
// archivos.
Future<void> _open(BuildContext context, WorkoutMedia file) async {
  final uri = Uri.tryParse(file.url);
  final opened = uri != null && uri.hasScheme && await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) showAppToast(context, AppLocalizations.of(context).galleryOpenFailed);
}

class _Grid extends StatelessWidget {
  const _Grid({required this.files});

  final List<WorkoutMedia> files;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: AppSpace.s,
    crossAxisSpacing: AppSpace.s,
    childAspectRatio: 1.4,
    children: [for (final file in files) _Tile(file: file)],
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.file});

  final WorkoutMedia file;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Semantics(
      button: true,
      label: '${l10n.galleryOpen} · ${audienceLabel(l10n, file.audience)}',
      child: GestureDetector(
        onTap: () => _open(context, file),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (file.kind == MediaKind.photo)
                AppNetworkImage(file.url, cacheWidth: 400)
              else
                ColoredBox(
                  color: colors.surfaceHigh,
                  child: Icon(
                    file.kind == MediaKind.video ? Icons.play_arrow_rounded : Icons.graphic_eq_rounded,
                    size: AppSize.iconXl,
                    color: colors.ink,
                  ),
                ),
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

class _FileRow extends StatelessWidget {
  const _FileRow({required this.file, this.title});

  final WorkoutMedia file;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final icon = switch (file.kind) {
      MediaKind.photo => Icons.image_outlined,
      MediaKind.video => Icons.play_arrow_rounded,
      MediaKind.audio => Icons.play_arrow_rounded,
      MediaKind.other => Icons.insert_drive_file_outlined,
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
          onTap: () => _open(context, file),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.m),
            child: Row(
              children: [
                CircleAvatar(
                  radius: AppSize.galleryIconRadius,
                  backgroundColor: colors.primaryContainer,
                  child: Icon(icon, color: colors.onPrimaryContainer),
                ),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title ?? l10n.galleryOpen, style: AppText.link.copyWith(color: colors.ink)),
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

// Los audios, en dos grupos (cuadro 3).
class _Audios extends StatelessWidget {
  const _Audios({required this.files});

  final List<WorkoutMedia> files;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final during = files.where((file) => file.during).toList();
    final after = files.where((file) => !file.during).toList();
    var index = 0;
    Widget group(String title, List<WorkoutMedia> list) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title.toUpperCase(), style: AppText.label.copyWith(color: colors.muted)),
        const SizedBox(height: AppSpace.s),
        for (final file in list) _FileRow(file: file, title: l10n.galleryVoiceNote(++index)),
        const SizedBox(height: AppSpace.s),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (during.isNotEmpty) group(l10n.galleryAudioDuring, during),
        if (after.isNotEmpty) group(l10n.galleryAudioAfter, after),
      ],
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
