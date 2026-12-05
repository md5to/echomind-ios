import Foundation
import Observation

struct Storyteller: Codable, Equatable {
    var name: String
    var appleUser: String?
    var guest: Bool
}

struct Story: Codable, Identifiable, Equatable {
    var id = UUID()
    var questionKey: String
    var created: Date
    var audioFile: String?
    var seconds: Double
    var text: String
    var favorite = false
}

struct TimeCapsule: Codable, Identifiable, Equatable {
    var id = UUID()
    var title: String
    var forWhom: String
    var note: String
    var storyIDs: [UUID]
    var sealedOn: Date
    var openOn: Date
}

struct VaultData: Codable {
    var teller: Storyteller?
    var stories: [Story] = []
    var capsules: [TimeCapsule] = []
    var pro = false
    var reminders = false
}

/// Everything lives on this iPhone: a JSON file plus audio files in Documents/Echoes.
@MainActor
@Observable
final class Vault {
    var data = VaultData() { didSet { save() } }

    @ObservationIgnored private let file: URL
    @ObservationIgnored let audioDir: URL

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        file = docs.appendingPathComponent("echomind-vault.json")
        audioDir = docs.appendingPathComponent("Echoes", isDirectory: true)
        try? FileManager.default.createDirectory(at: audioDir, withIntermediateDirectories: true)
        if let d = try? Data(contentsOf: file), let v = try? JSONDecoder().decode(VaultData.self, from: d) {
            data = v
        }
    }

    private func save() {
        guard let d = try? JSONEncoder().encode(data) else { return }
        try? d.write(to: file, options: [.atomic, .completeFileProtection])
    }

    var answered: Set<String> { Set(data.stories.map { $0.questionKey }) }

    func stories(in chapter: String) -> [Story] {
        data.stories.filter { $0.questionKey.hasPrefix(chapter + ":") }.sorted { $0.created > $1.created }
    }

    func progress(_ chapter: Chapter) -> Double {
        let done = Set(stories(in: chapter.id).map { $0.questionKey }).count
        return Double(done) / Double(max(chapter.questions.count, 1))
    }

    var totalMinutes: Int { Int(data.stories.reduce(0) { $0 + $1.seconds } / 60) }

    func audioURL(_ s: Story) -> URL? {
        guard let f = s.audioFile else { return nil }
        return audioDir.appendingPathComponent(f)
    }

    func add(_ s: Story) { data.stories.append(s) }

    func update(_ s: Story) {
        if let i = data.stories.firstIndex(where: { $0.id == s.id }) { data.stories[i] = s }
    }

    func delete(_ s: Story) {
        if let u = audioURL(s) { try? FileManager.default.removeItem(at: u) }
        data.stories.removeAll { $0.id == s.id }
        for i in data.capsules.indices { data.capsules[i].storyIDs.removeAll { $0 == s.id } }
    }

    func story(_ id: UUID) -> Story? { data.stories.first { $0.id == id } }

    /// Removes the profile, every story, every recording and every capsule.
    func eraseEverything() {
        try? FileManager.default.removeItem(at: audioDir)
        try? FileManager.default.createDirectory(at: audioDir, withIntermediateDirectories: true)
        let pro = data.pro
        data = VaultData()
        data.pro = pro
    }
}
