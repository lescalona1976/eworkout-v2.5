// Los botones de volumen en iOS, para el cronómetro de eAuction 2.0 (13-Nov-2026; doc 01, cronómetro, punto 13).
//
// iOS no entrega los botones como teclas. Mientras Dart escucha:
// - se observa `outputVolume` de la sesión de audio; cada cambio es una pulsación, hacia arriba o hacia abajo;
// - el volumen se devuelve enseguida a su punto de partida, con un MPVolumeView oculto, que además evita el aviso del
//   sistema en pantalla;
// - el punto de partida queda entre 1/16 y 15/16: en el tope, el botón no cambia el volumen y no habría evento (lección
//   de eWorkout, 21-Nov-2025);
// - si la sesión se interrumpe (llamada, otra app) o la app vuelve a primer plano, se reactiva: en eWorkout los botones
//   dejaban de responder a los 5-10 minutos (24-Nov-2025).
// Al dejar de escuchar, el volumen vuelve a donde estaba el usuario.
import AVFoundation
import Flutter
import MediaPlayer
import UIKit

public class VolumeKeysPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  // Un paso de volumen en iOS: 1/16.
  private static let step: Float = 1.0 / 16.0
  // Margen para reconocer el volumen que el plugin mismo acaba de poner.
  private static let tolerance: Float = 0.001

  private var sink: FlutterEventSink?
  private var observation: NSKeyValueObservation?
  private var volumeView: MPVolumeView?
  private var observers: [NSObjectProtocol] = []
  private var original: Float = 0
  private var baseline: Float = 0

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterEventChannel(name: "volume_keys/events", binaryMessenger: registrar.messenger())
    channel.setStreamHandler(VolumeKeysPlugin())
  }

  public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    start()
    return nil
  }

  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    stop()
    sink = nil
    return nil
  }

  private func start() {
    let session = AVAudioSession.sharedInstance()
    // Sin categoría propia, la de fábrica (soloAmbient) apagaría la música de otras apps al activarse. Si otra parte de
    // la app ya eligió la suya (los sonidos del cronómetro, la grabación), se respeta.
    if session.category == .soloAmbient {
      try? session.setCategory(.playback, options: [.mixWithOthers])
    }
    try? session.setActive(true)

    original = session.outputVolume
    baseline = min(max(original, Self.step), 1 - Self.step)
    installVolumeView()
    if abs(baseline - original) > Self.tolerance { setSystemVolume(baseline) }

    observation = session.observe(\.outputVolume, options: [.new]) { [weak self] _, change in
      guard let volume = change.newValue else { return }
      DispatchQueue.main.async { self?.volumeChanged(volume) }
    }

    let center = NotificationCenter.default
    observers.append(
      center.addObserver(forName: AVAudioSession.interruptionNotification, object: session, queue: .main) {
        [weak self] note in
        let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
        if raw == AVAudioSession.InterruptionType.ended.rawValue { self?.reactivate() }
      })
    observers.append(
      center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) {
        [weak self] _ in self?.reactivate()
      })
  }

  private func stop() {
    observation?.invalidate()
    observation = nil
    observers.forEach { NotificationCenter.default.removeObserver($0) }
    observers.removeAll()
    guard let view = volumeView else { return }
    if abs(AVAudioSession.sharedInstance().outputVolume - original) > Self.tolerance { setSystemVolume(original) }
    // Se quita después, para que el slider alcance a devolver el volumen sin mostrar el aviso del sistema.
    volumeView = nil
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { view.removeFromSuperview() }
  }

  private func reactivate() {
    guard observation != nil else { return }
    try? AVAudioSession.sharedInstance().setActive(true)
    if volumeView?.superview == nil { installVolumeView() }
  }

  private func volumeChanged(_ volume: Float) {
    guard sink != nil, abs(volume - baseline) > Self.tolerance else { return }
    sink?(volume > baseline ? "up" : "down")
    setSystemVolume(baseline)
  }

  // Un MPVolumeView en la ventana, fuera de la vista y casi transparente: sin él, iOS muestra su aviso de volumen y el
  // slider no se puede mover.
  private func installVolumeView() {
    guard volumeView == nil || volumeView?.superview == nil else { return }
    let view = volumeView ?? MPVolumeView(frame: CGRect(x: -1000, y: -1000, width: 1, height: 1))
    view.alpha = 0.01
    view.isUserInteractionEnabled = false
    keyWindow()?.addSubview(view)
    volumeView = view
  }

  private func setSystemVolume(_ value: Float) {
    guard let slider = volumeView?.subviews.compactMap({ $0 as? UISlider }).first else { return }
    // El slider recién creado tarda un ciclo en responder.
    DispatchQueue.main.async { slider.setValue(value, animated: false) }
  }

  private func keyWindow() -> UIWindow? {
    UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }
  }
}
