import SwiftUI

/// CI screenshot mode (`-em-shot <name>`). Customers never see it.
enum ShotMode {
    static var name: String? {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-em-shot"), i + 1 < a.count else { return nil }
        return a[i + 1]
    }

    @MainActor static func seed(_ v: Vault) {
        guard let n = name, n != "welcome", v.data.teller == nil else { return }
        v.data.teller = Storyteller(name: "Margaret", appleUser: nil, guest: false)
        let samples: [(String, String, Double)] = [
            ("roots:1", "We lived above my father's bakery on Elm Street. Every morning at four the whole building smelled like bread and cinnamon, and I fell back asleep to the sound of the mixer.", 142),
            ("roots:6", "Sunday rice and beans at my grandmother's. She never measured anything; she said the pot tells you when it's ready.", 96),
            ("home:10", "The pumpkin flan. Six eggs, one can of condensed milk, a cup of pumpkin, and patience. Your grandfather always sneaked the first slice.", 188),
            ("lessons:0", "My father told me: never sign anything on the day you're excited. Sleep on it. He was right every single time.", 61),
            ("love:1", "I met your grandfather at a bus stop in the rain. He offered me half of his umbrella and kept getting wet himself.", 120),
            ("lessons:3", "A good life is a full table, a clear conscience and a few people who know your real laugh.", 47)
        ]
        let now = Date()
        for (i, s) in samples.enumerated() {
            let d = Calendar.current.date(byAdding: .day, value: -i * 3, to: now) ?? now
            v.data.stories.append(Story(questionKey: s.0, created: d, audioFile: nil, seconds: s.2, text: s.1, favorite: i == 0))
        }
        let ids = v.data.stories.prefix(3).map { $0.id }
        let open = Calendar.current.date(byAdding: .day, value: 412, to: now) ?? now
        v.data.capsules.append(TimeCapsule(title: "For your 18th birthday", forWhom: "Sofia", note: "", storyIDs: Array(ids), sealedOn: now, openOn: open))
        let open2 = Calendar.current.date(byAdding: .day, value: 1460, to: now) ?? now
        v.data.capsules.append(TimeCapsule(title: "On your wedding day", forWhom: "Daniel", note: "", storyIDs: [v.data.stories[4].id], sealedOn: now, openOn: open2))
    }
}

struct ShotRouter: View {
    let name: String
    var body: some View {
        switch name {
        case "welcome": Onboard()
        case "chapter": NavigationStack { ChapterPage(chapter: Interview.chapters[0]) }
        case "studio": Studio(questionKey: "roots:0")
        case "library": NavigationStack { Library() }
        case "story": StoryDetailShot()
        case "capsules": NavigationStack { Capsules() }
        case "capsule": CapsuleShot()
        case "you": NavigationStack { ProfilePage() }
        case "pro": ProSheet()
        default: MainTabs()
        }
    }
}

private struct StoryDetailShot: View {
    @Environment(Vault.self) private var vault
    var body: some View {
        if let s = vault.data.stories.first { StoryDetail(storyID: s.id) } else { MainTabs() }
    }
}

private struct CapsuleShot: View {
    @Environment(Vault.self) private var vault
    var body: some View {
        if let c = vault.data.capsules.first { CapsuleView(capsuleID: c.id) } else { MainTabs() }
    }
}
