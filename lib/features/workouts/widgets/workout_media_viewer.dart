import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../../../design/tokens.dart';
import '../../../design/widgets/app_audio_row.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_network_image.dart';
import '../../../design/widgets/app_pager.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../design/widgets/app_viewer_scaffold.dart';
import '../../../design/widgets/video/app_video_player.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/files/files_api.dart';
import '../workout_models.dart';

// Los archivos del trabajo dentro de la app, como eAuction 2.0 (Luis, 8-Dic: «se deberían poder ver dentro de la aplicación»):
// - fotos y videos en el visor (`AppViewerScaffold`), con compartir, y deslizando al siguiente del mismo tipo, como
//   `workout_screen.dart:_openMedia` de eAuction. La foto con zoom; el video con el reproductor de eAuction (`AppVideoPlayer`);
// - los audios, en la lista con su reproductor, como la hoja de notas de voz de eAuction (`video_player` también suena audio).

// Abre una foto o un video en el visor, con los demás de su tipo para deslizar.
Future<void> openWorkoutMedia(BuildContext context, {required List<WorkoutMedia> media, required WorkoutMedia file}) {
  final sameKind = [
    for (final other in media)
      if (other.kind == file.kind) other,
  ];
  return Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          WorkoutMediaViewer(files: sameKind, initialIndex: sameKind.indexOf(file).clamp(0, sameKind.length)),
    ),
  );
}

class WorkoutMediaViewer extends ConsumerStatefulWidget {
  const WorkoutMediaViewer({super.key, required this.files, this.initialIndex = 0});

  final List<WorkoutMedia> files;
  final int initialIndex;

  @override
  ConsumerState<WorkoutMediaViewer> createState() => _WorkoutMediaViewerState();
}

