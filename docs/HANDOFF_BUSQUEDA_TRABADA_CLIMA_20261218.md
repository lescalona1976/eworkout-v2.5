# Handoff: la búsqueda de la ubicación puede quedar trabada (clima del cronómetro)

**De:** la sesión de eAuction 2.0, 18-Dic-2026, al aplicar el apéndice del 16-Dic. **Para:** eWorkout 2.5 (360, respaldo y el sí de Luis).

En `DeviceChronoLocation._searchNow()`:

```dart
Future<Position> _searchNow() => _search ??= () async {
  try { ... await _geo.getCurrentPosition(...) ... } finally { _search = null; }
}();
```

Si `getCurrentPosition` lanza en el acto (sin devolver un Future), el cuerpo async corre entero antes de la primera espera: el
`finally` pone `_search = null` **antes** de que `??=` guarde el Future, y luego `??=` guarda el Future fallido. Desde ahí, cada
`current()` recibe ese mismo error y no se vuelve a buscar mientras la app esté abierta.

Arreglo en eAuction (la prueba nueva falla con el código de arriba y pasa con este):

```dart
Future<Position> _searchNow() => _search ??= _locateNow().whenComplete(() => _search = null);

Future<Position> _locateNow() async {
  final position = await _geo.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: timeLimit),
  );
  _found = position;
  return position;
}
```

Prueba (en el `_FakeGeolocator`, `bool throwsAtOnce` que lanza `LocationServiceDisabledException` antes de `return current()`):
falla en el acto → `current()` es nulo; luego, con un GPS que responde, el siguiente `current()` trae el punto y `currentCalls` es 2.
