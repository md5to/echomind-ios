import SwiftUI

/// Every story kept so far, newest first, with listening, favorites and the printable Book.
struct Library: View {
    @Environment(Vault.self) private var vault
    @Environment(Recorder.self) private var recorder
    @State private var search = ""
    @State private var onlyFavorites = false
    @State private var bookURL: URL?
    @State private var showPro = false
    @State private var opened: Story?

    private var list: [Story] {
        vault.data.stories
            .filter { !onlyFavorites || $0.favorite }
            .filter { s in
                search.isEmpty || s.text.localizedCaseInsensitiveContains(search)
                    || (Interview.question(for: s.questionKey) ?? "").localizedCaseInsensitiveContains(search)
            }
            .sorted { $0.created > $1.created }
    }

    var body: some View {
        ZStack {
            StudioBackdrop()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Library").font(Ink.serif(34, .bold)).foregroundStyle(Ink.paper)
                    bookCard
                    HStack(spacing: 10) {
                        HStack {
                            Image(systemName: "magnifyingglass").foregroundStyle(Ink.mist)
                            TextField("", text: $search, prompt: Text("Search your stories").foregroundColor(Ink.mist))
                                .foregroundStyle(Ink.paper)
                        }
                        .padding(.horizontal, 14).frame(height: 46)
                        .background(Color.white.opacity(0.08), in: Capsule())
                        Button { onlyFavorites.toggle() } label: {
                            Image(systemName: onlyFavorites ? "star.fill" : "star")
                                .foregroundStyle(Ink.amber).frame(width: 46, height: 46)
                                .background(Color.white.opacity(0.08), in: Circle())
                        }
                        .accessibilityLabel("Favorites only")
                    }
                    if list.isEmpty {
                        empty
                    } else {
                        ForEach(list) { s in
                            Button { opened = s } label: { StoryRow(story: s) }.buttonStyle(.plain)
                        }
                    }
                    LibraryBanner().padding(.top, 8)
                }
                .padding(20)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $opened) { StoryDetail(storyID: $0.id) }
        .sheet(isPresented: $showPro) { ProSheet() }
        .sheet(item: Binding(get: { bookURL.map { URLBox(url: $0) } }, set: { bookURL = $0?.url })) { b in
            ShareSheet(items: [b.url])
        }
    }

    private var bookCard: some View {
        PaperCard {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6).fill(Ink.night).frame(width: 58, height: 76)
                    RoundedRectangle(cornerRadius: 2).fill(Ink.amber).frame(width: 4, height: 76).offset(x: -24)
                    Text("E").font(Ink.serif(26, .bold)).foregroundStyle(Ink.amber)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("The Book of \(vault.data.teller?.name ?? "You")").font(Ink.serif(19)).foregroundStyle(Ink.night)
                    Text("Every written story, by chapter, ready to print and share.")
                        .font(.system(size: 14, design: .rounded)).foregroundStyle(Ink.pencil)
                    Button {
                        if vault.data.pro {
                            bookURL = BookPress.make(teller: vault.data.teller?.name ?? "You", stories: vault.data.stories)
                        } else { showPro = true }
                    } label: {
                        Label(vault.data.pro ? "Make the PDF" : "Make the PDF · Pro", systemImage: "book")
                            .font(.system(size: 15, weight: .semibold, design: .rounded)).foregroundStyle(Ink.ember)
                    }
                    .padding(.top, 4)
                    .disabled(vault.data.stories.isEmpty)
                }
            }
        }
    }

    private var empty: some View {
        GlassPanel {
            VStack(spacing: 10) {
                Image(systemName: "waveform").font(.system(size: 36)).foregroundStyle(Ink.amber)
                Text(search.isEmpty ? "Your first story is waiting" : "Nothing matches that search")
                    .font(Ink.serif(20)).foregroundStyle(Ink.paper)
                Text("Open Today's question on the Home tab and tap Tell this story.")
                    .font(.system(size: 15, design: .rounded)).foregroundStyle(Ink.mist).multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 20)
        }
    }
}

struct URLBox: Identifiable { let url: URL; var id: String { url.path } }

