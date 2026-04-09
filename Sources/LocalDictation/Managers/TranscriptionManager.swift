import Foundation
import UIKit
import WhisperKit

@MainActor
final class TranscriptionManager: ObservableObject {
    @Published private(set) var isLoadingModel = false
    @Published private(set) var isTranscribing = false
    @Published private(set) var modelReady = false
    @Published private(set) var activeModel = ""
    @Published var status = "Preparing model..."

    private var whisperKit: WhisperKit?

    func initializeIfNeeded() async {
        guard whisperKit == nil, !isLoadingModel else { return }

        isLoadingModel = true
        let preferredModel = recommendedModel()
        activeModel = preferredModel
        status = "Loading \(preferredModel)..."

        do {
            let config = WhisperKitConfig(model: preferredModel)
            whisperKit = try await WhisperKit(config)
            modelReady = true
            status = "Model ready."
        } catch {
            status = "Model load failed: \(error.localizedDescription)"
            modelReady = false
        }

        isLoadingModel = false
    }

    func transcribe(fileURL: URL) async throws -> String {
        guard let whisperKit else {
            throw TranscriptionError.notInitialized
        }

        isTranscribing = true
        status = "Transcribing..."
        defer { isTranscribing = false }

        let result = try await whisperKit.transcribe(audioPath: fileURL.path)
        let text = result?.text.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        status = text.isEmpty ? "No speech detected." : "Transcription complete."
        return text
    }

    private func recommendedModel() -> String {
        // Keep defaults practical by device class; user can later expose this in settings.
        let modelName = UIDevice.current.model.lowercased()
        if modelName.contains("ipad") {
            return "small"
        }
        return "base"
    }
}

enum TranscriptionError: LocalizedError {
    case notInitialized

    var errorDescription: String? {
        switch self {
        case .notInitialized:
            return "Transcription model is not initialized."
        }
    }
}
