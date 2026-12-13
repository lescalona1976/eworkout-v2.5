import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../app/config.dart';
import '../../app/router.dart';
import '../../core/session/session_controller.dart';
import '../../core/storage/preferences.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_language_switch.dart';
import '../../design/widgets/app_link_button.dart';
import '../../design/widgets/app_logo.dart';
import '../../design/widgets/app_pager.dart';
import '../../design/widgets/app_spinner.dart';
import '../../design/widgets/app_switch.dart';
import '../../design/widgets/app_text_fit.dart';
import '../../l10n/app_localizations.dart';

// La bienvenida (maqueta 5), la de eAuction (`onboarding_screen.dart`): los 7 videos de la 2.3.1. Sale en cada arranque mientras
// esté encendida; «Saltar» sale; en la última, «Empezar». Sin «?»: la bienvenida es la ayuda (Luis, 7-Dic).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;

  static const _count = AppConfig.onboardingVideoCount;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _exit() => context.go(AppRoutes.afterWelcome(ref.read(sessionProvider).status));

  void _next() {
    if (_index >= _count - 1) return _exit();
    _pages.nextPage(duration: AppDuration.page, curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(localeProvider).languageCode;
    final isLast = _index == _count - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppPalette.night,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.s, AppSpace.m, AppSpace.s),
                child: Row(
                  children: [
                    const AppHeaderLogo(),
                    const SizedBox(width: AppSpace.s),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: AppWordText(
                          l10n.welcomeTitle,
                          style: AppText.barTitle.copyWith(color: AppPalette.white),
                        ),
                      ),
                    ),
                    AppLanguageSwitch(
                      languageCode: language,
                      semanticLabel: l10n.languageLabel,
                      onDark: true,
                      onChanged: (code) => ref.read(localeProvider.notifier).select(code),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
                  // El recuadro toma la proporción del video y se centra: el video entra completo, sin recortes (el texto va
                  // grabado abajo), en cualquier pantalla.
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: AppConfig.onboardingVideoAspectRatio,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        child: ColoredBox(
                          color: AppPalette.black,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              AppPager(
                                controller: _pages,
                                itemCount: _count,
                                onPageChanged: (index) => setState(() => _index = index),
                                itemBuilder: (context, index) => OnboardingVideo(
                                  // Con otro idioma, otro video: la llave obliga a cargarlo de nuevo.
                                  key: ValueKey('$language-$index'),
                                  url: AppConfig.onboardingVideoUrl(index, language),
                                  active: index == _index,
                                ),
                              ),
                              Positioned(
                                top: AppSpace.s,
                                right: AppSpace.s,
                                child: AppCounterChip(text: l10n.pageCount(_index + 1, _count)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.m),
                child: AppPageDots(count: _count, index: _index),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
                child: AppSwitchRow(
                  label: l10n.showOnStartup,
                  value: ref.watch(onboardingEnabledProvider),
                  onDark: true,
                  onChanged: (value) => ref.read(onboardingEnabledProvider.notifier).set(value),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.s, AppSpace.xs, AppSpace.l, AppSpace.l),
                child: Row(
                  children: [
                    AppLinkButton(label: l10n.skip, onDark: true, onPressed: _exit),
                    const Spacer(),
                    AppButton(
                      label: isLast ? l10n.getStarted : l10n.next,
                      variant: AppButtonVariant.light,
                      // Siguiente lleva la flecha después del texto; Empezar, el check (eAuction).
                      icon: isLast ? Icons.check_rounded : null,
                      trailingIcon: isLast ? null : Icons.chevron_right_rounded,
                      expand: false,
                      onPressed: _next,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Un video de la bienvenida: corre solo, sin sonido y en bucle, porque sale en cada arranque, y no corta la música del teléfono.
// Nada lee el video antes de que termine de cargar (eAuction).
class OnboardingVideo extends StatefulWidget {
  const OnboardingVideo({super.key, required this.url, required this.active});

  final String url;
  final bool active;

  @override
  State<OnboardingVideo> createState() => _OnboardingVideoState();
}

class _OnboardingVideoState extends State<OnboardingVideo> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.url),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _controller = controller;
    try {
      await controller.initialize();
      await controller.setVolume(0);
      await controller.setLooping(true);
      if (!mounted) return;
      if (widget.active) await controller.play();
      if (mounted) setState(() => _ready = true);
    } catch (error) {
      debugPrint('OnboardingVideo ${widget.url} => $error');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void didUpdateWidget(OnboardingVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    final controller = _controller;
    if (!_ready || controller == null) return;
    if (widget.active && !controller.value.isPlaying) {
      controller.seekTo(Duration.zero);
      controller.play();
    } else if (!widget.active && controller.value.isPlaying) {
      controller.pause();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (_failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Text(
            AppLocalizations.of(context).videoUnavailable,
            textAlign: TextAlign.center,
            style: AppText.small.copyWith(color: AppPalette.onDarkSoft),
          ),
        ),
      );
    }
    if (!_ready || controller == null) {
      return const Center(
        child: AppSpinner(size: AppSpinnerSize.large, color: AppPalette.white),
      );
    }
    return FittedBox(
      fit: BoxFit.contain,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: controller.value.size.width,
        height: controller.value.size.height,
        child: VideoPlayer(controller),
      ),
    );
  }
}
