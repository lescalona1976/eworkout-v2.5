import 'package:eworkout/features/live/live_clock.dart';
import 'package:flutter_test/flutter_test.dart';

// El reloj de quien mira: sigue solo, no retrocede por un retraso de la red, y se acomoda si la diferencia es de verdad.
void main() {
  late int now;
  late LiveClock clock;
  setUp(() {
    now = 0;
    clock = LiveClock(readMs: () => now);
  });

  test('corre solo entre una respuesta y la siguiente', () {
    clock.sync(10000, running: true);
    now = 1500;
    expect(clock.ms, 11500);
  });

  test('una respuesta atrasada no lo hace retroceder; una adelantada lo pone al día', () {
    clock.sync(10000, running: true);
    now = 2000;
    clock.sync(11400, running: true);
    expect(clock.ms, 12000);
    clock.sync(12600, running: true);
    expect(clock.ms, 12600);
  });

  test('con una diferencia grande manda la que llegó', () {
    clock.sync(60000, running: true);
    now = 1000;
    clock.sync(5000, running: true);
    expect(clock.ms, 5000);
  });

  test('detenido queda en el tiempo exacto que llegó', () {
    clock.sync(10000, running: true);
    now = 2000;
    clock.sync(11900, running: false);
    now = 9000;
    expect(clock.ms, 11900);
  });
}
