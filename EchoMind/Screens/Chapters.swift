import SwiftUI

/// Home: tonight's question, the storyteller's numbers and the chapters of a life.
struct ChaptersHome: View {
    @Environment(Vault.self) private var vault
    @State private var recordKey: String?
    @State private var showPro = false

    private var dayNumber: Int { Int(Date().timeIntervalSince1970 / 86_400) }
    private var todayKey: String { Interview.todays(day: dayNumber, answered: vault.answered, pro: vault.data.pro) }

    var body: some View {
        ZStack {
            StudioBackdrop()
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    tonight
                    stats
                    Text("Chapters").font(Ink.serif(24)).foregroundStyle(Ink.paper).padding(.top, 4)
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                        ForEach(Interview.chapters) { c in
                            NavigationLink(value: c) { ChapterTile(chapter: c) }.buttonStyle(.plain)
                        }
                    }
                }
                .padding(20)
            }
        }
        .navigationDestination(for: Chapter.self) { ChapterPage(chapter: $0) }
        .sheet(item: Binding(get: { recordKey.map { KeyBox(key: $0) } }, set: { recordKey = $0?.key })) { box in
            Studio(questionKey: box.key)
        }
        .sheet(isPresented: $showPro) { ProSheet() }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting()).font(.system(size: 15, weight: .medium, design: .rounded)).foregroundStyle(Ink.mist)
                Text(vault.data.teller?.name ?? "Storyteller").font(Ink.serif(32, .bold)).foregroundStyle(Ink.paper)
            }
            Spacer()
            if !vault.data.pro {
                Button { showPro = true } label: { Chip(text: "Pro", symbol: "crown.fill") }
            }
        }
    }

    private var tonight: some View {
        PaperCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("TODAY'S QUESTION").font(.system(size: 12, weight: .bold, design: .rounded)).tracking(1.4)
                        .foregroundStyle(Ink.ember)
                    Spacer()
                    if let c = Interview.chapter(String(todayKey.split(separator: ":").first ?? "")) {
                        Text(c.title).font(.system(size: 12, weight: .semibold, design: .rounded)).foregroundStyle(Ink.pencil)
                    }
                }
                Text(Interview.question(for: todayKey) ?? "")
                    .font(Ink.serif(23)).foregroundStyle(Ink.night)
                    .fixedSize(horizontal: false, vertical: true)
                Button { recordKey = todayKey } label: {
                    Label("Tell this story", systemImage: "mic.fill")
                }
                .buttonStyle(AmberButton())
            }
        }
    }

    private var stats: some View {
        HStack(spacing: 12) {
            stat("\(vault.data.stories.count)", "stories")
            stat("\(vault.totalMinutes)", "minutes")
            stat("\(vault.data.capsules.count)", "capsules")
        }
    }

    private func stat(_ v: String, _ l: String) -> some View {
        VStack(spacing: 2) {
            Text(v).font(Ink.serif(26, .bold)).foregroundStyle(Ink.amber)
            Text(l).font(.system(size: 13, weight: .medium, design: .rounded)).foregroundStyle(Ink.mist)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 14)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
    }

    private func greeting() -> String {
        let h = Calendar.current.component(.hour, from: Date())
        if h < 12 { return "Good morning," }
        if h < 18 { return "Good afternoon," }
        return "Good evening,"
    }
}

struct KeyBox: Identifiable { let key: String; var id: String { key } }

struct ChapterTile: View {
    @Environment(Vault.self) private var vault
    var chapter: Chapter
    var body: some View {
        let p = vault.progress(chapter)
        let open = vault.data.pro || Interview.freeChapters.contains(chapter.id)
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    Circle().stroke(Color.white.opacity(0.12), lineWidth: 5)
                    Circle().trim(from: 0, to: p).stroke(Ink.amber, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Image(systemName: chapter.symbol).font(.system(size: 16, weight: .semibold)).foregroundStyle(Ink.paper)
                }
                .frame(width: 46, height: 46)
                Spacer()
                if !open { Image(systemName: "lock.fill").font(.caption).foregroundStyle(Ink.mist) }
            }
            Text(chapter.title).font(Ink.serif(19)).foregroundStyle(Ink.paper)
            Text(chapter.line).font(.system(size: 13, design: .rounded)).foregroundStyle(Ink.mist).lineLimit(2)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
        .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.08)))
    }
}

/// One chapter: every question, answered ones marked, locked ones behind Pro.
struct ChapterPage: View {
    @Environment(Vault.self) private var vault
    var chapter: Chapter
    @State private var recordKey: String?
    @State private var showPro = false

    var body: some View {
        ZStack {
            StudioBackdrop()
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(chapter.line).font(Ink.serif(18, .regular)).foregroundStyle(Ink.amber)
                    ForEach(Array(chapter.questions.enumerated()), id: \.offset) { i, q in
                        row(i, q)
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle(chapter.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .sheet(item: Binding(get: { recordKey.map { KeyBox(key: $0) } }, set: { recordKey = $0?.key })) { Studio(questionKey: $0.key) }
        .sheet(isPresented: $showPro) { ProSheet() }
    }

    private func row(_ i: Int, _ q: String) -> some View {
        let key = Interview.key(chapter.id, i)
        let done = vault.answered.contains(key)
        let open = Interview.isOpen(chapter.id, i, pro: vault.data.pro)
        return Button {
            if open { recordKey = key } else { showPro = true }
        } label: {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: done ? "checkmark.circle.fill" : (open ? "mic.circle" : "lock.circle"))
                    .font(.system(size: 26)).foregroundStyle(done ? Ink.amber : Ink.mist)
                Text(q).font(.system(size: 16, design: .rounded)).foregroundStyle(open ? Ink.paper : Ink.mist)
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(14)
            .background(Color.white.opacity(done ? 0.10 : 0.05), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}
