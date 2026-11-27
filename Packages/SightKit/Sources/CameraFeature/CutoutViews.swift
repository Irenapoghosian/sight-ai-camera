import DesignSystem
import Photos
import SightCore
import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// The lifted subject, shown like a sticker: a white outline and a soft glow.
struct CutoutStickerView: View {
    let cutout: Cutout

    var body: some View {
        let image = Image(decorative: cutout.image.cgImage, scale: 1)
        image
            .resizable()
            .scaledToFit()
            // Four hard shadows trace a white outline around the transparent edges.
            .shadow(color: .white, radius: 0, x: 2, y: 0)
            .shadow(color: .white, radius: 0, x: -2, y: 0)
            .shadow(color: .white, radius: 0, x: 0, y: 2)
            .shadow(color: .white, radius: 0, x: 0, y: -2)
            .shadow(color: Color.sightAccent.opacity(0.5), radius: 18)
            .padding(24)
            .frame(maxWidth: .infinity, minHeight: 280)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .accessibilityElement()
            .accessibilityLabel("Lifted subject")
    }
}

/// "Subject lifted · 1 subject" and a Share button for the PNG sticker.
struct CutoutSummary: View {
    let cutout: Cutout
    
    @State private var isSaving = false
    @State private var didSave = false
    @State private var saveCount = 0
    @State private var saveError: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Label("Subject lifted", systemImage: "scissors")
                        .font(.subheadline.weight(.semibold))
                    Text(cutout.summary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                
                Button {
                    Task { await saveToPhotos() }
                } label: {
                    Label(
                        didSave ? "Saved" : "Save",
                        systemImage: didSave ? "checkmark" : "square.and.arrow.down"
                    )
                    .font(.subheadline.weight(.semibold))
                    .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(.bordered)
                .tint(Color.sightAccent)
                .disabled(isSaving)
                .sensoryFeedback(.success, trigger: saveCount)
                
                ShareLink(
                    item: Sticker(image: cutout.image),
                    preview: SharePreview("Sight sticker", image: Image(decorative: cutout.image.cgImage, scale: 1))
                ) {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.sightAccent)
                .foregroundStyle(.black)
            }
            
            if let saveError {
                Text(saveError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }
    
    private func saveToPhotos() async {
        isSaving = true
        defer { isSaving = false }
        saveError = nil
        
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            saveError = "Allow photo library access in Settings to save stickers."
            return
        }
        
        guard let pngData = UIImage(cgImage: cutout.image.cgImage).pngData() else {
            saveError = "Coundn't prepare sticker image."
            return
        }
        
        do {
            try await PHPhotoLibrary.shared().performChanges {
                let request = PHAssetCreationRequest.forAsset()
                let options = PHAssetResourceCreationOptions()
                options.uniformTypeIdentifier = UTType.png.identifier
                request.addResource(with: .photo, data: pngData, options: options)
            }
            saveCount += 1
            didSave = true
            Task {
                try? await Task.sleep(for: .seconds(1.5))
                didSave = false
            }
        } catch {
            saveError = "Coundn't save sticker to Photos."
        }
    }
}

/// Shown on the camera in still-only modes: Cutout needs one sharp frame, not a stream.
struct CapturePrompt: View {
    let mode: AnalysisMode
    let capture: () -> Void

    var body: some View {
        GlassCard {
            HStack(spacing: 12) {
                Image(systemName: mode.systemImage)
                    .font(.title3)
                    .foregroundStyle(Color.sightAccent)
                Text(mode.hint)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 8)
                Button(action: capture) {
                    Image(systemName: "camera.circle.fill")
                        .font(.system(size: 44))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.black, Color.sightAccent)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Capture")
                .accessibilityHint(mode.hint)
            }
        }
    }
}

/// The cutout as a PNG with transparency, for the share sheet ("Save Image", Messages…).
struct Sticker: Transferable, @unchecked Sendable {
    let image: CutoutImage

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { sticker in
            guard let data = UIImage(cgImage: sticker.image.cgImage).pngData() else {
                throw CocoaError(.fileWriteUnknown)
            }
            return data
        }
    }
}
