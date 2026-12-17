import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:eworkout/design/theme.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// El armador de los videos de la ayuda y la bienvenida (Luis, 16-Dic): pinta cada cuadro con los colores, la letra y los íconos de
// la 2.5 y lo guarda en PNG; `ffmpeg` los une con la música. Usa las pantallas de `capture_profile_test.dart`. No es una prueba:
// `SHOTS=<capturas> FRAMES=<salida> VIDEO=welcome<0-6>_es|profile_es fvm flutter test tool/video/render_test.dart`.
final _env = Platform.environment;
final _shots = _env['SHOTS'] ?? 'build/video_shots';
final _frames = _env['FRAMES'] ?? 'build/video_frames';
final _video = _env['VIDEO'] ?? 'profile_es';
// Fondo de la bienvenida, y para comparar: `STILL=<segundo>` pinta un solo cuadro con cada fondo de `BGS` (separados por coma).
String? _background = _env['BG'];
final _still = double.tryParse(_env['STILL'] ?? '');
final _stillBackgrounds = (_env['BGS'] ?? 'night').split(',');
const _fps = 30;
const _shotSize = Size(1170, 2532);

Future<void> _loadFonts() async {
  final poppins = FontLoader('Poppins');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    poppins.addFont(rootBundle.load('assets/fonts/Poppins-$weight.ttf'));
  }
  await poppins.load();
  const sdk = '.fvm/flutter_sdk/bin/cache/artifacts/material_fonts';
  await (FontLoader(
    'MaterialIcons',
  )..addFont(File('$sdk/MaterialIcons-Regular.otf').readAsBytes().then(ByteData.sublistView))).load();
}

// El estilo C (Luis, 16-Dic): la ilustración en gris y sepia, oscura, con el velo de la marca. La matriz es la de
// `grayscale(.85) brightness(.55) sepia(.35)` de la maqueta en HTML.
Widget styleC(String asset) => Stack(
  fit: StackFit.expand,
  children: [
    ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        0.1766, 0.3976, 0.0434, 0, 0, //
        0.1165, 0.4315, 0.0410, 0, 0, //
        0.1051, 0.3424, 0.0904, 0, 0, //
        0, 0, 0, 1, 0,
      ]),
      child: Image.asset(asset, fit: BoxFit.cover),
    ),
    const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x595C4300), Color(0x8C17130B), Color(0xEB17130B)],
          stops: [0, 0.45, 1],
        ),
      ),
    ),
  ],
);

// Las 10 ilustraciones; la ayuda las rota por el número del video.
const helpBackgrounds = ['bg_11', 'bg_16', 'bg_24', 'bg_29', 'bg_30', 'bg_31', 'bg_43', 'bg_48', 'bg_50', 'bg_54'];

double _ease(double x) => Curves.easeInOutCubic.transform(x.clamp(0.0, 1.0));
double _span(double t, double from, double to) => ((t - from) / (to - from)).clamp(0.0, 1.0);

// Un paso de la ayuda: la pantalla, el letrero y, si hay, dónde toca la mano. `after` es la pantalla que queda tras el toque.
class HelpStep {
  const HelpStep({
    required this.image,
    required this.caption,
    required this.seconds,
    this.after,
    this.tap,
    this.focus,
    this.mark,
    this.zoom = 1,
  });

  final String image;
  final String? after;
  final String caption;
  final double seconds;
  final String? tap;
  // El centro del acercamiento, en píxeles de la captura; sin él, el toque.
  final Offset? focus;
  // O el nombre de una marca de la captura (`points.json`).
  final String? mark;
  final double zoom;
}

// La geometría del teléfono dentro del escenario, sin acercar.
const _stage = Rect.fromLTWH(0, 66, 360, 420);
const _phoneHeight = 404.0;
const _bezel = 7.0;
final _screenHeight = _phoneHeight - _bezel * 2;
final _screenWidth = _screenHeight * _shotSize.width / _shotSize.height;
final _phone = Rect.fromCenter(center: _stage.center, width: _screenWidth + _bezel * 2, height: _phoneHeight);
final _screen = _phone.deflate(_bezel);

Offset _onScreen(Offset shotPixel) => Offset(
  _screen.left + shotPixel.dx / _shotSize.width * _screen.width,
  _screen.top + shotPixel.dy / _shotSize.height * _screen.height,
);

class _Camera {
  const _Camera(this.center, this.zoom);
  final Offset center;
  final double zoom;

  // Lleva un punto del escenario sin acercar al escenario acercado.
  Offset map(Offset p) => _stage.center + (p - center) * zoom;

  static _Camera lerp(_Camera a, _Camera b, double k) =>
      _Camera(Offset.lerp(a.center, b.center, k)!, ui.lerpDouble(a.zoom, b.zoom, k)!);
}

class HelpVideo extends StatelessWidget {
  const HelpVideo({
    super.key,
    required this.t,
    required this.title,
    required this.intro,
    required this.steps,
    required this.taps,
    required this.images,
    required this.background,
    this.overline = 'AYUDA',
  });

  static const introSeconds = 2.4;
  static const outroSeconds = 1.4;

  final double t;
  final String title;
  final String intro;
  final List<HelpStep> steps;
  final Map<String, Offset> taps;
  final Map<String, ImageProvider> images;
  final String background;
  final String overline;

  double get total => introSeconds + steps.fold(0.0, (sum, step) => sum + step.seconds) + outroSeconds;

