import SwiftUI

/// Recording studio for one question: record → words appear → keep.
struct Studio: View {
    @Environment(Vault.self) private var vault
    @Environment(Recorder.self) private var recorder
    @Environment(\.dismiss) private var dismiss
    var questionKey: String

    enum Phase { case ready, recording, review }
    @State private var phase: Phase = .ready
    @State private var file: String?
    @State private var seconds: Double = 0
    @State private var text = ""
    @State private var transcribing = false
    @State private var writeOnly = false

    var body: some View {
        NavigationStack {
            ZStack {
                StudioBackdrop()
                ScrollView {
                    VStack(spacing: 24) {
                        PaperCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(chapterTitle.uppercased()).font(.system(size: 12, weight: .bold, design: .rounded))
                                    .tracking(1.4).foregroundStyle(Ink.ember)
                                Text(Interview.question(for: questionKey) ?? "")
                                    .font(Ink.serif(24)).foregroundStyle(Ink.night)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        switch phase {
                        case .ready: readyView
                        case .recording: recordingView
                        case .review: reviewView
                        }
                    }
                    .padding(20)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { cancel() }.foregroundStyle(Ink.amber)
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .interactiveDismissDisabled(phase == .recording)
    }

    private var chapterTitle: String {
        Interview.chapter(String(questionKey.split(separator: ":").first ?? ""))?.title ?? ""
    }

    private var readyView: some View {
        VStack(spacing: 22) {
            Reels(spinning: false)
            Text("Take your time. Pause whenever you like —\nthere is no wrong answer.")
                .font(.system(size: 16, design: .rounded)).foregroundStyle(Ink.mist).multilineTextAlignment(.center)
            Button { Task { await begin() } } label: {
                ZStack {
                    Circle().fill(Ink.ember).frame(width: 96, height: 96)
                    Circle().stroke(Ink.paper.opacity(0.5), lineWidth: 4).frame(width: 112, height: 112)
                    Image(systemName: "mic.fill").font(.system(size: 34, weight: .bold)).foregroundStyle(Ink.paper)
                }
            }
            .accessibilityLabel("Start recording")
            if recorder.denied {
                Text("Microphone is off for EchoMind. Turn it on in Settings, or write your story instead.")
                    .font(.footnote).foregroundStyle(Ink.amber).multilineTextAlignment(.center)
            }
            Button("Write it instead") { writeOnly = true; phase = .review }
                .font(.system(size: 16, weight: .medium, design: .rounded)).foregroundStyle(Ink.amber)
        }
    }

    private var recordingView: some View {
        VStack(spacing: 22) {
            Reels(spinning: true)
            Text(TapeTime.text(recorder.elapsed)).font(.system(size: 44, weight: .light, design: .monospaced)).foregroundStyle(Ink.paper)
            LevelBars(levels: recorder.levels)
            Button { finish() } label: {
                ZStack {
                    Circle().fill(Ink.paper).frame(width: 96, height: 96)
                    RoundedRectangle(cornerRadius: 8).fill(Ink.ember).frame(width: 34, height: 34)
                }
            }
            .accessibilityLabel("Stop recording")
            Text("Tap to finish").font(.footnote).foregroundStyle(Ink.mist)
        }
    }

    private var reviewView: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let f = file {
                HStack(spacing: 14) {
                    Button {
                        if recorder.playingFile == f { recorder.stopPlaying() } else { recorder.play(vault.audioDir.appendingPathComponent(f), file: f) }
                    } label: {
                        Image(systemName: recorder.playingFile == f ? "stop.fill" : "play.fill")
                            .font(.system(size: 20, weight: .bold)).foregroundStyle(Ink.night)
                            .frame(width: 54, height: 54).background(Ink.amber, in: Circle())
                    }
                    VStack(alignment: .leading) {
                        Text("Your recording").font(.system(size: 16, weight: .semibold, design: .rounded)).foregroundStyle(Ink.paper)
                        Text(TapeTime.text(seconds)).font(.system(size: 14, design: .monospaced)).foregroundStyle(Ink.mist)
                    }
                    Spacer()
                }
            }
            HStack {
                Text(writeOnly ? "Your story" : "Your words").font(Ink.serif(20)).foregroundStyle(Ink.paper)
                Spacer()
                if transcribing { ProgressView().tint(Ink.amber); Text("Listening…").font(.footnote).foregroundStyle(Ink.mist) }
            }
            TextEditor(text: $text)
                .font(.system(size: 17, design: .serif))
                .scrollContentBackground(.hidden)
                .foregroundStyle(Ink.night)
                .frame(minHeight: 200)
                .padding(12)
                .background(Ink.paper, in: RoundedRectangle(cornerRadius: 16))
            Text(writeOnly ? "Type as much or as little as you like." : "Fix any words the iPhone heard wrong. The audio is kept too.")
                .font(.footnote).foregroundStyle(Ink.mist)
            Button("Keep this story") { keep() }
                .buttonStyle(AmberButton())
                .disabled(file == nil && text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            if !writeOnly {
                Button("Record again") { redo() }.buttonStyle(AmberButton(filled: false))
            }
        }
    }

    private func begin() async {
        if let f = await recorder.start(into: vault.audioDir) {
            file = f
            phase = .recording
        }
    }

    private func finish() {
        seconds = recorder.stopRecording()
        phase = .review
        guard let f = file else { return }
        transcribing = true
        Task {
            let words = await Scribe.transcribe(vault.audioDir.appendingPathComponent(f))
            transcribing = false
            if let words, text.isEmpty { text = words }
        }
    }

    private func keep() {
        recorder.stopPlaying()
        let s = Story(questionKey: questionKey, created: Date(), audioFile: file, seconds: seconds,
                      text: text.trimmingCharacters(in: .whitespacesAndNewlines))
        vault.add(s)
        dismiss()
    }

    private func redo() {
        recorder.stopPlaying()
        if let f = file { try? FileManager.default.removeItem(at: vault.audioDir.appendingPathComponent(f)) }
        file = nil; text = ""; seconds = 0
        phase = .ready
    }

    private func cancel() {
        if phase == .recording { _ = recorder.stopRecording() }
        recorder.stopPlaying()
        if let f = file { try? FileManager.default.removeItem(at: vault.audioDir.appendingPathComponent(f)) }
        dismiss()
    }
}
