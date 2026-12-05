import Foundation
import Speech

/// Turns a recording into text on the device when the iPhone supports it.
enum Scribe {
    static func transcribe(_ url: URL) async -> String? {
        let status = await withCheckedContinuation { (c: CheckedContinuation<SFSpeechRecognizerAuthorizationStatus, Never>) in
            SFSpeechRecognizer.requestAuthorization { c.resume(returning: $0) }
        }
        guard status == .authorized, let r = SFSpeechRecognizer(), r.isAvailable else { return nil }
        let req = SFSpeechURLRecognitionRequest(url: url)
        if r.supportsOnDeviceRecognition { req.requiresOnDeviceRecognition = true }
        req.shouldReportPartialResults = false
        return await withCheckedContinuation { (c: CheckedContinuation<String?, Never>) in
            var done = false
            r.recognitionTask(with: req) { result, error in
                if done { return }
                if let result, result.isFinal {
                    done = true
                    c.resume(returning: result.bestTranscription.formattedString)
                } else if error != nil {
                    done = true
                    c.resume(returning: nil)
                }
            }
        }
    }
}
