// El reloj de quien mira (fase 7): sigue solo entre una respuesta y la siguiente, para que avance suave. Es lógica pura, con el tiempo
// inyectado, para probarla sin esperar.
//
// El API manda el reloj de quien cronometra adelantado a la respuesta. Lo único que no puede saber es cuánto tardó cada viaje por la
// red, y eso siempre lo deja corto. Por eso manda el mayor: si el mío va adelante, va mejor y no retrocede. Solo si la diferencia es
// grande (el otro teléfono retomó, o es otro trabajo) se acomoda al que llegó.
class LiveClock {
  LiveClock({int Function()? readMs}) : _read = readMs ?? _stopwatch();

  static int Function() _stopwatch() {
    final watch = Stopwatch()..start();
    return () => watch.elapsedMilliseconds;
  }

  static const maxLeadMs = 3000;

  final int Function() _read;
  int _base = 0;
  int _since = 0;
  bool _running = false;

  int get ms => _running ? _base + _read() - _since : _base;

  void sync(int elapsedMs, {required bool running}) {
    if (running && _running && ms > elapsedMs && ms - elapsedMs <= maxLeadMs) return;
    _base = elapsedMs;
    _since = _read();
    _running = running;
  }
}
