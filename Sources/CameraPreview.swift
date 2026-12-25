import AVFoundation
import SwiftUI

/// Vue dont la couche est directement l'aperçu caméra.
final class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}

/// Aperçu de la caméra. Un appui déplace le point de mesure.
struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    /// Point de mesure, dans le repère de la caméra (0 à 1).
    let onTap: (CGPoint) -> Void
    /// Position de l'appui dans la vue, pour dessiner le viseur.
    let onTapLocation: (CGPoint) -> Void

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        view.backgroundColor = .black

        let tap = UITapGestureRecognizer(target: context.coordinator,
                                         action: #selector(Coordinator.handleTap(_:)))
        view.addGestureRecognizer(tap)
        context.coordinator.view = view
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        context.coordinator.parent = self
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject {
        var parent: CameraPreview
        weak var view: PreviewView?

        init(_ parent: CameraPreview) { self.parent = parent }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view else { return }
            let location = gesture.location(in: view)
            let devicePoint = view.previewLayer.captureDevicePointConverted(fromLayerPoint: location)
            parent.onTapLocation(location)
            parent.onTap(devicePoint)
        }
    }
}