struct StoryRow: View {
    var story: Story
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 4) {
                Image(systemName: story.audioFile == nil ? "text.quote" : "waveform")
                    .font(.system(size: 18, weight: .semibold)).foregroundStyle(Ink.night)
                    .frame(width: 44, height: 44).background(Ink.amber, in: RoundedRectangle(cornerRadius: 12))
                if story.seconds > 0 {
                    Text(TapeTime.text(story.seconds)).font(.system(size: 11, design: .monospaced)).foregroundStyle(Ink.mist)
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(Interview.question(for: story.questionKey) ?? "").font(Ink.serif(16)).foregroundStyle(Ink.paper)
                    .multilineTextAlignment(.leading).lineLimit(2)
                if !story.text.isEmpty {
                    Text(story.text).font(.system(size: 14, design: .rounded)).foregroundStyle(Ink.mist).lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Text(story.created.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(Ink.amber.opacity(0.8))
            }
            Spacer(minLength: 0)
            if story.favorite { Image(systemName: "star.fill").foregroundStyle(Ink.amber).font(.caption) }
        }
        .padding(14)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
    }
}

/// Read, listen, edit, favorite or delete one story.
struct StoryDetail: View {
    @Environment(Vault.self) private var vault
    @Environment(Recorder.self) private var recorder
    @Environment(\.dismiss) private var dismiss
    var storyID: UUID
    @State private var text = ""
    @State private var confirmDelete = false

    var body: some View {
        NavigationStack {
            ZStack {
                StudioBackdrop()
                if let s = vault.story(storyID) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            Text(Interview.question(for: s.questionKey) ?? "").font(Ink.serif(24)).foregroundStyle(Ink.paper)
                            if let f = s.audioFile, let url = vault.audioURL(s) {
                                GlassPanel {
                                    HStack(spacing: 14) {
                                        Button {
                                            if recorder.playingFile == f { recorder.stopPlaying() } else { recorder.play(url, file: f) }
                                        } label: {
                                            Image(systemName: recorder.playingFile == f ? "pause.fill" : "play.fill")
                                                .font(.system(size: 20, weight: .bold)).foregroundStyle(Ink.night)
                                                .frame(width: 56, height: 56).background(Ink.amber, in: Circle())
                                        }
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(recorder.playingFile == f ? TapeTime.text(recorder.elapsed) + " / " + TapeTime.text(s.seconds) : TapeTime.text(s.seconds))
                                                .font(.system(size: 17, design: .monospaced)).foregroundStyle(Ink.paper)
                                            Text("In your own voice").font(.footnote).foregroundStyle(Ink.mist)
                                        }
                                        Spacer()
                                    }
                                }
                            }
                            TextEditor(text: $text)
                                .font(.system(size: 17, design: .serif)).scrollContentBackground(.hidden)
                                .foregroundStyle(Ink.night).frame(minHeight: 220).padding(12)
                                .background(Ink.paper, in: RoundedRectangle(cornerRadius: 16))
                            Button("Save changes") {
                                var c = s; c.text = text; vault.update(c); dismiss()
                            }
                            .buttonStyle(AmberButton())
                            HStack {
                                Button {
                                    var c = s; c.favorite.toggle(); vault.update(c)
                                } label: {
                                    Label(s.favorite ? "Favorite" : "Add to favorites", systemImage: s.favorite ? "star.fill" : "star")
                                }
                                .foregroundStyle(Ink.amber)
                                Spacer()
                                Button(role: .destructive) { confirmDelete = true } label: { Label("Delete", systemImage: "trash") }
                                    .foregroundStyle(Ink.ember)
                            }
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                        }
                        .padding(20)
                    }
                    .onAppear { text = s.text }
                    .confirmationDialog("Delete this story and its recording?", isPresented: $confirmDelete, titleVisibility: .visible) {
                        Button("Delete", role: .destructive) { recorder.stopPlaying(); vault.delete(s); dismiss() }
                    }
                }
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { recorder.stopPlaying(); dismiss() }.foregroundStyle(Ink.amber) } }
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
