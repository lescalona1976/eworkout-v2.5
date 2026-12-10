// La grabación de pantalla en iOS para la 2.0 (fase 4b del cronómetro, 13-Nov-2026; doc 01, punto 22). Reescrita sobre la
// copia de eWorkout 2.0 con el mismo canal y el mismo JSON de respuesta, para que la parte de Dart y Android no cambien.
//
// Lo que corrige (360 de la fase 4, `docs/sesiones/360_FASE4_CAMARA_20261113.md`, defectos verificados):
// - `startRecordScreen` responde cuando ReplayKit de verdad arrancó (su `completionHandler`), o con el error si el usuario
//   no aceptó el aviso o no está disponible. Antes respondía «listo» siempre, antes del aviso.
// - `stopRecordScreen` responde con el archivo ya cerrado: `stopCapture`, luego `markAsFinished` y `finishWriting`, y
//   recién ahí la respuesta. Antes respondía antes de cerrarlo, y los videos podían quedar cortados.
// - Ya no copia el video a Fotos: lo guarda la app una sola vez con `gal` (antes quedaba duplicado en el carrete).
// - Si no llegan ancho y alto (o llegan en 0), usa la pantalla en píxeles reales, según la orientación al empezar.
// - Detener antes del primer cuadro ya no cierra la app: se cancela la escritura y se responde con error.
// - Sin `!` forzados sobre lo que manda Dart, la clave `addtimecode` bien escrita y la pausa responde «no implementado».
// - El audio del micrófono solo se escribe con la sesión del escritor abierta (lo de eWorkout 2.2.6, 6-Feb-2026).
// eWorkout 2.5 (9-Dic-2026, `docs/sesiones/360_AUDIO_DEL_VIDEO_20261209.md`): sin micrófono, el video lleva el sonido interno
// de la app (`.audioApp`: los sonidos del cronómetro), que antes se descartaba y dejaba el video mudo. Con micrófono, como
// antes: solo el micrófono, que es la voz de quien graba (y oye el parlante).
// Todo lo del escritor corre en una sola cola, para que los cuadros, el audio y el cierre no se pisen.
import AVFoundation
import Flutter
import ReplayKit
import UIKit

private struct RecordJson: Codable {
    var success: Bool
    var file: String
    var isProgress: Bool
    var eventname: String
    var message: String?
    var videohash: String
    var startdate: Int?
    var enddate: Int?
    var errorcode: Int?
}

public class EdScreenRecorderPlugin: NSObject, FlutterPlugin {
    private let recorder = RPScreenRecorder.shared()
    private let queue = DispatchQueue(label: "ed_screen_recorder.writer")

