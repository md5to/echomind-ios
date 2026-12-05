import Foundation
import AVFoundation
import Observation

/// Records and plays stories. Audio never leaves the phone.
@MainActor
@Observable
final class Recorder: NSObject, AVAudioPlayerDelegate {
    enum Mode { case idle, recording, playing }
    var mode: Mode = .idle
    var elapsed: Double = 0
    var level: Double = 0
    var levels: [Double] = Array(repeating: 0.05, count: 40)
    var denied = false
    var playingFile: String?

    @ObservationIgnored private var recorder: AVAudioRecorder?
    @ObservationIgnored private var player: AVAudioPlayer?
    @ObservationIgnored private var timer: Timer?

    func requestPermission() async -> Bool {
        let ok = await withCheckedContinuation { (c: CheckedContinuation<Bool, Never>) in
            AVAudioApplication.requestRecordPermission { c.resume(returning: $0) }
        }
        denied = !ok
        return ok
    }

    func start(into dir: URL) async -> String? {
        guard await requestPermission() else { return nil }
        stopPlaying()
        let name = "echo-\(UUID().uuidString).m4a"
        let url = dir.appendingPathComponent(name)
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        do {
            let s = AVAudioSession.sharedInstance()
            try s.setCategory(.playAndRecord, mode: .spokenAudio, options: [.defaultToSpeaker, .allowBluetooth])
            try s.setActive(true)
            let r = try AVAudioRecorder(url: url, settings: settings)
            r.isMeteringEnabled = true
            r.record()
            recorder = r
            mode = .recording
            elapsed = 0
            levels = Array(repeating: 0.05, count: 40)
            startTimer()
            return name
        } catch {
            return nil
        }
    }

    func stopRecording() -> Double {
        let t = recorder?.currentTime ?? elapsed
        recorder?.stop()
        recorder = nil
        timer?.invalidate()
        mode = .idle
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        return max(t, elapsed)
    }

    func play(_ url: URL, file: String) {
        stopPlaying()
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
            try AVAudioSession.sharedInstance().setActive(true)
            let p = try AVAudioPlayer(contentsOf: url)
            p.delegate = self
            p.play()
            player = p
            playingFile = file
            mode = .playing
            elapsed = 0
            startTimer()
        } catch {
            mode = .idle
        }
    }

    func stopPlaying() {
        player?.stop()
        player = nil
        playingFile = nil
        if mode == .playing { mode = .idle }
        timer?.invalidate()
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in self.stopPlaying() }
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private func tick() {
        if let r = recorder {
            r.updateMeters()
            elapsed = r.currentTime
            let db = Double(r.averagePower(forChannel: 0))
            let norm = max(0.05, min(1, (db + 55) / 55))
            level = norm
            levels.removeFirst()
            levels.append(norm)
        } else if let p = player {
            elapsed = p.currentTime
        }
    }
}
