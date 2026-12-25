@preconcurrency import AVFoundation
import SwiftUI

/// Lit la lumière par la caméra de l'iPhone.
///
/// L'exposition automatique d'iOS mesure la scène pour nous. On lit les réglages
/// qu'elle choisit (diaphragme fixe, vitesse, sensibilité) et on remonte à l'IL.
@MainActor
final class LightMeter: ObservableObject {

    struct Reading: Equatable {
        var aperture: Double
        var shutter: Double
        var iso: Double
        var offset: Double
    }

    enum Status: Equatable {
        case starting
        case running
        case denied
        case failed(String)
    }

    /// Plage utile du capteur de l'iPhone, à 100 ISO.
    static let usableRange: ClosedRange<Double> = -2...20

    @Published private(set) var ev100: Double?
    @Published private(set) var reading: Reading?
    @Published private(set) var status: Status = .starting
    /// Faux juste après un changement de lumière, tant que le lissage rattrape.
    private(set) var isStable = false

    /// Vrai quand la scène sort de la plage où la mesure reste fiable.
    var outOfSensorRange: Bool {
        guard let ev100 else { return false }
        return !Self.usableRange.contains(ev100)
    }

    /// Correction appliquée à chaque mesure, en IL. L'utilisateur l'ajuste une fois.
    @Published var calibration: Double {
        didSet { UserDefaults.standard.set(calibration, forKey: Self.calibrationKey) }
    }

    private static let calibrationKey = "calibrationEV"

    /// Protégés par `sessionQueue`, pas par le MainActor : AVFoundation veut
    /// que la configuration et le démarrage se fassent hors du fil principal.
    nonisolated(unsafe) let session = AVCaptureSession()
    nonisolated(unsafe) private var device: AVCaptureDevice?
    private var timer: Timer?
    private var smoothed: Double?
    private let sessionQueue = DispatchQueue(label: "posemetre.session")

    init() {
        let stored = UserDefaults.standard.object(forKey: Self.calibrationKey) as? Double
        calibration = stored ?? 0
    }

    // MARK: - Cycle de vie

    func start() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureAndRun()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                Task { @MainActor in
                    guard let self else { return }
                    if granted { self.configureAndRun() } else { self.status = .denied }
                }
            }
        default:
            status = .denied
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        sessionQueue.async { [session] in
            if session.isRunning { session.stopRunning() }
        }
    }

    private func configureAndRun() {
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            status = .failed(String(localized: "Pas de caméra arrière disponible."))
            return
        }
        device = camera

        sessionQueue.async { [weak self] in
            guard let self else { return }
            self.session.beginConfiguration()
            self.session.sessionPreset = .hd1280x720
            do {
                let input = try AVCaptureDeviceInput(device: camera)
                if self.session.canAddInput(input) {
                    self.session.addInput(input)
                } else {
                    throw NSError(domain: "posemetre", code: 1,
                                  userInfo: [NSLocalizedDescriptionKey: String(localized: "Entrée caméra refusée.")])
                }
                self.session.commitConfiguration()

                try camera.lockForConfiguration()
                if camera.isExposureModeSupported(.continuousAutoExposure) {
                    camera.exposureMode = .continuousAutoExposure
                }
                if camera.isExposurePointOfInterestSupported {
                    camera.exposurePointOfInterest = CGPoint(x: 0.5, y: 0.5)
                }
                camera.unlockForConfiguration()

                self.session.startRunning()
                Task { @MainActor in
                    self.status = .running
                    self.startPolling()
                }
            } catch {
                self.session.commitConfiguration()
                Task { @MainActor in self.status = .failed(error.localizedDescription) }
            }
        }
    }

    // MARK: - Mesure

    /// Oublie la scène d'avant : la prochaine lecture part de zéro.
    func restart() {
        smoothed = nil
        isStable = false
        ev100 = nil
    }

    private func startPolling() {
        timer?.invalidate()
        let timer = Timer(timeInterval: 0.12, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.sample() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func sample() {
        guard let device, session.isRunning else { return }

        let shutter = CMTimeGetSeconds(device.exposureDuration)
        let iso = Double(device.iso)
        let aperture = Double(device.lensAperture)
        // Écart entre l'exposition réglée et la cible du posemètre d'iOS, en IL.
        // Il vaut zéro quand l'automatisme a convergé, et compense quand il bute
        // sur ses limites, par exemple dans le noir.
        let offset = Double(device.exposureTargetOffset)

        guard shutter > 0, iso > 0, aperture > 0, shutter.isFinite, offset.isFinite else { return }

        let raw = log2((aperture * aperture) / shutter) - log2(iso / 100.0) + offset
        guard raw.isFinite else { return }

        // Lissage exponentiel : la lecture brute saute d'une image à l'autre.
        let alpha = 0.25
        smoothed = smoothed.map { $0 + alpha * (raw - $0) } ?? raw

        isStable = abs(raw - (smoothed ?? raw)) < 0.15

        reading = Reading(aperture: aperture, shutter: shutter, iso: iso, offset: offset)
        ev100 = (smoothed ?? raw) + calibration
    }

    /// Mesure sur un point précis de la scène, au lieu de la moyenne.
    func meter(at point: CGPoint) {
        guard let device, device.isExposurePointOfInterestSupported else { return }
        sessionQueue.async {
            do {
                try device.lockForConfiguration()
                device.exposurePointOfInterest = point
                if device.isExposureModeSupported(.continuousAutoExposure) {
                    device.exposureMode = .continuousAutoExposure
                }
                device.unlockForConfiguration()
            } catch {
                // Un échec ici laisse simplement la mesure sur le point précédent.
            }
        }
    }
}