class _WorkoutMediaViewerState extends ConsumerState<WorkoutMediaViewer> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;
  final _players = <int, GlobalKey<AppVideoPlayerState>>{};
  bool _sharing = false;

  GlobalKey<AppVideoPlayerState> _player(int index) => _players.putIfAbsent(index, GlobalKey<AppVideoPlayerState>.new);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  WorkoutMedia get _file => widget.files[_index];

  String _title(AppLocalizations l10n) => _file.kind == MediaKind.video ? l10n.galleryVideo : l10n.galleryPhoto;

  void _go(int step) => _pages.animateToPage(_index + step, duration: AppDuration.page, curve: Curves.easeOutCubic);

  Future<void> _share(Rect origin) async {
    setState(() => _sharing = true);
    await shareRemoteFile(context, ref, url: _file.url, title: _title(AppLocalizations.of(context)), origin: origin);
    if (mounted) setState(() => _sharing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final total = widget.files.length;
    return AppViewerScaffold(
      title: _title(l10n),
      subtitle: total > 1 ? l10n.pagerCount(_index + 1, total) : null,
      shareTooltip: l10n.viewerShare,
      sharing: _sharing,
      onShare: _share,
      body: Column(
        children: [
          Expanded(
            child: AppPager(
              controller: _pages,
              itemCount: total,
              onPageChanged: (index) {
                _player(_index).currentState?.pause();
                setState(() => _index = index);
              },
              itemBuilder: (context, index) {
                final file = widget.files[index];
                if (file.kind == MediaKind.video) {
                  return Center(
                    child: AppVideoPlayer(
                      key: _player(index),
                      source: file.url,
                      title: l10n.galleryVideo,
                      onOpenElsewhere: () => launchUrl(Uri.parse(file.url), mode: LaunchMode.externalApplication),
                    ),
                  );
                }
                return InteractiveViewer(
                  maxScale: 5,
                  child: Center(child: AppNetworkImage(file.url, fit: BoxFit.contain, background: false)),
                );
              },
            ),
          ),
          if (total > 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.l, vertical: AppSpace.s),
              child: Row(
                children: [
                  AppIconButton(
                    icon: Icons.chevron_left_rounded,
                    semanticLabel: l10n.pagerPrevious,
                    onPressed: _index > 0 ? () => _go(-1) : null,
                  ),
                  Expanded(
                    child: Text(
                      l10n.pagerCount(_index + 1, total),
                      textAlign: TextAlign.center,
                      style: AppText.link.copyWith(color: colors.primary),
                    ),
                  ),
                  AppIconButton(
                    icon: Icons.chevron_right_rounded,
                    semanticLabel: l10n.pagerNext,
                    onPressed: _index < total - 1 ? () => _go(1) : null,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// Comparte el archivo entero, como eAuction (`viewer_actions.dart:shareRemoteFile`): se baja a la carpeta temporal y se
// manda con el título. En el iPad, la ventana se ancla en `origin`.
Future<void> shareRemoteFile(
  BuildContext context,
  WidgetRef ref, {
  required String url,
  required String title,
  required Rect origin,
}) async {
  final l10n = AppLocalizations.of(context);
  try {
    final name = Uri.parse(url).pathSegments.lastOrNull ?? 'archivo';
    final folder = await getTemporaryDirectory();
    final path = '${folder.path}/$name';
    await ref.read(storageDioProvider).download(url, path);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(path)], text: title, subject: title, sharePositionOrigin: origin),
    );
  } catch (error) {
    debugPrint('shareRemoteFile => $error');
    if (context.mounted) showAppToast(context, l10n.viewerShareFailed);
  }
}

// Los audios del trabajo en una hoja, desde «Todo»: la misma lista de la pestaña Audios.
Future<void> showWorkoutAudiosSheet(BuildContext context, List<WorkoutMedia> audios) => showAppSheet<void>(
  context: context,
  builder: (_) => AppSheetBody(
    title: AppLocalizations.of(context).galleryAudios(audios.length),
    leading: const AppSheetIcon(Icons.graphic_eq_rounded),
    children: [WorkoutAudioList(files: audios)],
  ),
);

// Los audios en dos grupos, «durante» y «después» (maqueta 2.1, cuadro 3), cada uno con su reproductor: suena uno a la vez.
// Como la hoja de notas de voz de eAuction (`voice_notes_sheet.dart`), con `AppAudioRow`.
class WorkoutAudioList extends StatefulWidget {
  const WorkoutAudioList({super.key, required this.files, this.tagOf, this.newestFirst = false, this.onPlay});

  final List<WorkoutMedia> files;
  // La etiqueta de quién lo ve, debajo del nombre.
  final Widget Function(WorkoutMedia file)? tagOf;
  // El visor en vivo (fase 7): todas son de durante, en un solo grupo sin título y con la más nueva arriba; el número sigue siendo el
  // del orden en que se grabaron.
  final bool newestFirst;
  final void Function(WorkoutMedia file)? onPlay;

  @override
  State<WorkoutAudioList> createState() => _WorkoutAudioListState();
}

class _WorkoutAudioListState extends State<WorkoutAudioList> {
  final _players = <String, VideoPlayerController>{};
  final _failed = <String>{};
  String? _current;

  @override
  void initState() {
    super.initState();
    _syncPlayers();
  }

  // Una nota que termina de subir aparece en la lista: lleva su reproductor. La que se quitó, suelta el suyo.
  @override
  void didUpdateWidget(WorkoutAudioList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPlayers();
  }

  void _syncPlayers() {
    final urls = {for (final file in widget.files) file.url};
    for (final url in _players.keys.where((url) => !urls.contains(url)).toList()) {
      final player = _players.remove(url)!..removeListener(_changed);
      WidgetsBinding.instance.addPostFrameCallback((_) => player.dispose());
      _failed.remove(url);
      if (_current == url) _current = null;
    }
    for (final file in widget.files) {
      if (_players.containsKey(file.url)) continue;
      final player = VideoPlayerController.networkUrl(Uri.parse(file.url));
      _players[file.url] = player;
      player.addListener(_changed);
      player.initialize().catchError((Object error) {
        debugPrint('WorkoutAudioList.initialize => $error');
        if (mounted) setState(() => _failed.add(file.url));
      });
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final player in _players.values) {
      player
        ..removeListener(_changed)
        ..dispose();
    }
    super.dispose();
  }

  Future<void> _toggle(String key) async {
    final player = _players[key];
    if (player == null || !player.value.isInitialized) return;
    if (player.value.isPlaying) return player.pause();
    for (final other in _players.values) {
      if (other.value.isPlaying) await other.pause();
    }
    final value = player.value;
    if (value.position >= value.duration - const Duration(milliseconds: 150)) await player.seekTo(Duration.zero);
    setState(() => _current = key);
    await player.play();
  }

  static String _clock(Duration duration) {
    final seconds = duration.inSeconds;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final during = widget.files.where((file) => file.during).toList();
    final after = widget.files.where((file) => !file.during).toList();
    var number = widget.newestFirst ? widget.files.length + 1 : 0;
    Widget row(WorkoutMedia file) {
      final name = l10n.galleryVoiceNote(widget.newestFirst ? --number : ++number);
      final value = _players[file.url]?.value;
      final ready = value != null && value.isInitialized;
      final failed = _failed.contains(file.url);
      final current = _current == file.url && ready;
      final playing = ready && value.isPlaying;
      final duration = ready ? value.duration : Duration.zero;
      final time = !ready
          ? (failed ? '' : '—:——')
          : current && value.position > Duration.zero
          ? '${_clock(value.position)} / ${_clock(duration)}'
          : _clock(duration);
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.s),
        child: AppAudioRow(
          title: name,
          time: time,
          playLabel: playing ? l10n.videoPause : l10n.videoPlay,
          playing: playing,
          current: current,
          loading: !ready && !failed,
          progress: current && duration > Duration.zero
              ? value.position.inMilliseconds / duration.inMilliseconds
              : null,
          onPlay: ready
              ? () {
                  widget.onPlay?.call(file);
                  unawaited(_toggle(file.url));
                }
              : null,
          status: widget.tagOf?.call(file),
          detail: failed ? l10n.voicePlayFailed : null,
        ),
      );
    }

    Widget group(String title, List<WorkoutMedia> list) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title.toUpperCase(), style: AppText.label.copyWith(color: colors.muted)),
        const SizedBox(height: AppSpace.s),
        for (final file in list) row(file),
        const SizedBox(height: AppSpace.s),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.newestFirst) for (final file in widget.files) row(file),
        if (!widget.newestFirst && during.isNotEmpty) group(l10n.galleryAudioDuring, during),
        if (!widget.newestFirst && after.isNotEmpty) group(l10n.galleryAudioAfter, after),
      ],
    );
  }
}
