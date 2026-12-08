import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_failure.dart';
import '../../core/network/connectivity_controller.dart';
import '../../core/session/session_controller.dart';
import '../../core/storage/preferences.dart';
import 'me_api.dart';

// Las preferencias del cronómetro de la 2.3.1 (`cmp_preferences.dart`): 12, con sus claves y sus valores por defecto (02-MAS,
// 3.5). La 2.3.1 las guardaba como texto; aquí van con su tipo, como las guarda el API.
enum WorkoutSurface {
  artificial('Artificial'),
  dirt('Dirt'),
  turf('Turf');

  const WorkoutSurface(this.code);

  final String code;

  static WorkoutSurface parse(Object? value) =>
      values.firstWhere((surface) => surface.code == value, orElse: () => WorkoutSurface.dirt);
}

// El color del caballo que aún no tiene pelaje asignado, con los nombres de la 2.3.1 (`app_constants.dart:520`).
enum UnassignedCoat {
  unassigned('Unassigned'),
  black('Black'),
  chestnut('Chestnut'),
  brown('Brown / Dark Brown'),
  grey('Grey / Roan'),
  white('White');

  const UnassignedCoat(this.code);

  final String code;

  static UnassignedCoat parse(Object? value) =>
      values.firstWhere((coat) => coat.code == value, orElse: () => UnassignedCoat.unassigned);
}

// Las cinco preferencias de color, por su clave.
enum ChronometerColor { workout, lap, partial, total, speed }

@immutable
class ChronometerPreferences {
  const ChronometerPreferences({
    this.workoutSurface = WorkoutSurface.dirt,
    this.unassignedHorseColor = UnassignedCoat.unassigned,
    this.workoutColor = defaultInk,
    this.lapFontColor = defaultInk,
    this.partialFontColor = defaultInk,
    this.totalFontColor = defaultInk,
    this.speedFontColor = defaultInk,
    this.isFirstCall = false,
    this.isPaddock = false,
    this.isHorseRunning = false,
    this.isSaveOnStop = false,
    this.useVolumeButtons = true,
  });

  // 0xFF000000, el negro opaco de la 2.3.1.
  static const defaultInk = 4278190080;
  static const _maxArgb = 4294967295;

  final WorkoutSurface workoutSurface;
  final UnassignedCoat unassignedHorseColor;
  final int workoutColor;
  final int lapFontColor;
  final int partialFontColor;
  final int totalFontColor;
  final int speedFontColor;
  final bool isFirstCall;
  final bool isPaddock;
  final bool isHorseRunning;
  final bool isSaveOnStop;
  final bool useVolumeButtons;

  // Tolerante, como el API: lo que falte o no valga toma su valor por defecto. Acepta también el texto de la 2.3.1
  // («4278190080», «true»).
  factory ChronometerPreferences.fromJson(Map<String, dynamic> json) {
    int color(String key) {
      final value = json[key];
      final parsed = value is int ? value : int.tryParse('${value ?? ''}');
      return parsed != null && parsed >= 0 && parsed <= _maxArgb ? parsed : defaultInk;
    }

    bool flag(String key, bool fallback) => switch (json[key]) {
      final bool value => value,
      final String text when text.toLowerCase() == 'true' => true,
      final String text when text.toLowerCase() == 'false' => false,
      _ => fallback,
    };

    return ChronometerPreferences(
      workoutSurface: WorkoutSurface.parse(json['workoutSurface']),
      unassignedHorseColor: UnassignedCoat.parse(json['unassignedHorseColor']),
      workoutColor: color('workoutColor'),
      lapFontColor: color('lapFontColor'),
      partialFontColor: color('partialFontColor'),
      totalFontColor: color('totalFontColor'),
      speedFontColor: color('speedFontColor'),
      isFirstCall: flag('isFirstCall', false),
      isPaddock: flag('isPaddock', false),
      isHorseRunning: flag('isHorseRunning', false),
      isSaveOnStop: flag('isSaveOnStop', false),
      useVolumeButtons: flag('useVolumeButtons', true),
    );
  }

  // Las 12 claves de la 2.3.1, las mismas del API.
  static const keys = [
    'workoutSurface',
    'unassignedHorseColor',
    'workoutColor',
    'lapFontColor',
    'partialFontColor',
    'totalFontColor',
    'speedFontColor',
    'isFirstCall',
    'isPaddock',
    'isHorseRunning',
    'isSaveOnStop',
    'useVolumeButtons',
  ];