    private var writer: AVAssetWriter?
    private var videoInput: AVAssetWriterInput?
    private var audioInput: AVAssetWriterInput?
    private var outputPath = ""
    private var audioEnabled = false
    private var sessionStarted = false
    private var videoHash = ""
    private var startDate = 0

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "ed_screen_recorder", binaryMessenger: registrar.messenger())
        registrar.addMethodCallDelegate(EdScreenRecorderPlugin(), channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "startRecordScreen":
            start(call.arguments as? [String: Any] ?? [:], result: result)
        case "stopRecordScreen":
            stop(result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private static func now() -> Int { Int(Date().timeIntervalSince1970 * 1_000) }

    private func respond(_ result: @escaping FlutterResult, success: Bool, event: String, message: String?, code: Int? = nil, end: Int? = nil) {
        let body = RecordJson(
            success: success,
            file: outputPath,
            isProgress: false,
            eventname: event,
            message: message,
            videohash: videoHash,
            startdate: startDate,
            enddate: end,
            errorcode: code
        )
        let json = (try? JSONEncoder().encode(body)).flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
        DispatchQueue.main.async { result(json) }
    }

    // MARK: - Empezar

    private func start(_ args: [String: Any], result: @escaping FlutterResult) {
        videoHash = args["videohash"] as? String ?? ""
        startDate = EdScreenRecorderPlugin.now()
        if recorder.isRecording || writer != nil {
            respond(result, success: false, event: "startRecordScreen", message: "Already recording")
            return
        }
        guard recorder.isAvailable else {
            respond(result, success: false, event: "startRecordScreen", message: "Screen recording is not available")
            return
        }
        let name = (args["filename"] as? String ?? UUID().uuidString) + ".mp4"
        let folder = args["dirpathtosave"] as? String ?? ""
        let directory = folder.isEmpty
            ? NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
            : folder
        outputPath = (directory as NSString).appendingPathComponent(name)
        let url = URL(fileURLWithPath: outputPath)
        try? FileManager.default.removeItem(at: url)

        let (width, height) = size(args)
        let bitrate = args["videobitrate"] as? Int ?? 4_000_000
        audioEnabled = args["audioenable"] as? Bool ?? false

        do {
            let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
            let video = AVAssetWriterInput(mediaType: .video, outputSettings: [
                AVVideoCodecKey: AVVideoCodecType.h264,
                AVVideoWidthKey: width,
                AVVideoHeightKey: height,
                AVVideoCompressionPropertiesKey: [
                    AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
                    AVVideoAverageBitRateKey: bitrate,
                ] as [String: Any],
            ])
            video.expectsMediaDataInRealTime = true
            guard writer.canAdd(video) else { throw NSError(domain: "ed_screen_recorder", code: 1) }
            writer.add(video)
            // Siempre una pista de audio: con micrófono, la voz (mono); sin micrófono, el sonido de la app (estéreo).
            var audio: AVAssetWriterInput?
            var layout = AudioChannelLayout()
            layout.mChannelLayoutTag = audioEnabled ? kAudioChannelLayoutTag_Mono : kAudioChannelLayoutTag_Stereo
            let input = AVAssetWriterInput(mediaType: .audio, outputSettings: [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVNumberOfChannelsKey: audioEnabled ? 1 : 2,
                AVSampleRateKey: 44_100,
                AVEncoderBitRateKey: audioEnabled ? 64_000 : 128_000,
                AVChannelLayoutKey: Data(bytes: &layout, count: MemoryLayout<AudioChannelLayout>.size),
            ])
            input.expectsMediaDataInRealTime = true
            if writer.canAdd(input) {
                writer.add(input)
                audio = input
            }
            queue.sync {
                self.writer = writer
                self.videoInput = video
                self.audioInput = audio
                self.sessionStarted = false
            }
        } catch {
            reset()
            respond(result, success: false, event: "startRecordScreen", message: error.localizedDescription)
            return
        }

        recorder.isMicrophoneEnabled = audioEnabled
        recorder.startCapture(handler: { [weak self] sample, type, error in
            guard let self = self, error == nil, CMSampleBufferDataIsReady(sample) else { return }
            self.queue.async { self.append(sample, type: type) }
        }, completionHandler: { [weak self] error in
            guard let self = self else { return }
            if let error = error as NSError? {
                // El usuario no aceptó el aviso (RPRecordingErrorDomain -5801) u otra falla: nada quedó grabando.
                self.queue.sync { if self.writer?.status == .writing { self.writer?.cancelWriting() } }
                self.reset()
                self.respond(result, success: false, event: "startRecordScreen", message: error.localizedDescription, code: error.code)
                return
            }
            self.respond(result, success: true, event: "startRecordScreen", message: "Started Video")
        })
    }

    // El tamaño del video: el que manda Dart (píxeles reales), o la pantalla según la orientación de ahora. Siempre par.
    private func size(_ args: [String: Any]) -> (Int, Int) {
        var width = args["width"] as? Int ?? 0
        var height = args["height"] as? Int ?? 0
        if width <= 0 || height <= 0 {
            let bounds = UIScreen.main.nativeBounds
            let landscape = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first?.interfaceOrientation.isLandscape ?? false
            width = Int(landscape ? bounds.height : bounds.width)
            height = Int(landscape ? bounds.width : bounds.height)
        }
        return (width / 2 * 2, height / 2 * 2)
    }

    // Corre en `queue`. La sesión empieza con el primer cuadro de video; el audio espera a que esté abierta.
    private func append(_ sample: CMSampleBuffer, type: RPSampleBufferType) {
        guard let writer = writer else { return }
        switch type {
        case .video:
            if !sessionStarted {
                guard writer.status == .unknown, writer.startWriting() else { return }
                writer.startSession(atSourceTime: CMSampleBufferGetPresentationTimeStamp(sample))
                sessionStarted = true
            }
            if writer.status == .writing, videoInput?.isReadyForMoreMediaData == true {
                videoInput?.append(sample)
            }
        case .audioMic:
            if audioEnabled, sessionStarted, writer.status == .writing, audioInput?.isReadyForMoreMediaData == true {
                audioInput?.append(sample)
            }
        case .audioApp:
            // Sin micrófono, lo que suena en la app. Con micrófono no: el micrófono ya lo oye por el parlante.
            if !audioEnabled, sessionStarted, writer.status == .writing, audioInput?.isReadyForMoreMediaData == true {
                audioInput?.append(sample)
            }
        default:
            break
        }
    }

    // MARK: - Detener

    private func stop(result: @escaping FlutterResult) {
        guard writer != nil else {
            respond(result, success: false, event: "stopRecordScreen", message: "Not recording", end: EdScreenRecorderPlugin.now())
            return
        }
        let finish = { [weak self] in
            guard let self = self else { return }
            self.queue.async { self.finishWriting(result: result) }
        }
        if recorder.isRecording {
            // Primero se cierra la captura; recién después el archivo.
            recorder.stopCapture { _ in finish() }
        } else {
            finish()
        }
    }

    // Corre en `queue`.
    private func finishWriting(result: @escaping FlutterResult) {
        guard let writer = writer else {
            respond(result, success: false, event: "stopRecordScreen", message: "Not recording", end: EdScreenRecorderPlugin.now())
            return
        }
        guard sessionStarted, writer.status == .writing else {
            // Sin un solo cuadro no hay video: se cancela en vez de cerrar un archivo vacío.
            if writer.status == .writing { writer.cancelWriting() }
            reset()
            respond(result, success: false, event: "stopRecordScreen", message: "No frames were recorded", end: EdScreenRecorderPlugin.now())
            return
        }
        videoInput?.markAsFinished()
        audioInput?.markAsFinished()
        writer.finishWriting { [weak self] in
            guard let self = self else { return }
            let ok = writer.status == .completed
            let message = ok ? "stopRecordScreenFromApp" : (writer.error?.localizedDescription ?? "Could not finish the video")
            self.respond(result, success: ok, event: "stopRecordScreen", message: message, end: EdScreenRecorderPlugin.now())
            self.reset()
        }
    }

    private func reset() {
        queue.async {
            self.writer = nil
            self.videoInput = nil
            self.audioInput = nil
            self.sessionStarted = false
        }
    }
}