  _Camera _cameraOf(HelpStep step) {
    if (step.zoom == 1) return _Camera(_stage.center, 1);
    final focus = _onScreen(step.focus ?? taps[step.mark ?? step.tap]!);
    final zoom = step.zoom;
    final c = _stage.center;
    // El punto va al centro, pero el teléfono acercado siempre llena el escenario: sin vacíos arriba ni abajo.
    var y = focus.dy;
    const margin = 6.0;
    if (c.dy + (_phone.top - y) * zoom > _stage.top + margin) y = _phone.top - (_stage.top + margin - c.dy) / zoom;
    if (c.dy + (_phone.bottom - y) * zoom < _stage.bottom - margin) {
      y = _phone.bottom - (_stage.bottom - margin - c.dy) / zoom;
    }
    // A lo ancho, centrado si cabe; si no, hacia el punto sin dejar vacíos a los lados.
    var x = _phone.center.dx;
    if (_phone.width * zoom > _stage.width) {
      x = focus.dx;
      if (c.dx + (_phone.left - x) * zoom > _stage.left) x = _phone.left - (_stage.left - c.dx) / zoom;
      if (c.dx + (_phone.right - x) * zoom < _stage.right) x = _phone.right - (_stage.right - c.dx) / zoom;
    }
    return _Camera(Offset(x, y), zoom);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // El paso de ahora y su tiempo propio.
    var start = introSeconds;
    var index = 0;
    while (index < steps.length - 1 && t >= start + steps[index].seconds) {
      start += steps[index].seconds;
      index++;
    }
    final step = steps[index];
    final local = t - start;
    final previous = index > 0 ? steps[index - 1] : null;
    // La mano: entra, toca y se queda; la pantalla cambia al tocar.
    const tapAt = 1.5;
    // Tras un toque que cambia de pantalla, la cámara va ya hacia el paso siguiente: si se quedara en el punto tocado, mostraría
    // una zona cualquiera (a veces en blanco) de la pantalla nueva.
    bool movesOn(HelpStep s) => s.tap != null && s.after != null;
    final next = index < steps.length - 1 ? steps[index + 1] : null;
    var camera = _Camera.lerp(
      previous == null ? _cameraOf(step) : (movesOn(previous) ? _cameraOf(step) : _cameraOf(previous)),
      _cameraOf(step),
      _ease(_span(local, 0, 0.7)),
    );
    if (movesOn(step) && next != null) {
      camera = _Camera.lerp(camera, _cameraOf(next), _ease(_span(local, tapAt + 0.5, tapAt + 1.3)));
    }
    final tapPoint = step.tap == null ? null : camera.map(_onScreen(taps[step.tap]!));
    final tapped = step.tap != null && local >= tapAt;
    final previousImage = previous?.after ?? previous?.image;
    String base;
    String? fadeFrom;
    double fade;
    if (tapped && step.after != null) {
      base = step.after!;
      fadeFrom = step.image;
      fade = _span(local, tapAt + 0.05, tapAt + 0.35);
    } else {
      base = step.image;
      fadeFrom = previousImage != step.image ? previousImage : null;
      fade = _span(local, 0, 0.35);
    }

    Widget screen(String name) => Image(image: images[name]!, fit: BoxFit.fill, gaplessPlayback: true);
    final phone = Positioned.fromRect(
      rect: Rect.fromPoints(camera.map(_phone.topLeft), camera.map(_phone.bottomRight)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.night,
          borderRadius: BorderRadius.circular(44 * camera.zoom),
          boxShadow: const [BoxShadow(color: AppPalette.shadow, blurRadius: 24, offset: Offset(0, 10))],
        ),
        child: Padding(
          padding: EdgeInsets.all(_bezel * camera.zoom),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(37 * camera.zoom),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (fadeFrom != null) screen(fadeFrom),
                Opacity(opacity: fadeFrom == null ? 1 : fade, child: screen(base)),
              ],
            ),
          ),
        ),
      ),
    );

    final hand = <Widget>[];
    if (tapPoint != null) {
      final enter = _ease(_span(local, 0.5, 1.3));
      final press = local >= tapAt && local < tapAt + 0.25 ? 0.86 : 1.0;
      // Si la pantalla cambia, la mano se va enseguida: sobre la pantalla nueva parecería tocar otra cosa.
      final leave = movesOn(step)
          ? 1 - _span(local, tapAt + 0.2, tapAt + 0.45)
          : 1 - _span(local, step.seconds - 0.45, step.seconds - 0.1);
      final position = Offset.lerp(tapPoint + const Offset(70, 110), tapPoint, enter)!;
      final ripple = _span(local, tapAt, tapAt + 0.7);
      if (ripple > 0 && ripple < 1) {
        final radius = 6 + 26 * ripple;
        hand.add(
          Positioned(
            left: tapPoint.dx - radius,
            top: tapPoint.dy - radius,
            width: radius * 2,
            height: radius * 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: colors.primary.withValues(alpha: 1 - ripple), width: 4),
                color: colors.primary.withValues(alpha: 0.25 * (1 - ripple)),
              ),
            ),
          ),
        );
      }
      // La punta del dedo del ícono queda en el punto tocado.
      hand.add(
        Positioned(
          left: position.dx - 20,
          top: position.dy - 6,
          child: Opacity(
            opacity: (enter * leave).clamp(0.0, 1.0),
            child: Transform.scale(
              scale: press,
              child: const Icon(
                Icons.touch_app,
                size: 54,
                color: AppPalette.white,
                shadows: [Shadow(color: AppPalette.shadow, blurRadius: 8, offset: Offset(0, 3))],
              ),
            ),
          ),
        ),
      );
    }

    final captionIn = _ease(_span(local, 0.1, 0.5));
    final introOut = 1 - _span(t, introSeconds - 0.5, introSeconds);
    final outroIn = _span(t, total - outroSeconds, total - outroSeconds + 0.5);

    return Stack(
      fit: StackFit.expand,
      children: [
        Transform.scale(scale: 1.02 + 0.07 * (t / total), child: styleC(background)),
        // El encabezado: el ícono de la app, «Ayuda» y el tema.
        Positioned(
          left: 20,
          top: 16,
          right: 20,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image.asset('assets/brand/app_icon.png', width: 38, height: 38),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(overline, style: AppText.overline.copyWith(color: AppPalette.gold)),
                  Text(title, style: AppText.barTitle.copyWith(color: AppPalette.white, letterSpacing: 0)),
                ],
              ),
            ],
          ),
        ),
        // El escenario: el teléfono y la mano, en coordenadas del lienzo, recortados al escenario.
        Positioned.fill(
          child: ClipRect(
            clipper: const _StageClip(),
            child: Stack(children: [phone, ...hand]),
          ),
        ),
        // El letrero dorado del paso, con su avance.
        Positioned(
          left: 16,
          right: 16,
          top: 498,
          child: Opacity(
            opacity: captionIn,
            child: Transform.translate(
              offset: Offset(0, 14 * (1 - captionIn)),
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [BoxShadow(color: AppPalette.barShadow, blurRadius: 12, offset: Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          Container(
                            margin: const EdgeInsets.only(right: 5),
                            width: i == index ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: colors.onPrimary.withValues(alpha: i == index ? 1 : 0.45),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      step.caption,
                      style: AppText.body.copyWith(color: colors.onPrimary, fontWeight: FontWeight.w600, height: 1.3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (introOut > 0)
          Opacity(
            opacity: introOut,
            child: _TitleCard(title: intro, background: background, overline: overline),
          ),
        if (outroIn > 0) Opacity(opacity: outroIn, child: const _EndCard()),
      ],
    );
  }
}

class _TrackPainter extends CustomPainter {
  const _TrackPainter(this.t);
  final double t;

  // Una pista ovalada (dos rectas y dos curvas), en el lienzo de 360 × 640.
  static Path _oval(Rect rect) => Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)));

  static void _draw(Canvas canvas, Path path, double progress, Paint paint) {
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rail = _oval(const Rect.fromLTRB(-20, 140, 380, 340));
    final inner = _oval(const Rect.fromLTRB(20, 170, 340, 310));
    _draw(
      canvas,
      rail,
      _ease(_span(t, 0, 3)),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = AppPalette.gold.withValues(alpha: 0.35)
        ..strokeWidth = 1.4,
    );
    _draw(
      canvas,
      inner,
      _ease(_span(t, 0.3, 3.7)),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = AppPalette.gold.withValues(alpha: 0.2)
        ..strokeWidth = 1,
    );
    final metric = rail.computeMetrics().first;
    final where = metric.getTangentForOffset(metric.length * ((t / 6) % 1))!.position;
    canvas.drawCircle(where, 4, Paint()..color = AppPalette.gold.withValues(alpha: 0.7));
  }

  @override
  bool shouldRepaint(_TrackPainter oldDelegate) => oldDelegate.t != t;
}

class _StageClip extends CustomClipper<Rect> {
  const _StageClip();

  @override
  Rect getClip(Size size) => _stage;

  @override
  bool shouldReclip(covariant CustomClipper<Rect> oldClipper) => false;
}

class _TitleCard extends StatelessWidget {
  const _TitleCard({required this.title, required this.background, required this.overline});
  final String title;
  final String background;
  final String overline;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        styleC(background),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset('assets/brand/app_icon.png', width: 96, height: 96),
                ),
                const SizedBox(height: 22),
                Text(overline, style: AppText.overline.copyWith(color: AppPalette.gold)),
                const SizedBox(height: 6),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppText.headline.copyWith(color: AppPalette.white, height: 1.2),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EndCard extends StatelessWidget {
  const _EndCard();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppPalette.launch,
    child: Center(child: Image.asset('assets/brand/logo_full.png', width: 190)),
  );
}

// Una ficha flotante junto al teléfono: un ícono de Karelis o uno de Material, en dorado.
class WelcomeChip {
  const WelcomeChip({this.asset, this.icon, required this.at});
  final String? asset;
  final IconData? icon;
  // Dónde flota, en el lienzo de 360 × 640.
  final Offset at;
}