  Map<String, Object> toJson() => {
    'workoutSurface': workoutSurface.code,
    'unassignedHorseColor': unassignedHorseColor.code,
    'workoutColor': workoutColor,
    'lapFontColor': lapFontColor,
    'partialFontColor': partialFontColor,
    'totalFontColor': totalFontColor,
    'speedFontColor': speedFontColor,
    'isFirstCall': isFirstCall,
    'isPaddock': isPaddock,
    'isHorseRunning': isHorseRunning,
    'isSaveOnStop': isSaveOnStop,
    'useVolumeButtons': useVolumeButtons,
  };

  int colorOf(ChronometerColor which) => switch (which) {
    ChronometerColor.workout => workoutColor,
    ChronometerColor.lap => lapFontColor,
    ChronometerColor.partial => partialFontColor,
    ChronometerColor.total => totalFontColor,
    ChronometerColor.speed => speedFontColor,
  };

  ChronometerPreferences withColor(ChronometerColor which, int value) => copyWith(
    workoutColor: which == ChronometerColor.workout ? value : null,
    lapFontColor: which == ChronometerColor.lap ? value : null,
    partialFontColor: which == ChronometerColor.partial ? value : null,
    totalFontColor: which == ChronometerColor.total ? value : null,
    speedFontColor: which == ChronometerColor.speed ? value : null,
  );

  ChronometerPreferences copyWith({
    WorkoutSurface? workoutSurface,
    UnassignedCoat? unassignedHorseColor,
    int? workoutColor,
    int? lapFontColor,
    int? partialFontColor,
    int? totalFontColor,
    int? speedFontColor,
    bool? isFirstCall,
    bool? isPaddock,
    bool? isHorseRunning,
    bool? isSaveOnStop,
    bool? useVolumeButtons,
  }) => ChronometerPreferences(
    workoutSurface: workoutSurface ?? this.workoutSurface,
    unassignedHorseColor: unassignedHorseColor ?? this.unassignedHorseColor,
    workoutColor: workoutColor ?? this.workoutColor,
    lapFontColor: lapFontColor ?? this.lapFontColor,
    partialFontColor: partialFontColor ?? this.partialFontColor,
    totalFontColor: totalFontColor ?? this.totalFontColor,
    speedFontColor: speedFontColor ?? this.speedFontColor,
    isFirstCall: isFirstCall ?? this.isFirstCall,
    isPaddock: isPaddock ?? this.isPaddock,
    isHorseRunning: isHorseRunning ?? this.isHorseRunning,
    isSaveOnStop: isSaveOnStop ?? this.isSaveOnStop,
    useVolumeButtons: useVolumeButtons ?? this.useVolumeButtons,
  );

  @override
  bool operator ==(Object other) => other is ChronometerPreferences && mapEquals(other.toJson(), toJson());

  @override
  int get hashCode => Object.hashAll(toJson().values);
}

// Local primero (CLAUDE.md; Luis, 8-Dic, recomendación 3): cada cambio se guarda al instante en el teléfono con la hora del
// teléfono y queda «por subir»; después se sube a la cuenta (`PUT /me/preferences`). Gana la marca más reciente, la misma regla
// del API: si la cuenta tiene algo más nuevo (otro teléfono), se adopta. Se sincroniza al entrar, al cambiar algo y al volver
// la señal. Sin red no se pierde nada: queda por subir.
//
// Las de una cuenta nunca suben a otra: llevan su dueño. Si entra otra cuenta en el teléfono, manda lo de la cuenta nueva
// (por eso cerrar sesión avisa si algo quedó sin subir).
class ChronometerPreferencesController extends Notifier<ChronometerPreferences> {
  Future<void>? _syncing;
  bool _again = false;

  AppPreferences get _store => ref.read(preferencesProvider);

  @override
  ChronometerPreferences build() {
    ref.listen<SessionStatus>(sessionProvider.select((session) => session.status), (previous, next) {
      if (next == SessionStatus.signedIn && previous != SessionStatus.signedIn) unawaited(sync());
    });
    ref.listen<NetworkStatus>(connectivityProvider, (previous, next) {
      if (NetworkStatus.recovered(previous, next) && _store.chronometerPending) unawaited(sync());
    });
    return _decode(ref.watch(preferencesProvider).chronometerJson);
  }

  static ChronometerPreferences _decode(String? raw) {
    if (raw == null) return const ChronometerPreferences();
    try {
      return ChronometerPreferences.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return const ChronometerPreferences();
    }
  }

