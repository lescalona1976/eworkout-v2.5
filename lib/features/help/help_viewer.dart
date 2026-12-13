import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../design/tokens.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_button_pair.dart';
import '../../design/widgets/app_menu.dart';
import '../../design/widgets/app_message.dart';
import '../../design/widgets/app_pager.dart';
import '../../design/widgets/app_sheet.dart';
import '../../design/widgets/app_spinner.dart';
import '../../design/widgets/app_text_fit.dart';
import '../../design/widgets/app_viewer_scaffold.dart';
import '../../design/widgets/video/app_video_player.dart';
import '../../l10n/app_localizations.dart';
import 'help_models.dart';
import 'help_providers.dart';

// La ayuda «?» (maqueta de la ayuda, entrega 1, aprobada por Luis el 9-Dic con sus cuatro recomendaciones):
// - el visor (`AppViewerScaffold`) abre en el video de la pantalla, que arranca solo; se desliza a los demás, con
//   «Anterior», «Todas» y «Siguiente» abajo (cuadro 2);
// - al terminar, se detiene y ofrece el siguiente, con «Ver otra vez» (cuadro 3; la 2.3.1 pasaba sola);
// - «Todas» abre el índice en hoja (cuadro 4); Tendencias, sin video propio, abre con el índice;
// - sin señal, la lista guardada se abre igual y el video pide internet (cuadro 5); la primera vez, AppSpinner (cuadro 6).
// Compartir manda el enlace del video: bajar un video de 50 MB para compartirlo no tiene sentido.
Future<void> openHelp(BuildContext context, HelpTopic topic) =>
    Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => HelpViewer(topic: topic)));

class HelpViewer extends ConsumerWidget {
  const HelpViewer({super.key, required this.topic});

