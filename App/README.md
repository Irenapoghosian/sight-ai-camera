//
//  README.md.swift
//  Sight
//
//  Created by Iren Poghosyan on 20.11.26.
//
# Sight

Real-time on-device visual intelligence for iOS built with SwiftUI, AVFoundation, Vision, and Core ML.

## Highlights

- **100% On-Device & Privacy-First**: Camera frames, classifications, object detections, OCR, and subject cutouts are processed locally without network uploads or user tracking (`PrivacyInfo.xcprivacy`).
- **Four Analysis Modes**:
  - **Classify**: Real-time scene & object classification via `VNClassifyImageRequest`.
  - **Objects**: Bounding-box detection & object counts via Core ML (`YOLOv3Tiny` family with newer detector support) and `VNCoreMLRequest`.
  - **Text**: Fast live OCR and accurate still-photo text recognition with reading-order sorting and one-tap copy via `VNRecognizeTextRequest`.
  - **Cutout**: Still-frame subject lifting with transparent background using `VNGenerateForegroundInstanceMaskRequest`, complete with **Save to Photos** (PNG) and **Share** support.
- **Frame Throttling & Backpressure**: Prevents queue buildup during live camera streaming so UI and inference stay responsive.
- **Hardware Torch Control**: Toggle the back camera torch directly from the camera bar (helpful for low-light text reading) and automatically turn it off when stopping.

## Architecture (`SightKit`)

Sight is organized into modular Swift packages / targets with clear boundaries:

- **`SightCore`**: Domain models (`AnalysisMode`, `AnalysisResult`, `Classification`, `DetectedObject`, `RecognizedText`, `Cutout`), result filtering/sorting rules (`ResultRules`), geometry helpers (`OverlayGeometry`), performance tracking (`PerformanceMeter`), and shared Core Image context (`SightImageContext`).
- **`CameraCapture`**: `AVFoundation` camera lifecycle, permission handling, upright frame delivery (`AnalysisImage`), backpressure/throttling, and torch control behind the `CameraSource` protocol.
- **`VisionAnalyzers`**: On-device analyzers (`ClassificationAnalyzer`, `ObjectDetectionAnalyzer`, `TextAnalyzer`, `CutoutAnalyzer`) and lazy model loading (`ModelLoader`).
- **`DesignSystem`**: Reusable visual components, typography/formatting helpers (`SightFormat`), and color palette tokens (`LabelPalette`, `Color.sightAccent`).
- **`CameraFeature`**: `@Observable` state management (`CameraViewModel`) and SwiftUI screens/overlays (`CameraScreen`, bounding-box overlays, still/photo analysis views, and sticker export).

## Requirements & Setup

- Xcode 16+ / iOS 17+ deployment target
- Real iOS device recommended for live camera and hardware torch testing (Simulator supports UI/ViewModel tests with CPU fallback for Vision/Core ML)
- Ensure `NSCameraUsageDescription` (and `NSPhotoLibraryAddUsageDescription` if saving stickers) are configured in the app target properties.

## Running Tests

Run unit tests in Xcode with `Cmd + U` or via `xcodebuild` / `swift test` for package targets (`SightCoreTests`, `DesignSystemTests`, `CameraFeatureTests`).