  // Si quedó algo sin subir a la cuenta.
  bool get pending => _store.chronometerPending;

  // Todo cambio pasa por aquí: el teléfono y el estado de «sin subir» quedan al día.
  Future<void> _save({
    required String json,
    required DateTime? updatedAt,
    required bool pending,
    required String? owner,
  }) async {
    await _store.saveChronometer(json: json, updatedAt: updatedAt, pending: pending, owner: owner);
    if (ref.mounted) ref.read(chronometerPendingProvider.notifier).set(pending);
  }

  // Un cambio del usuario: al teléfono ya, y a la cuenta en cuanto se pueda.
  Future<void> change(ChronometerPreferences next) async {
    if (next == state) return;
    state = next;
    final owner = ref.read(sessionProvider).user?.id ?? _store.chronometerOwner;
    // La hora al milisegundo, como la guarda y la compara el API.
    final now = DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch, isUtc: true);
    await _save(json: jsonEncode(next.toJson()), updatedAt: now, pending: true, owner: owner);
    unawaited(sync());
  }

  // La cuenta se borró: lo suyo en el teléfono vuelve a los valores de fábrica.
  Future<void> reset() async {
    state = const ChronometerPreferences();
    await _save(json: jsonEncode(state.toJson()), updatedAt: null, pending: false, owner: null);
  }

  // Una sola sincronía a la vez; si se pide otra mientras corre, se repite al terminar, y quien espera, espera las dos.
  Future<void> sync() {
    if (_syncing != null) _again = true;
    return _syncing ??= _syncLoop().whenComplete(() => _syncing = null);
  }

  Future<void> _syncLoop() async {
    do {
      _again = false;
      await _sync();
    } while (_again && ref.mounted);
  }

  Future<void> _sync() async {
    final session = ref.read(sessionProvider);
    final idUser = session.user?.id;
    if (!session.isSignedIn || idUser == null) return;
    final api = ref.read(meApiProvider);
    try {
      final owner = _store.chronometerOwner;
      final local = _store.chronometerUpdatedAt;
      if (owner != null && owner != idUser) {
        // Son de otra cuenta: no suben. Manda lo de la cuenta que entró.
        await _adopt(await api.preferences(), idUser);
      } else if (_store.chronometerPending && local != null) {
        final sent = state;
        final saved = await api.savePreferences(sent.toJson(), local);
        // Si el usuario cambió algo mientras subía, lo nuevo se queda y sube en la vuelta siguiente.
        if (_store.chronometerUpdatedAt == local && state == sent) await _adopt(saved, idUser);
      } else {
        final remote = await api.preferences();
        final remoteAt = remote.updatedAt;
        if (remoteAt != null && (local == null || remoteAt.isAfter(local))) {
          await _adopt(remote, idUser);
        } else if (_store.chronometerPending) {
          // Lo traído de la 2.3.1 y la cuenta sin nada: sube con la hora de ahora.
          final saved = await api.savePreferences(state.toJson(), DateTime.now().toUtc());
          await _adopt(saved, idUser);
        } else if (owner == null) {
          await _save(json: jsonEncode(state.toJson()), updatedAt: local, pending: false, owner: idUser);
        }
      }
    } on ApiFailure catch (failure) {
      // Sin red o con el servidor caído, queda por subir: se intenta al volver la señal.
      debugPrint('ChronometerPreferences.sync => $failure');
    }
  }

  Future<void> _adopt(StoredPreferences stored, String idUser) async {
    if (!ref.mounted) return;
    final next = ChronometerPreferences.fromJson(stored.chronometer);
    state = next;
    await _save(json: jsonEncode(next.toJson()), updatedAt: stored.updatedAt, pending: false, owner: idUser);
  }
}

final chronometerPreferencesProvider = NotifierProvider<ChronometerPreferencesController, ChronometerPreferences>(
  ChronometerPreferencesController.new,
);

// Si las preferencias del cronómetro tienen algo sin subir a la cuenta (ya no se muestra fijo en su pantalla: el aviso corto lo dice).
class ChronometerPendingController extends Notifier<bool> {
  @override
  bool build() => ref.watch(preferencesProvider).chronometerPending;

  void set(bool value) => state = value;
}

final chronometerPendingProvider = NotifierProvider<ChronometerPendingController, bool>(
  ChronometerPendingController.new,
);