// Un renglón de la última diapositiva: ícono, título y texto.
class WelcomeRow {
  const WelcomeRow({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;
}

// Una diapositiva de la bienvenida: el teléfono con pantallas de la 2.5 sobre el fondo del acceso, sus fichas, el título y la
// seña de deslizar. Sin teléfono, los renglones (la última).
class WelcomeSlide extends StatelessWidget {
  const WelcomeSlide({
    super.key,
    required this.t,
    required this.total,
    required this.title,
    this.body,
    this.screens = const [],
    this.chips = const [],
    this.rows = const [],
    this.last = false,
    this.lines = const [],
    this.background = 'night',
  });

  final double t;
  final double total;
  final String title;
  final String? body;
  final List<ImageProvider> screens;
  final List<WelcomeChip> chips;
  final List<WelcomeRow> rows;
  final bool last;
  // Los textos que van saliendo, uno tras otro y en lugar del anterior (sin voz, Luis 16-Dic).
  final List<String> lines;
  // El fondo: `night` (oscuro de la marca), `cream` (el claro de la app) o la ruta de una ilustración.
  final String background;

  bool get _light => background == 'cream';
  Color get _ink => _light ? AppPalette.night : AppPalette.white;
  Color get _soft => _light ? const Color(0xFF4A4335) : AppPalette.onDarkSoft;

  Widget _backdrop() => switch (background) {
    'night' => const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3A2C0E), AppPalette.night, Color(0xFF0C0A06)],
          stops: [0, 0.55, 1],
        ),
      ),
    ),
    'cream' => const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFDEA0), Color(0xFFFFF8EE), Color(0xFFFFF8EE)],
          stops: [0, 0.5, 1],
        ),
      ),
    ),
    _ => styleC(background),
  };

  Widget _tile(Widget child, {double size = 54}) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.2),
    decoration: BoxDecoration(
      color: AppPalette.white,
      borderRadius: BorderRadius.circular(size * 0.3),
      boxShadow: const [BoxShadow(color: AppPalette.shadow, blurRadius: 14, offset: Offset(0, 6))],
    ),
    child: child,
  );

  Widget _chipChild(WelcomeChip chip) =>
      chip.asset != null ? Image.asset(chip.asset!) : FittedBox(child: Icon(chip.icon, color: AppPalette.gold));

  // Cuándo sale cada texto: a partes iguales, como las pantallas.
  double get _lineSlot => (total - 1.6) / lines.length;

  Widget _lines() {
    final index = ((t - 1.6) / _lineSlot).floor().clamp(0, lines.length - 1);
    final from = 1.6 + _lineSlot * index;
    final enter = _ease(_span(t, from, from + 0.5));
    final leave = index == lines.length - 1 ? 1.0 : 1 - _ease(_span(t, from + _lineSlot - 0.35, from + _lineSlot));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: (enter * leave).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(18 * (1 - enter), 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(margin: const EdgeInsets.only(top: 12), width: 28, height: 3, color: AppPalette.gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    lines[index],
                    style: AppText.title.copyWith(color: _soft, fontWeight: FontWeight.w500, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // El avance de los textos.
        Row(
          children: [
            for (var i = 0; i < lines.length; i++)
              Container(
                margin: const EdgeInsets.only(right: 5),
                width: i == index ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == index ? AppPalette.gold : _soft.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final phoneIn = _ease(_span(t, 0.2, 1.2));
    final titleIn = _ease(_span(t, rows.isEmpty ? 0.9 : 0.3, rows.isEmpty ? 1.7 : 1.1));
    final bodyIn = _ease(_span(t, 1.5, 2.3));
    final hintIn = _span(t, math.min(7.5, total * 0.55), math.min(8.3, total * 0.55 + 0.8));
    final bob = math.sin(t / 4 * 2 * math.pi) * 4;
    const phoneHeight = 360.0;
    const phoneWidth = (phoneHeight - 14) * 1170 / 2532 + 14;
    final scale = 1.02 + 0.07 * (t / total);
    // Las pantallas se relevan a partes iguales, con un fundido corto.
    final slot = screens.isEmpty ? 1.0 : (total - 1.5) / screens.length;
    final current = screens.isEmpty ? 0 : ((t - 1.0) / slot).floor().clamp(0, screens.length - 1);
    final fade = current == 0 ? 1.0 : _ease(_span(t, 1.0 + slot * current, 1.0 + slot * current + 0.45));

    final children = <Widget>[Transform.scale(scale: scale, child: _backdrop())];
    // La última, sin teléfono: el fondo más oscuro para leer los renglones.
    if (rows.isNotEmpty) children.add(const ColoredBox(color: Color(0x59000000)));
    // La pista dorada que se dibuja detrás del teléfono y un punto que le da la vuelta, como en la maqueta.
    if (screens.isNotEmpty) {
      children.add(Positioned.fill(child: CustomPaint(painter: _TrackPainter(t))));
    }
    if (screens.isNotEmpty) {
      children.addAll([
        // El brillo dorado detrás del teléfono.
        Positioned(
          left: 180 - 190,
          top: 60,
          width: 380,
          height: 380,
          child: Opacity(
            opacity: phoneIn,
            child: const DecoratedBox(
              decoration: BoxDecoration(gradient: RadialGradient(colors: [Color(0x66DAA520), Color(0x00DAA520)])),
            ),
          ),
        ),
        Positioned(
          left: 180 - phoneWidth / 2,
          top: 56 + 40 * (1 - phoneIn) + bob,
          width: phoneWidth,
          height: phoneHeight,
          child: Opacity(
            opacity: phoneIn,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppPalette.night,
                borderRadius: BorderRadius.circular(42),
                border: Border.all(color: AppPalette.onDarkLine, width: 1),
                boxShadow: const [BoxShadow(color: AppPalette.shadow, blurRadius: 30, offset: Offset(0, 16))],
              ),
              child: Padding(
                padding: const EdgeInsets.all(7),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(35),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (current > 0) Image(image: screens[current - 1], fit: BoxFit.fill, gaplessPlayback: true),
                      Opacity(
                        opacity: fade,
                        child: Image(image: screens[current], fit: BoxFit.fill, gaplessPlayback: true),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        // Las fichas: aparecen una tras otra y flotan a destiempo del teléfono.
        for (final (i, chip) in chips.indexed)
          Builder(
            builder: (context) {
              final pop = Curves.easeOutBack.transform(_span(t, 1.3 + i * 0.6, 1.9 + i * 0.6));
              final float = math.sin((t + i * 1.3) / 3 * 2 * math.pi) * 5;
              return Positioned(
                left: chip.at.dx - 27,
                top: chip.at.dy - 27 + float,
                child: Opacity(
                  opacity: pop.clamp(0.0, 1.0),
                  child: Transform.scale(scale: pop, child: _tile(_chipChild(chip))),
                ),
              );
            },
          ),
      ]);
    }

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: titleIn,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - titleIn)),
            child: Text(title, style: AppText.headline.copyWith(color: _ink, height: 1.15)),
          ),
        ),
        if (lines.isNotEmpty) ...[const SizedBox(height: 12), _lines()],
        if (body != null) ...[
          const SizedBox(height: 10),
          Opacity(
            opacity: bodyIn,
            child: Transform.translate(
              offset: Offset(0, 12 * (1 - bodyIn)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(margin: const EdgeInsets.only(top: 10), width: 28, height: 3, color: AppPalette.gold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(body!, style: AppText.body.copyWith(color: _soft, height: 1.35)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
    children.add(Positioned(left: 28, right: 28, top: rows.isEmpty ? 452 : 96, child: text));

    // La última: los renglones entran uno tras otro.
    for (final (i, row) in rows.indexed) {
      final rowIn = _ease(_span(t, 1.2 + i * 1.4, 1.9 + i * 1.4));
      children.add(
        Positioned(
          left: 28,
          right: 28,
          top: 188 + i * 136.0,
          child: Opacity(
            opacity: rowIn,
            child: Transform.translate(
              offset: Offset(24 * (1 - rowIn), 0),
              child: Row(
                children: [
                  _tile(FittedBox(child: Icon(row.icon, color: AppPalette.gold)), size: 64),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(row.title, style: AppText.title.copyWith(color: AppPalette.white)),
                        const SizedBox(height: 4),
                        Text(row.body, style: AppText.small.copyWith(color: AppPalette.onDarkSoft, height: 1.35)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // «Desliza» (o «toca» en la última): la mano va y viene, como la de la 2.3.1.
    if (hintIn > 0) {
      children.add(
        Positioned(
          right: 26 + (last ? 0 : 22 * _ease((t * 0.8) % 1)),
          bottom: 12 + (last ? 6 * math.sin(t * 2 * math.pi) : 0),
          child: Opacity(
            opacity: hintIn,
            child: Icon(
              last ? Icons.touch_app_rounded : Icons.swipe_left_rounded,
              size: 44,
              color: _light ? AppPalette.gold : AppPalette.white,
              shadows: const [Shadow(color: AppPalette.shadow, blurRadius: 8, offset: Offset(0, 3))],
            ),
          ),
        ),
      );
    }
    return Stack(fit: StackFit.expand, children: children);
  }
}

// Sin voz ni música (Luis, 16-Dic): la duración la dan los textos. 15 s para tres textos; la primera y la última, menos.
const welcomeSeconds = [9.0, 15.0, 15.0, 15.0, 15.0, 15.0, 10.0];
// Una ilustración distinta por diapositiva, en el estilo C (reparto aprobado por Luis el 16-Dic).
const welcomeBackgrounds = ['bg_24', 'bg_16', 'bg_11', 'bg_43', 'bg_30', 'bg_48', 'bg_29'];

Future<MemoryImage> _image(String path) async => MemoryImage(await File(path).readAsBytes());

void main() {
  setUpAll(_loadFonts);

  testWidgets('video $_video', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final language = _video.endsWith('_en') ? 'en' : 'es';
    late Widget Function(double t) frame;
    late double total;
    final providers = <ImageProvider>[];

    if (_video.startsWith('welcome')) {
      // `welcome<N>_<idioma>`: la diapositiva N, de 0 a 6.
      final number = int.parse(_video.substring(7, 8));
      final es = language == 'es';
      total = welcomeSeconds[number];
      Future<ImageProvider> shot(String name) async =>
          (await tester.runAsync(() => _image('$_shots/welcome_$language/$name.png')))!;
      final screens = <ImageProvider>[
        ...switch (number) {
          0 => [(await tester.runAsync(() => _image('$_shots/splash.png')))!],
          1 => [await shot('00_cronometro_listo'), await shot('06_cronometro_corriendo')],
          2 => [await shot('01_carrusel')],
          3 => [await shot('02_tendencias')],
          4 => [await shot('03_caballos'), await shot('04_ficha')],
          5 => [await shot('05_calendario')],
          _ => <ImageProvider>[],
        },
      ];
      providers.addAll(screens);
      const left = Offset(52, 330);
      const right = Offset(306, 120);
      final (title, body, chips) = switch (number) {
        0 => (
          es ? 'Bienvenido a\nEquitime Chronometer' : 'Welcome to\nEquitime Chronometer',
          es ? 'Te presentamos algunas de sus funciones' : 'Let us show you some of its features',
          const <WelcomeChip>[],
        ),
        1 => (
          es ? 'Cronómetro' : 'Chronometer',
          es
              ? 'Toma los tiempos tocando la pantalla o con el volumen. Graba video, audio y fotos, y transmite en vivo.'
              : 'Time your horses by tapping the screen or with the volume keys. Record video, audio and photos, and '
                    'go live.',
          const [
            WelcomeChip(asset: AppNavIcons.chronometer, at: left),
            WelcomeChip(icon: Icons.sensors_rounded, at: right),
          ],
        ),
        2 => (
          es ? 'Tus trabajos' : 'Your workouts',
          es
              ? 'Pasa de un trabajo a otro con sus lapsos, su galería y sus datos, y compártelo con un enlace.'
              : 'Swipe through your workouts with their laps, gallery and details, and share them with a link.',
          const [
            WelcomeChip(icon: Icons.photo_library_rounded, at: left),
            WelcomeChip(icon: Icons.ios_share_rounded, at: right),
          ],
        ),
        3 => (
          es ? 'Tendencias' : 'Trends',
          es
              ? 'Los mejores tiempos por distancia y el resumen de tu establo, en el periodo que elijas.'
              : 'Best times by distance and a summary of your stable, for the period you choose.',
          const [
            WelcomeChip(asset: AppNavIcons.trends, at: left),
            WelcomeChip(icon: Icons.emoji_events_rounded, at: right),
          ],
        ),
        4 => (
          es ? 'Tus caballos' : 'Your horses',
          es
              ? 'Su ficha, sus trabajos y quién más los ve: dueño, entrenador o invitado.'
              : 'Their profile, their workouts and who else sees them: owner, trainer or guest.',
          const [WelcomeChip(asset: AppNavIcons.horse, at: left), WelcomeChip(icon: Icons.group_rounded, at: right)],
        ),
        5 => (
          es ? 'Calendario' : 'Calendar',
          es
              ? 'Agenda los próximos trabajos y recibe un aviso antes de cada uno.'
              : 'Schedule upcoming workouts and get a reminder before each one.',
          const [
            WelcomeChip(asset: AppNavIcons.calendar, at: left),
            WelcomeChip(icon: Icons.notifications_active_rounded, at: right),
          ],
        ),
        _ => (es ? 'Todo listo' : 'You are all set', null, const <WelcomeChip>[]),
      };
      final rows = number < 6
          ? const <WelcomeRow>[]
          : [
              WelcomeRow(
                icon: Icons.help_outline_rounded,
                title: es ? 'Ayuda' : 'Help',
                body: es
                    ? 'En cada pantalla, toca el signo de interrogación para ver su video.'
                    : 'On every screen, tap the question mark to watch its video.',
              ),
              WelcomeRow(
                icon: Icons.verified_user_rounded,
                title: es ? 'Permisos' : 'Permissions',
                body: es
                    ? 'Te los pedimos solo cuando hacen falta: la cámara, el micrófono, la ubicación y los avisos.'
                    : 'We ask only when needed: camera, microphone, location and notifications.',
              ),
              WelcomeRow(
                icon: Icons.cloud_done_rounded,
                title: es ? 'Sin conexión' : 'Offline',
                body: es
                    ? 'Funciona sin señal. Todo se guarda en tu teléfono y se respalda solo al volver la red.'
                    : 'Works without signal. Everything is saved on your phone and backed up on its own when you are '
                          'back online.',
              ),
            ];
      final lines = switch (number) {
        1 =>
          es
              ? [
                  'Toca la pantalla o sube el volumen para marcar cada lapso.',
                  'Graba video, audio y fotos mientras corre.',
                  'Transmítelo en vivo a quien tú quieras.',
                ]
              : [
                  'Tap the screen or press volume up to mark each lap.',
                  'Record video, audio and photos while it runs.',
                  'Stream it live to whoever you want.',
                ],
        2 =>
          es
              ? [
                  'Pasa de un trabajo a otro deslizando.',
                  'Cada uno con sus lapsos, su galería y sus datos.',
                  'Compártelo con un enlace a quien tú quieras.',
                ]
              : [
                  'Swipe from one workout to the next.',
                  'Each one with its laps, gallery and details.',
                  'Share it with a link with whoever you want.',
                ],
        3 =>
          es
              ? [
                  'El resumen de tu establo en el periodo que elijas.',
                  'Los mejores tiempos por distancia.',
                  'Mira cómo mejora cada caballo.',
                ]
              : [
                  'A summary of your stable for the period you choose.',
                  'The best times by distance.',
                  'See how each horse improves.',
                ],
        4 =>
          es
              ? [
                  'Todos tus caballos, con sus favoritos y los nuevos.',
                  'Su ficha con sus datos, sus trabajos y sus tendencias.',
                  'Compártelos: dueño, entrenador o invitado.',
                ]
              : [
                  'All your horses, with your favorites and the new ones.',
                  'Their profile with details, workouts and trends.',
                  'Share them: owner, trainer or guest.',
                ],
        5 =>
          es
              ? [
                  'Mira en el mes los trabajos hechos y los agendados.',
                  'Agenda los próximos trabajos.',
                  'Recibe un aviso antes de cada uno.',
                ]
              : [
                  'See the month with done and scheduled workouts.',
                  'Schedule upcoming workouts.',
                  'Get a reminder before each one.',
                ],
        _ => const <String>[],
      };
      frame = (t) => WelcomeSlide(
        t: t,
        total: total,
        title: title,
        body: lines.isEmpty ? body : null,
        lines: lines,
        background: _background ?? 'assets/backgrounds/${welcomeBackgrounds[number]}.jpg',
        screens: screens,
        chips: chips,
        rows: rows,
        last: number == 6,
      );
    } else {
      // `help<id>_<idioma>`; `profile_<idioma>` es el 14.
      final id = _video.startsWith('profile') ? 14 : int.parse(_video.substring(4, _video.indexOf('_')));
      final es = language == 'es';
      final spec = helpScript(id, es);
      final folder = '$_shots/${spec.folder}_$language';
      final images = <String, ImageProvider>{};
      final taps = <String, Offset>{};
      await tester.runAsync(() async {
        for (final file in Directory(folder).listSync().whereType<File>()) {
          final name = file.uri.pathSegments.last;
          if (name.endsWith('.png')) {
            images[name.substring(3, name.length - 4)] = MemoryImage(await file.readAsBytes());
          } else if (name.endsWith('.json')) {
            final raw = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
            // `taps.json` (el perfil) trae los toques sueltos; `points.json`, toques y marcas.
            final groups = raw.containsKey('taps') ? [raw['taps'], raw['marks']] : [raw];
            for (final group in groups.whereType<Map<String, dynamic>>()) {
              for (final entry in group.entries) {
                final xy = entry.value as List<dynamic>;
                taps[entry.key] = Offset((xy[0] as num).toDouble(), (xy[1] as num).toDouble());
              }
            }
          }
        }
      });
      providers.addAll(images.values);
      final background = 'assets/backgrounds/${helpBackgrounds[id % helpBackgrounds.length]}.jpg';
      providers.add(AssetImage(background));
      HelpVideo video(double t) => HelpVideo(
        t: t,
        title: spec.title,
        intro: spec.intro,
        steps: spec.steps,
        taps: taps,
        images: images,
        background: background,
        overline: es ? 'AYUDA' : 'HELP',
      );
      total = video(0).total;
      frame = video;
    }

    Widget app(double t) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light),
      // Material da el estilo de texto: sin él, Flutter subraya los textos en amarillo.
      home: Material(
        type: MaterialType.transparency,
        child: Builder(builder: (context) => frame(t)),
      ),
    );

    // Las imágenes, decodificadas una vez antes de pintar.
    await tester.pumpWidget(app(0));
    final element = tester.element(find.byType(Builder).first);
    await tester.runAsync(() async {
      for (final provider in [
        ...providers,
        const AssetImage('assets/brand/app_icon.png'),
        const AssetImage('assets/brand/logo_full.png'),
        for (final name in welcomeBackgrounds) AssetImage('assets/backgrounds/$name.jpg'),
        for (final icon in [AppNavIcons.chronometer, AppNavIcons.trends, AppNavIcons.horse, AppNavIcons.calendar])
          AssetImage(icon),
      ]) {
        await precacheImage(provider, element);
      }
    });

    final out = Directory('$_frames/$_video');
    await tester.runAsync(() async {
      if (out.existsSync()) await out.delete(recursive: true);
      await out.create(recursive: true);
    });
    if (_still case final at?) {
      for (final (i, background) in _stillBackgrounds.indexed) {
        _background = background;
        await tester.pumpWidget(app(at));
        await tester.runAsync(() async {
          if (background.contains('/')) await precacheImage(AssetImage(background), element);
        });
        await tester.pumpWidget(app(at + 0.001));
        await tester.runAsync(() async {
          final image = await captureImage(find.byType(MaterialApp).evaluate().first);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('${out.path}/still_$i.png').writeAsBytes(bytes!.buffer.asUint8List());
        });
      }
      return;
    }
    final count = (total * _fps).round();
    for (var i = 0; i < count; i++) {
      await tester.pumpWidget(app(i / _fps));
      await tester.runAsync(() async {
        final image = await captureImage(find.byType(MaterialApp).evaluate().first);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('${out.path}/${i.toString().padLeft(5, '0')}.png').writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
  }, timeout: const Timeout(Duration(minutes: 40)));
}

// El guion de un video de la ayuda: su carpeta de capturas, su título, su portada y sus pasos.
class HelpScript {
  const HelpScript({required this.folder, required this.title, required this.intro, required this.steps});
  final String folder;
  final String title;
  final String intro;
  final List<HelpStep> steps;
}

// Los guiones por el `id` de la tabla `help`. Textos de «tú», cortos y en el orden de la pantalla (tanda 2, 16-Dic).
HelpScript helpScript(int id, bool es) => switch (id) {
  0 => HelpScript(
    folder: 'login',
    title: es ? 'Entrar' : 'Sign in',
    intro: es ? 'Cómo entrar a tu cuenta' : 'How to sign in to your account',
    steps: [
      HelpStep(
        image: 'vacio',
        caption: es
            ? 'Arriba escoges el idioma: español o inglés.'
            : 'At the top, choose the language: Spanish or English.',
        tap: 'idioma',
        zoom: 2,
        seconds: 3.5,
      ),
      HelpStep(
        image: 'vacio',
        after: 'lleno',
        caption: es ? 'Escribe tu correo y tu clave.' : 'Type your email and your password.',
        tap: 'campos',
        zoom: 1.6,
        seconds: 3.8,
      ),
      HelpStep(
        image: 'lleno',
        caption: es
            ? '¿Olvidaste tu clave o no tienes cuenta? Tienes las dos opciones aquí.'
            : 'Forgot your password or no account yet? Both options are here.',
        mark: 'olvido',
        zoom: 1.5,
        seconds: 3.8,
      ),
      HelpStep(
        image: 'lleno',
        after: 'adentro',
        caption: es ? 'Toca «Entrar».' : 'Tap «Sign in».',
        tap: 'entrar',
        zoom: 1.6,
        seconds: 3.2,
      ),
      HelpStep(
        image: 'adentro',
        caption: es ? 'Listo: entras directo al cronómetro.' : 'Done: you go straight to the chronometer.',
        seconds: 3.2,
      ),
    ],
  ),
  1 => HelpScript(
    folder: 'forgot',
    title: es ? 'Recuperar tu clave' : 'Recover your password',
    intro: es ? 'Cómo recuperar tu clave' : 'How to recover your password',
    steps: [
      HelpStep(
        image: 'login',
        after: 'olvido',
        caption: es
            ? 'En el inicio, toca «¿Olvidaste tu clave?».'
            : 'On the sign-in screen, tap «Forgot your password?».',
        tap: 'olvido',
        zoom: 1.7,
        seconds: 3.8,
      ),
      HelpStep(
        image: 'olvido',
        caption: es
            ? 'Escribe tu correo. Te mandamos una clave temporal, válida por 24 horas.'
            : 'Type your email. We send you a temporary password, valid for 24 hours.',
        mark: 'correo',
        zoom: 1.5,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'olvido',
        after: 'enviado',
        caption: es ? 'Toca «Enviar».' : 'Tap «Send».',
        tap: 'enviar',
        zoom: 1.5,
        seconds: 3.2,
      ),
      HelpStep(
        image: 'enviado',
        caption: es
            ? 'Revisa tu correo, también el no deseado, y entra con esa clave. Luego cámbiala en Más › Cambiar clave.'
            : 'Check your email, spam too, and sign in with it. Then change it in More › Change password.',
        focus: const Offset(585, 2280),
        zoom: 1.5,
        seconds: 5,
      ),
    ],
  ),
  2 => HelpScript(
    folder: 'register',
    title: es ? 'Crear cuenta' : 'Create account',
    intro: es ? 'Cómo crear tu cuenta' : 'How to create your account',
    steps: [
      HelpStep(
        image: 'login',
        after: 'vacio',
        caption: es ? 'En el inicio, toca «Crear cuenta».' : 'On the sign-in screen, tap «Create account».',
        tap: 'crear',
        zoom: 1.7,
        seconds: 3.5,
      ),
      HelpStep(
        image: 'vacio',
        after: 'lleno',
        caption: es
            ? 'Escribe tu nombre, tu correo y una clave de al menos 6 caracteres. El teléfono es opcional.'
            : 'Type your name, your email and a password of at least 6 characters. The phone is optional.',
        tap: 'campos',
        zoom: 1.3,
        seconds: 4.8,
      ),
      HelpStep(
        image: 'terminos',
        after: 'aceptado',
        caption: es ? 'Acepta los términos y la política de privacidad.' : 'Accept the terms and the privacy policy.',
        tap: 'terminos',
        zoom: 1.7,
        seconds: 3.5,
      ),
      HelpStep(
        image: 'aceptado',
        after: 'verificar',
        caption: es ? 'Toca «Crear cuenta».' : 'Tap «Create account».',
        tap: 'enviar',
        zoom: 1.5,
        seconds: 3.2,
      ),
      HelpStep(
        image: 'verificar',
        after: 'adentro',
        caption: es
            ? 'Escribe el código de 6 cifras que te llega al correo.'
            : 'Type the 6-digit code we send to your email.',
        tap: 'codigo',
        zoom: 1.5,
        seconds: 4,
      ),
      HelpStep(
        image: 'adentro',
        caption: es ? 'Listo: tu cuenta queda verificada y abierta.' : 'Done: your account is verified and open.',
        seconds: 3.2,
      ),
    ],
  ),
  3 => HelpScript(
    folder: 'chrono_menu',
    title: es ? 'Menús del cronómetro' : 'Chronometer menus',
    intro: es ? 'Los menús del cronómetro' : 'The chronometer menus',
    steps: [
      HelpStep(
        image: 'listo',
        after: 'menu_abierto',
        caption: es ? 'Toca el menú para ir a cualquier parte de la app.' : 'Tap the menu to go anywhere in the app.',
        tap: 'menu',
        zoom: 1.8,
        seconds: 3.5,
      ),
      HelpStep(
        image: 'menu_abierto',
        caption: es
            ? 'Desde aquí vas a Trabajos, Caballos, Tendencias, Calendario y Más.'
            : 'From here you go to Workouts, Horses, Trends, Calendar and More.',
        seconds: 4,
      ),
      HelpStep(
        image: 'listo',
        after: 'trabajos_abiertos',
        caption: es
            ? 'Abajo, «Trabajos» abre el último que cronometraste, con sus lapsos.'
            : 'Below, «Workouts» opens the last one you timed, with its laps.',
        tap: 'trabajos',
        zoom: 1.8,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'listo',
        caption: es
            ? 'Con «Cámara» tomas fotos o grabas el video del trabajo.'
            : 'With «Camera» you take photos or record the video of the workout.',
        mark: 'camara',
        zoom: 1.8,
        seconds: 3.8,
      ),
      HelpStep(
        image: 'listo',
        after: 'nota_abierta',
        caption: es ? '«Nota» graba tu voz mientras cronometras.' : '«Note» records your voice while you time.',
        tap: 'nota',
        zoom: 1.8,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'listo',
        after: 'comentario_abierto',
        caption: es
            ? '«Comentario» deja un texto con el trabajo; tú decides si lo ven todos.'
            : '«Comment» leaves a text with the workout; you decide if everyone sees it.',
        tap: 'comentario',
        zoom: 1.8,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'listo',
        after: 'ajustes_abiertos',
        caption: es
            ? 'En «Ajustes» escoges la superficie, los colores, los sonidos y los botones.'
            : 'In «Settings» you choose the surface, the colors, the sounds and the buttons.',
        tap: 'ajustes',
        zoom: 1.8,
        seconds: 4.5,
      ),
    ],
  ),
  4 => HelpScript(
    folder: 'chrono_functions',
    title: es ? 'Funciones del cronómetro' : 'Chronometer functions',
    intro: es ? 'Cómo tomar un trabajo' : 'How to time a workout',
    steps: [
      HelpStep(
        image: 'listo',
        after: 'caballos',
        caption: es ? 'Toca «Sin caballo» para escoger el caballo.' : 'Tap «No horse» to choose the horse.',
        tap: 'caballo',
        zoom: 1.8,
        seconds: 3.6,
      ),
      HelpStep(
        image: 'caballos',
        after: 'con_caballos',
        caption: es
            ? 'Puedes marcar varios: se guarda un trabajo para cada uno. Toca «Listo».'
            : 'You can pick several: one workout is saved for each. Tap «Done».',
        tap: 'listo_caballos',
        zoom: 1.5,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'con_caballos',
        caption: es ? 'Aquí cambias la superficie de la pista.' : 'Here you change the track surface.',
        mark: 'superficie',
        zoom: 1.8,
        seconds: 3.4,
      ),
      HelpStep(
        image: 'con_caballos',
        after: 'salida',
        caption: es
            ? 'Toca la pista para mover la salida; la app cuenta los lapsos hasta la raya.'
            : 'Tap the track to move the start; the app counts the laps to the finish.',
        tap: 'pista',
        zoom: 1.5,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'salida',
        after: 'corriendo',
        caption: es
            ? 'Para comenzar, toca la pantalla o sube el volumen.'
            : 'To start, tap the screen or press volume up.',
        tap: 'gesto',
        zoom: 1.6,
        seconds: 3.8,
      ),
      HelpStep(
        image: 'corriendo',
        caption: es
            ? 'Cada toque marca un lapso, con su parcial, su total y su velocidad.'
            : 'Each tap marks a lap, with its split, its total and its speed.',
        mark: 'tabla',
        zoom: 1.3,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'corriendo',
        after: 'detenido',
        caption: es
            ? 'Para detener, desliza hacia arriba o baja el volumen.'
            : 'To stop, swipe up or press volume down.',
        tap: 'gesto',
        zoom: 1.6,
        seconds: 3.8,
      ),
      HelpStep(
        image: 'detenido',
        after: 'guardado',
        caption: es ? 'Para guardar, desliza hacia abajo.' : 'To save, swipe down.',
        tap: 'gesto',
        zoom: 1.6,
        seconds: 3.4,
      ),
      HelpStep(
        image: 'guardado',
        caption: es
            ? 'Listo: un trabajo por caballo. Toca «Ver» para abrirlo.'
            : 'Done: one workout per horse. Tap «View» to open it.',
        focus: const Offset(585, 2440),
        zoom: 1.5,
        seconds: 4,
      ),
    ],
  ),
  5 => HelpScript(
    folder: 'chrono_live',
    title: es ? 'En vivo' : 'Live',
    intro: es ? 'Cómo transmitir y ver en vivo' : 'How to go live and watch live',
    steps: [
      HelpStep(
        image: 'con_caballo',
        after: 'transmitiendo',
        caption: es
            ? 'Con el caballo escogido, toca «EN VIVO» para transmitir.'
            : 'With the horse chosen, tap «LIVE» to go live.',
        tap: 'boton',
        zoom: 1.8,
        seconds: 4,
      ),
      HelpStep(
        image: 'transmitiendo',
        caption: es
            ? 'Avisamos a quienes ven ese caballo: siguen el reloj, los lapsos, las fotos y las notas al momento.'
            : 'We notify everyone who sees that horse: they follow the clock, laps, photos and notes as they happen.',
        focus: const Offset(585, 2440),
        zoom: 1.4,
        seconds: 5,
      ),
      HelpStep(
        image: 'con_caballo',
        after: 'lista',
        caption: es
            ? 'Si otro transmite, te sale «En vivo ahora». Tócalo.'
            : 'If someone else is live, you see «Live now». Tap it.',
        tap: 'en_vivo_ahora',
        zoom: 1.8,
        seconds: 4,
      ),
      HelpStep(
        image: 'lista',
        after: 'visor',
        caption: es ? 'Escoge el caballo que quieres ver.' : 'Choose the horse you want to watch.',
        tap: 'rayo',
        zoom: 1.5,
        seconds: 3.6,
      ),
      HelpStep(
        image: 'visor',
        caption: es
            ? 'Lo ves en tiempo real: quién cronometra, el reloj y cada lapso.'
            : 'You watch it in real time: who is timing, the clock and every lap.',
        seconds: 4.5,
      ),
      HelpStep(
        image: 'visor',
        caption: es
            ? 'Cuando lo guardan, el trabajo te llega a tus trabajos.'
            : 'When it is saved, the workout arrives in your workouts.',
        seconds: 3.8,
      ),
    ],
  ),
  6 => HelpScript(
    folder: 'workouts',
    title: es ? 'Buscar y filtrar trabajos' : 'Find and filter workouts',
    intro: es ? 'Cómo encontrar un trabajo' : 'How to find a workout',
    steps: [
      HelpStep(
        image: 'trabajo',
        after: 'filtros',
        caption: es ? 'Toca «Filtros» para buscar entre tus trabajos.' : 'Tap «Filters» to search your workouts.',
        tap: 'filtros',
        zoom: 1.8,
        seconds: 3.6,
      ),
      HelpStep(
        image: 'filtros',
        caption: es
            ? 'Por caballo: todos, los que no tienen caballo o los que escojas.'
            : 'By horse: all, those with no horse or the ones you choose.',
        focus: const Offset(585, 1490),
        zoom: 1.5,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'filtros',
        caption: es
            ? 'Por superficie y por distancia: corta, media o Gate A/B.'
            : 'By surface and by distance: short, middle or Gate A/B.',
        focus: const Offset(585, 1820),
        zoom: 1.5,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'filtros',
        caption: es ? 'Y por fecha: siempre, 7, 30 o 90 días.' : 'And by date: always, 7, 30 or 90 days.',
        focus: const Offset(585, 2256),
        zoom: 1.5,
        seconds: 3.6,
      ),
      HelpStep(
        image: 'filtros',
        caption: es
            ? 'Los filtros se combinan. «Ver trabajos» los aplica y «Limpiar» los quita.'
            : 'Filters combine. «See workouts» applies them and «Clear» removes them.',
        focus: const Offset(585, 2424),
        zoom: 1.4,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'trabajo',
        caption: es
            ? 'Abajo, el contador dice cuántos trabajos ves.'
            : 'Below, the counter tells how many workouts you see.',
        mark: 'contador',
        zoom: 1.8,
        seconds: 3.6,
      ),
    ],
  ),
  7 => HelpScript(
    folder: 'workouts',
    title: es ? 'Menús del carrusel' : 'Carousel menus',
    intro: es ? 'Cómo moverte entre trabajos' : 'How to move between workouts',
    steps: [
      HelpStep(
        image: 'trabajo',
        caption: es
            ? 'Tus trabajos se ven uno a uno, del más nuevo al más viejo.'
            : 'Your workouts show one by one, from newest to oldest.',
        seconds: 3.6,
      ),
      HelpStep(
        image: 'trabajo',
        after: 'anterior',
        caption: es
            ? '«Anterior» va al trabajo de antes. También puedes deslizar con el dedo.'
            : '«Previous» goes to the workout before. You can also swipe with your finger.',
        tap: 'anterior',
        zoom: 1.8,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'anterior',
        caption: es
            ? 'El contador dice dónde estás, y «Siguiente» vuelve al más nuevo.'
            : 'The counter tells where you are, and «Next» goes back to the newest.',
        mark: 'contador',
        zoom: 1.8,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'trabajo',
        caption: es
            ? 'En el más nuevo, «Cronómetro» te lleva a tomar otro trabajo.'
            : 'On the newest one, «Chronometer» takes you to time another workout.',
        tap: 'cronometro',
        zoom: 1.8,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'trabajo',
        caption: es ? 'Toca el nombre del caballo para abrir su ficha.' : 'Tap the horse name to open its profile.',
        tap: 'caballo',
        zoom: 1.8,
        seconds: 3.6,
      ),
      HelpStep(
        image: 'trabajo',
        after: 'compartir',
        caption: es
            ? 'Con este botón compartes el trabajo por enlace.'
            : 'With this button you share the workout by link.',
        tap: 'compartir',
        zoom: 1.8,
        seconds: 3.8,
      ),
      HelpStep(
        image: 'trabajo',
        caption: es ? 'Y tres pestañas: Trabajo, Galería y Datos.' : 'And three tabs: Workout, Gallery and Details.',
        focus: const Offset(585, 570),
        zoom: 1.7,
        seconds: 3.6,
      ),
    ],
  ),
  8 => HelpScript(
    folder: 'workouts',
    title: es ? 'Las pestañas del trabajo' : 'The workout tabs',
    intro: es ? 'Trabajo, Galería y Datos' : 'Workout, Gallery and Details',
    steps: [
      HelpStep(
        image: 'trabajo',
        caption: es
            ? 'En «Trabajo» ves la pista, con el tiempo final y la raya.'
            : 'In «Workout» you see the track, with the final time and the finish.',
        focus: const Offset(585, 1050),
        zoom: 1.4,
        seconds: 4,
      ),
      HelpStep(
        image: 'trabajo',
        caption: es
            ? 'La tabla trae cada lapso: parcial, total y millas por hora.'
            : 'The table has each lap: split, total and miles per hour.',
        mark: 'tabla',
        zoom: 1.4,
        seconds: 4,
      ),
      HelpStep(
        image: 'trabajo',
        after: 'galeria',
        caption: es
            ? '«Galería» guarda las fotos, los videos y las notas de voz del trabajo.'
            : '«Gallery» keeps the photos, videos and voice notes of the workout.',
        tap: 'galeria',
        zoom: 1.8,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'galeria',
        after: 'agregar',
        caption: es
            ? 'Con «Agregar» tomas una foto, grabas un video o una nota, o eliges del teléfono.'
            : 'With «Add» you take a photo, record a video or a note, or choose from your phone.',
        tap: 'agregar',
        zoom: 1.6,
        seconds: 4.8,
      ),
      HelpStep(
        image: 'agregar',
        caption: es
            ? 'Tú escoges quién lo ve: el equipo del caballo o, además, quien reciba el enlace.'
            : 'You choose who sees it: the horse team or, also, whoever gets the link.',
        focus: const Offset(585, 2250),
        zoom: 1.4,
        seconds: 4.8,
      ),
      HelpStep(
        image: 'trabajo',
        after: 'datos',
        caption: es
            ? '«Datos» tiene el clima y los datos del trabajo.'
            : '«Details» has the weather and the workout data.',
        tap: 'datos',
        zoom: 1.8,
        seconds: 3.8,
      ),
      HelpStep(
        image: 'datos',
        caption: es
            ? 'El clima se guarda solo al tomar el trabajo: temperatura, humedad y viento.'
            : 'The weather is saved on its own when you time: temperature, humidity and wind.',
        focus: const Offset(585, 900),
        zoom: 1.5,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'datos',
        caption: es
            ? 'Toca una fila para cambiar el caballo, la distancia, la superficie, el tipo o el color del trazo.'
            : 'Tap a row to change the horse, distance, surface, type or route color.',
        focus: const Offset(585, 1600),
        zoom: 1.3,
        seconds: 5,
      ),
      HelpStep(
        image: 'datos_abajo',
        caption: es
            ? 'Escribe el entrenador, el jinete, el hipódromo y tus comentarios.'
            : 'Write the trainer, jockey, racecourse and your comments.',
        focus: const Offset(585, 1500),
        zoom: 1.3,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'datos_abajo',
        caption: es
            ? 'Al final, «Eliminar trabajo». La app te pregunta antes de borrarlo.'
            : 'At the end, «Delete workout». The app asks you before deleting it.',
        mark: 'borrar',
        zoom: 1.7,
        seconds: 4.2,
      ),
    ],
  ),
  9 => HelpScript(
    folder: 'workouts',
    title: es ? 'Compartir un trabajo' : 'Share a workout',
    intro: es ? 'Cómo compartir un trabajo' : 'How to share a workout',
    steps: [
      HelpStep(
        image: 'trabajo',
        after: 'compartir',
        caption: es ? 'Toca compartir, arriba a la derecha.' : 'Tap share, at the top right.',
        tap: 'compartir',
        zoom: 1.8,
        seconds: 3.6,
      ),
      HelpStep(
        image: 'compartir',
        caption: es
            ? 'La información básica va siempre: caballo, tiempos, lapsos y pista.'
            : 'Basic information always goes: horse, times, laps and track.',
        focus: const Offset(585, 1314),
        zoom: 1.5,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'compartir',
        caption: es
            ? 'Con «Más información» va también el entrenador, el jinete, el tipo y el hipódromo.'
            : 'With «More information» the trainer, jockey, type and racecourse also go.',
        focus: const Offset(585, 1482),
        zoom: 1.5,
        seconds: 4.8,
      ),
      HelpStep(
        image: 'compartir',
        caption: es
            ? 'Puedes sumar las fotos, los videos y las notas de voz públicas.'
            : 'You can add the public photos, videos and voice notes.',
        focus: const Offset(585, 1850),
        zoom: 1.5,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'compartir',
        caption: es
            ? 'Lo del equipo y lo privado nunca va por el enlace.'
            : 'Team and private files never go through the link.',
        focus: const Offset(585, 2200),
        zoom: 1.5,
        seconds: 4,
      ),
      HelpStep(
        image: 'compartir',
        caption: es ? '«Copiar» deja el enlace listo para pegarlo.' : '«Copy» leaves the link ready to paste.',
        tap: 'copiar',
        zoom: 1.7,
        seconds: 3.8,
      ),
      HelpStep(
        image: 'compartir',
        caption: es
            ? '«Enviar» lo manda por WhatsApp, correo o mensaje.'
            : '«Send» sends it by WhatsApp, email or message.',
        tap: 'enviar',
        zoom: 1.7,
        seconds: 3.8,
      ),
    ],
  ),
  10 => HelpScript(
    folder: 'horses',
    title: es ? 'Tus caballos' : 'Your horses',
    intro: es ? 'Cómo manejar tus caballos' : 'How to manage your horses',
    steps: [
      HelpStep(
        image: 'lista',
        caption: es
            ? 'Aquí están tus caballos, con su último trabajo y tu acceso.'
            : 'Here are your horses, with their last workout and your access.',
        seconds: 4,
      ),
      HelpStep(
        image: 'lista',
        caption: es ? 'Busca por nombre, registro, padre o madre.' : 'Search by name, registration, sire or dam.',
        tap: 'buscar',
        zoom: 1.8,
        seconds: 3.6,
      ),
      HelpStep(
        image: 'lista',
        after: 'orden',
        caption: es ? 'Con este botón cambias el orden.' : 'With this button you change the order.',
        tap: 'orden',
        zoom: 1.8,
        seconds: 3.4,
      ),
      HelpStep(
        image: 'orden',
        caption: es
            ? 'Por último trabajo, por nombre, por fecha de registro o por nacimiento.'
            : 'By last workout, by name, by registration date or by birth.',
        focus: const Offset(585, 2100),
        zoom: 1.3,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'lista',
        caption: es
            ? 'Filtra: todos, tus favoritos o los nuevos que te compartieron.'
            : 'Filter: all, your favorites or the new ones shared with you.',
        tap: 'favoritos',
        zoom: 1.8,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'lista',
        caption: es ? 'La estrella lo marca como favorito.' : 'The star marks it as a favorite.',
        tap: 'estrella',
        zoom: 1.8,
        seconds: 3.4,
      ),
      HelpStep(
        image: 'lista',
        after: 'nuevo',
        caption: es ? '«Agregar» crea un caballo nuevo.' : '«Add» creates a new horse.',
        tap: 'agregar',
        zoom: 1.8,
        seconds: 3.4,
      ),
      HelpStep(
        image: 'nuevo',
        caption: es
            ? 'El nombre, el sexo y el pelaje son obligatorios; lo demás, cuando quieras.'
            : 'Name, sex and coat are required; the rest, whenever you want.',
        focus: const Offset(585, 900),
        zoom: 1.3,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'lista',
        after: 'mas',
        caption: es
            ? 'En «⋯» agendas un trabajo, lo quitas de tu lista o lo borras para todos.'
            : 'In «⋯» you schedule a workout, remove it from your list or delete it for everyone.',
        tap: 'mas',
        zoom: 1.8,
        seconds: 4.8,
      ),
      HelpStep(
        image: 'mas',
        caption: es
            ? 'Deslizar la tarjeta también lo quita de tu lista. Borrar para todos, solo el Owner.'
            : 'Swiping the card also removes it from your list. Only the Owner deletes it for everyone.',
        focus: const Offset(585, 2200),
        zoom: 1.3,
        seconds: 4.8,
      ),
    ],
  ),
  11 => HelpScript(
    folder: 'horses',
    title: es ? 'Funciones del caballo' : 'Horse functions',
    intro: es ? 'Lo que puedes hacer con un caballo' : 'What you can do with a horse',
    steps: [
      HelpStep(
        image: 'lista',
        caption: es
            ? 'Un toque: sus trabajos, o entrenar si no tiene. Dos toques: entrenar.'
            : 'One tap: its workouts, or train if it has none. Two taps: train.',
        tap: 'entrenar',
        zoom: 1.8,
        seconds: 4.8,
      ),
      HelpStep(
        image: 'lista',
        after: 'editar',
        caption: es ? 'El lápiz edita sus datos.' : 'The pencil edits its data.',
        tap: 'editar',
        zoom: 1.8,
        seconds: 3.2,
      ),
      HelpStep(
        image: 'editar',
        caption: es
            ? 'Nombre, sexo, pelaje, nacimiento, registro, padre, madre, peso y alzada.'
            : 'Name, sex, coat, birth, registration, sire, dam, weight and height.',
        focus: const Offset(585, 1400),
        zoom: 1.2,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'lista',
        caption: es ? 'Este abre sus tendencias.' : 'This one opens its trends.',
        tap: 'tendencias',
        zoom: 1.8,
        seconds: 3.2,
      ),
      HelpStep(
        image: 'lista',
        after: 'usuarios',
        caption: es ? 'Aquí ves quién más tiene el caballo.' : 'Here you see who else has the horse.',
        tap: 'usuarios',
        zoom: 1.8,
        seconds: 3.4,
      ),
      HelpStep(
        image: 'usuarios',
        after: 'acceso',
        caption: es
            ? 'Toca a alguien para cambiar su acceso: Owner, Trainer, Guest o Bloqueado.'
            : 'Tap someone to change their access: Owner, Trainer, Guest or Blocked.',
        tap: 'ana',
        zoom: 1.6,
        seconds: 4.8,
      ),
      HelpStep(
        image: 'lista',
        after: 'compartir',
        caption: es
            ? 'Para compartirlo, escoges el acceso y generas el enlace.'
            : 'To share it, you choose the access and create the link.',
        tap: 'compartir',
        zoom: 1.8,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'lista',
        after: 'ficha',
        caption: es ? 'Toca el caballo para abrir su ficha.' : 'Tap the horse to open its profile.',
        tap: 'caballo',
        zoom: 1.8,
        seconds: 3.4,
      ),
      HelpStep(
        image: 'ficha',
        caption: es
            ? 'Arriba, sus cifras: los trabajos, el último y su mejor tiempo.'
            : 'At the top, its numbers: workouts, the last one and its best time.',
        focus: const Offset(585, 1105),
        zoom: 1.6,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'ficha',
        after: 'ficha_trabajos',
        caption: es
            ? '«Trabajos»: los hechos y los agendados del caballo.'
            : '«Workouts»: its done and scheduled workouts.',
        tap: 'tab_trabajos',
        zoom: 1.7,
        seconds: 4,
      ),
      HelpStep(
        image: 'ficha_trabajos',
        after: 'ficha_tendencias',
        caption: es
            ? '«Tendencias»: su mejor tiempo, el promedio y cada lapso, por periodo.'
            : '«Trends»: its best time, the average and each lap, by period.',
        tap: 'tab_tendencias',
        zoom: 1.7,
        seconds: 4.8,
      ),
    ],
  ),
  13 => HelpScript(
    folder: 'horses',
    title: es ? 'Calendario' : 'Calendar',
    intro: es ? 'Tus trabajos, día por día' : 'Your workouts, day by day',
    steps: [
      HelpStep(
        image: 'calendario',
        caption: es
            ? 'El calendario muestra tus trabajos hechos y agendados.'
            : 'The calendar shows your done and scheduled workouts.',
        seconds: 4,
      ),
      HelpStep(
        image: 'calendario',
        caption: es
            ? 'Un punto bajo el día: ese día hubo o habrá trabajos.'
            : 'A dot under a day: there were or will be workouts that day.',
        focus: const Offset(585, 733),
        zoom: 1.4,
        seconds: 4,
      ),
      HelpStep(
        image: 'calendario',
        caption: es ? 'Filtra por hechos o por agendados.' : 'Filter by done or by scheduled.',
        tap: 'hechos',
        zoom: 1.8,
        seconds: 3.4,
      ),
      HelpStep(
        image: 'calendario',
        caption: es
            ? '«Hoy» te trae al día de hoy; con «Mes» cambias entre mes y semana.'
            : '«Today» brings you to today; with «Month» you switch between month and week.',
        tap: 'hoy',
        zoom: 1.8,
        seconds: 4.8,
      ),
      HelpStep(
        image: 'calendario',
        after: 'calendario_ayer',
        caption: es ? 'Toca un día para ver sus trabajos.' : 'Tap a day to see its workouts.',
        tap: 'ayer',
        zoom: 1.6,
        seconds: 3.6,
      ),
      HelpStep(
        image: 'calendario_ayer',
        caption: es ? 'Toca un trabajo para abrirlo.' : 'Tap a workout to open it.',
        focus: const Offset(585, 1286),
        zoom: 1.5,
        seconds: 3.2,
      ),
      HelpStep(
        image: 'calendario',
        caption: es
            ? 'Los agendados salen punteados; con el cronómetro lo empiezas.'
            : 'Scheduled ones are dotted; with the chronometer you start it.',
        focus: const Offset(585, 1286),
        zoom: 1.5,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'calendario',
        after: 'agendar',
        caption: es ? '«Agendar» programa un trabajo.' : '«Schedule» plans a workout.',
        tap: 'agendar',
        zoom: 1.8,
        seconds: 3.2,
      ),
      HelpStep(
        image: 'agendar',
        caption: es
            ? 'Escoge el día, la hora, los caballos y la distancia.'
            : 'Choose the day, the time, the horses and the distance.',
        focus: const Offset(585, 1300),
        zoom: 1.3,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'agendar',
        caption: es
            ? 'La app les avisa antes, a ti y a la gente del caballo.'
            : 'The app reminds you and the horse team beforehand.',
        focus: const Offset(585, 2200),
        zoom: 1.3,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'calendario',
        caption: es
            ? 'También puedes mantener presionado un día, de hoy en adelante.'
            : 'You can also press and hold a day, from today on.',
        focus: const Offset(585, 733),
        zoom: 1.4,
        seconds: 4,
      ),
    ],
  ),
  16 => HelpScript(
    folder: 'trends',
    title: es ? 'Tendencias' : 'Trends',
    intro: es ? 'Cómo van tus caballos' : 'How your horses are doing',
    steps: [
      HelpStep(
        image: 'arriba',
        caption: es
            ? 'Tendencias resume el trabajo de todos tus caballos.'
            : 'Trends sums up the work of all your horses.',
        seconds: 4,
      ),
      HelpStep(
        image: 'arriba',
        caption: es
            ? 'Arriba, cuántos caballos, trabajos, agendados y activos en 30 días.'
            : 'At the top, how many horses, workouts, scheduled and active in 30 days.',
        focus: const Offset(585, 390),
        zoom: 1.6,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'arriba',
        caption: es
            ? 'Escoge el periodo: 7 días, 30, 90, un año o todo.'
            : 'Choose the period: 7 days, 30, 90, a year or all.',
        focus: const Offset(585, 615),
        zoom: 1.7,
        seconds: 4,
      ),
      HelpStep(
        image: 'arriba',
        caption: es
            ? 'Los mejores tiempos: los primeros 200 y 400 m, y los últimos hasta la raya.'
            : 'Best times: the first 200 and 400 m, and the last ones to the finish.',
        focus: const Offset(585, 1250),
        zoom: 1.4,
        seconds: 4.8,
      ),
      HelpStep(
        image: 'arriba',
        caption: es
            ? 'Y después de la raya, cuando el caballo siguió corriendo.'
            : 'And after the finish, when the horse kept running.',
        focus: const Offset(585, 1800),
        zoom: 1.5,
        seconds: 4,
      ),
      HelpStep(
        image: 'medio',
        caption: es
            ? 'El mejor de cada distancia. Tócalo para abrir el trabajo.'
            : 'The best at each distance. Tap it to open the workout.',
        focus: const Offset(585, 1150),
        zoom: 1.4,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'abajo',
        caption: es
            ? 'Y cuántos trabajos hiciste por superficie y por distancia.'
            : 'And how many workouts you did by surface and by distance.',
        focus: const Offset(585, 1870),
        zoom: 1.3,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'ficha',
        caption: es
            ? 'En la ficha de cada caballo están sus propias tendencias, lapso por lapso.'
            : 'Each horse profile has its own trends, lap by lap.',
        focus: const Offset(585, 1750),
        zoom: 1.2,
        seconds: 4.8,
      ),
    ],
  ),
  17 => HelpScript(
    folder: 'share',
    title: es ? 'Compartir y recibir caballos' : 'Share and receive horses',
    intro: es ? 'Cómo compartir un caballo' : 'How to share a horse',
    steps: [
      HelpStep(
        image: 'lista',
        after: 'hoja',
        caption: es ? 'Toca compartir en la tarjeta del caballo.' : 'Tap share on the horse card.',
        tap: 'compartir',
        zoom: 1.8,
        seconds: 3.6,
      ),
      HelpStep(
        image: 'hoja',
        after: 'hoja_trainer',
        caption: es
            ? 'Escoge el acceso: Guest solo ve, Trainer entrena y edita, Owner hace todo.'
            : 'Choose the access: Guest only sees, Trainer trains and edits, Owner does everything.',
        tap: 'trainer',
        zoom: 1.5,
        seconds: 5,
      ),
      HelpStep(
        image: 'hoja_trainer',
        after: 'enlace',
        caption: es ? 'Toca «Generar enlace».' : 'Tap «Create link».',
        tap: 'generar',
        zoom: 1.5,
        seconds: 3.2,
      ),
      HelpStep(
        image: 'enlace',
        caption: es
            ? 'El enlace dura 7 días y sirve para varias personas.'
            : 'The link lasts 7 days and works for several people.',
        focus: const Offset(585, 1780),
        zoom: 1.5,
        seconds: 4,
      ),
      HelpStep(
        image: 'enlace',
        caption: es
            ? '«Compartir» lo manda por WhatsApp, correo o mensaje; «Copiar» lo deja listo para pegar.'
            : '«Share» sends it by WhatsApp, email or message; «Copy» leaves it ready to paste.',
        tap: 'enviar',
        zoom: 1.6,
        seconds: 5,
      ),
      HelpStep(
        image: 'recibir',
        caption: es
            ? 'Quien lo abre ve el caballo, quién se lo compartió y con qué acceso.'
            : 'Whoever opens it sees the horse, who shared it and with what access.',
        focus: const Offset(585, 450),
        zoom: 1.5,
        seconds: 4.5,
      ),
      HelpStep(
        image: 'recibir',
        after: 'aceptado',
        caption: es ? 'Nada se agrega hasta que toca «Aceptar».' : 'Nothing is added until they tap «Accept».',
        tap: 'aceptar',
        zoom: 1.6,
        seconds: 3.8,
      ),
      HelpStep(
        image: 'aceptado',
        caption: es
            ? 'Listo: el caballo queda en su lista, con ese acceso.'
            : 'Done: the horse is in their list, with that access.',
        focus: const Offset(585, 1900),
        zoom: 1.3,
        seconds: 4,
      ),
      HelpStep(
        image: 'lista_nueva',
        caption: es ? 'En Caballos aparece en «Todos» y en «Nuevos».' : 'In Horses it shows in «All» and in «New».',
        focus: const Offset(585, 425),
        zoom: 1.8,
        seconds: 4,
      ),
    ],
  ),
  14 => HelpScript(
    folder: 'profile',
    title: es ? 'Tu perfil' : 'Your profile',
    intro: es ? 'Cómo cambiar tu perfil' : 'How to change your profile',
    steps: [
      HelpStep(
        image: 'mas',
        caption: es ? 'En Más, toca tu nombre para abrir tu perfil.' : 'In More, tap your name to open your profile.',
        tap: 'mas',
        zoom: 1.7,
        seconds: 4,
      ),
      HelpStep(
        image: 'perfil',
        caption: es ? 'Toca la cámara para cambiar tu foto.' : 'Tap the camera to change your photo.',
        tap: 'perfil',
        zoom: 2.0,
        seconds: 3.5,
      ),
      HelpStep(
        image: 'foto',
        caption: es ? 'Tómala en el momento o elígela de tus fotos.' : 'Take it now or choose it from your photos.',
        focus: const Offset(585, 2200),
        zoom: 1.6,
        seconds: 3.5,
      ),
      HelpStep(
        image: 'perfil',
        after: 'telefono',
        caption: es
            ? 'Para cambiar tus datos, toca el campo y escribe.'
            : 'To change your details, tap the field and type.',
        tap: 'telefono',
        zoom: 1.7,
        seconds: 4,
      ),
      HelpStep(
        image: 'telefono',
        after: 'biometria',
        caption: es
            ? 'Activa Face ID o tu huella para entrar más rápido.'
            : 'Turn on Face ID or your fingerprint to sign in faster.',
        tap: 'biometria',
        zoom: 1.7,
        seconds: 3.5,
      ),
      HelpStep(
        image: 'guardar',
        after: 'guardado',
        caption: es ? 'Toca «Guardar» y listo.' : 'Tap «Save» and you are done.',
        tap: 'guardar',
        focus: const Offset(585, 2150),
        zoom: 1.5,
        seconds: 3.6,
      ),
    ],
  ),
  _ => HelpScript(
    folder: 'more',
    title: es ? 'Más' : 'More',
    intro: es ? 'Todo lo que hay en Más' : 'Everything in More',
    steps: [
      HelpStep(
        image: 'arriba',
        caption: es
            ? 'Arriba, tu perfil: tu foto, tus datos y la entrada con Face ID o huella.'
            : 'At the top, your profile: your photo, your details and Face ID or fingerprint sign-in.',
        mark: 'perfil',
        zoom: 1.6,
        seconds: 4.2,
      ),
      HelpStep(
        image: 'arriba',
        caption: es
            ? 'Cambia tu clave y mira en qué teléfonos está abierta tu cuenta.'
            : 'Change your password and see on which phones your account is open.',
        mark: 'aparatos',
        zoom: 1.6,
        seconds: 4,
      ),
      HelpStep(
        image: 'arriba',
        caption: es
            ? 'Notificaciones: lo que agendan y terminan en tus caballos.'
            : 'Notifications: what is scheduled and finished on your horses.',
        mark: 'avisos',
        zoom: 1.6,
        seconds: 4,
      ),
      HelpStep(
        image: 'arriba',
        after: 'preferencias',
        caption: es ? 'Toca «Preferencias del cronómetro».' : 'Tap «Chronometer preferences».',
        tap: 'cronometro',
        zoom: 1.6,
        seconds: 3.4,
      ),
      HelpStep(
        image: 'preferencias',
        caption: es
            ? 'Escoge la superficie, los colores, los sonidos y los botones.'
            : 'Choose the surface, the colors, the sounds and the buttons.',
        seconds: 4,
      ),
      HelpStep(
        image: 'arriba',
        caption: es
            ? 'Cambia la apariencia, el idioma y los permisos del teléfono.'
            : 'Change the appearance, the language and the phone permissions.',
        mark: 'apariencia',
        zoom: 1.5,
        seconds: 4,
      ),
      HelpStep(
        image: 'abajo',
        caption: es
            ? 'Al final: soporte, privacidad, términos y cerrar sesión.'
            : 'At the end: support, privacy, terms and sign out.',
        mark: 'info',
        zoom: 1.4,
        seconds: 4,
      ),
    ],
  ),
};