  final HelpTopic topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final help = ref.watch(helpProvider);
    final list = help.value;
    if (list != null && list.items.isNotEmpty) return _HelpPages(list: list, topic: topic);
    return AppViewerScaffold(
      title: l10n.help,
      subtitle: help.isLoading ? l10n.helpLoading : null,
      shareTooltip: l10n.viewerShare,
      onShare: null,
      body: Center(
        child: help.isLoading
            ? const AppSpinner(size: AppSpinnerSize.large)
            : Padding(
                padding: const EdgeInsets.all(AppSpace.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppMessage(text: l10n.helpListFailed),
                    const SizedBox(height: AppSpace.l),
                    AppButton(
                      label: l10n.retry,
                      icon: Icons.refresh_rounded,
                      onPressed: () => ref.read(helpProvider.notifier).retry(),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _HelpPages extends StatefulWidget {
  const _HelpPages({required this.list, required this.topic});

  final HelpList list;
  final HelpTopic topic;

  @override
  State<_HelpPages> createState() => _HelpPagesState();
}

class _HelpPagesState extends State<_HelpPages> {
  late int _index = widget.list.indexOf(widget.topic);
  late final _pages = PageController(initialPage: _index);
  final _players = <int, GlobalKey<AppVideoPlayerState>>{};
  // El video que terminó: lleva encima la tarjeta del siguiente.
  int? _ended;

  List<HelpItem> get _items => widget.list.items;

  GlobalKey<AppVideoPlayerState> _player(int index) => _players.putIfAbsent(index, GlobalKey<AppVideoPlayerState>.new);

  @override
  void initState() {
    super.initState();
    // Sin video propio (Tendencias): el índice, para elegir.
    if (widget.topic.idHelp == null) WidgetsBinding.instance.addPostFrameCallback((_) => _showIndex());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  String get _language => Localizations.localeOf(context).languageCode;

  void _go(int index) {
    if (index < 0 || index >= _items.length) return;
    _pages.animateToPage(index, duration: AppDuration.page, curve: Curves.easeOutCubic);
  }

  void _changed(int index) {
    _player(_index).currentState?.pause();
    setState(() {
      _index = index;
      _ended = null;
    });
    _player(index).currentState?.play();
  }

  Future<void> _share(Rect origin) async {
    final item = _items[_index];
    final title = item.title(_language);
    await SharePlus.instance.share(
      ShareParams(
        text: '$title\n${widget.list.videoUrl(item, _language)}',
        subject: title,
        sharePositionOrigin: origin,
      ),
    );
  }

  Future<void> _showIndex() async {
    final picked = await showAppSheet<int>(
      context: context,
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext);
        final colors = sheetContext.colors;
        return AppSheetBody(
          title: l10n.helpIndexTitle,
          message: l10n.helpIndexHint,
          leading: const AppSheetIcon(Icons.format_list_bulleted_rounded),
          children: [
            AppMenuGroup(
              children: [
                for (var i = 0; i < _items.length; i++)
                  AppMenuRow(
                    icon: i == _index ? Icons.play_arrow_rounded : Icons.movie_outlined,
                    label: _items[i].title(_language),
                    value: i == _index ? l10n.helpWatching : null,
                    trailing: i == _index ? Icon(Icons.check_rounded, color: colors.primary) : null,
                    onTap: () => Navigator.of(sheetContext).pop(i),
                  ),
              ],
            ),
          ],
        );
      },
    );
    if (picked == null || !mounted) return;
    if (picked == _index) {
      setState(() => _ended = null);
      await _player(_index).currentState?.replay();
    } else {
      _pages.jumpToPage(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = _items.length;
    // Con la letra grande del teléfono, los tres no caben en un renglón: «Todas» baja al suyo.
    final large = hasLargeText(context);
    final previous = AppButton(
      label: l10n.helpPrevious,
      icon: Icons.chevron_left_rounded,
      variant: AppButtonVariant.outline,
      size: AppButtonSize.compact,
      onPressed: _index > 0 ? () => _go(_index - 1) : null,
    );
    final all = AppButton(
      label: l10n.helpAll,
      icon: Icons.format_list_bulleted_rounded,
      variant: AppButtonVariant.outline,
      size: AppButtonSize.compact,
      onPressed: _showIndex,
    );
    final next = AppButton(
      label: l10n.helpNext,
      icon: Icons.chevron_right_rounded,
      variant: AppButtonVariant.outline,
      size: AppButtonSize.compact,
      onPressed: _index < total - 1 ? () => _go(_index + 1) : null,
    );
    return AppViewerScaffold(
      title: _items[_index].title(_language),
      subtitle: l10n.helpCount(_index + 1, total),
      shareTooltip: l10n.viewerShare,
      onShare: _share,
      body: Column(
        children: [
          Expanded(
            child: AppPager(
              controller: _pages,
              itemCount: total,
              onPageChanged: _changed,
              itemBuilder: (context, index) {
                final url = widget.list.videoUrl(_items[index], _language);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Center(
                        child: AppVideoPlayer(
                          key: _player(index),
                          source: url,
                          title: _items[index].title(_language),
                          // Solo el de la pantalla arranca al abrir; los demás, al llegar a ellos (`_changed`).
                          autoplay: index == _index,
                          failedMessage: l10n.helpNeedsInternet,
                          onEnded: () {
                            if (mounted && index == _index) setState(() => _ended = index);
                          },
                          onOpenElsewhere: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
                        ),
                      ),
                      if (_ended == index)
                        _NextCard(
                          next: index + 1 < total ? _items[index + 1].title(_language) : null,
                          onReplay: () {
                            setState(() => _ended = null);
                            _player(index).currentState?.replay();
                          },
                          onNext: () => _go(index + 1),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.s, AppSpace.l, AppSpace.m),
            child: large
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(child: previous),
                          const SizedBox(width: AppSpace.s),
                          Expanded(child: next),
                        ],
                      ),
                      const SizedBox(height: AppSpace.s),
                      all,
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: previous),
                      const SizedBox(width: AppSpace.s),
                      Expanded(child: all),
                      const SizedBox(width: AppSpace.s),
                      Expanded(child: next),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Al terminar (cuadro 3): el siguiente con su título, «Ver otra vez» y «Siguiente». En el último, solo «Ver otra vez».
class _NextCard extends StatelessWidget {
  const _NextCard({required this.next, required this.onReplay, required this.onNext});

  final String? next;
  final VoidCallback onReplay;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final next = this.next;
    final replay = AppButton(
      label: l10n.helpReplay,
      icon: Icons.replay_rounded,
      variant: AppButtonVariant.outline,
      onPressed: onReplay,
    );
    return Padding(
      padding: const EdgeInsets.all(AppSpace.m),
      child: Material(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.m),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (next != null) ...[
                Text(l10n.helpNext, style: AppText.label.copyWith(color: colors.muted)),
                AppWordText(next, style: AppText.title.copyWith(color: colors.ink)),
                const SizedBox(height: AppSpace.m),
              ],
              if (next == null)
                replay
              else
                AppButtonPair(
                  gap: AppSpace.s,
                  secondary: replay,
                  primary: AppButton(label: l10n.helpNext, icon: Icons.play_arrow_rounded, onPressed: onNext),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
