import SwiftUI
import UserNotifications

/// Time Capsules: stories sealed for someone until a chosen day.
struct Capsules: View {
    @Environment(Vault.self) private var vault
    @State private var making = false
    @State private var showPro = false
    @State private var opened: TimeCapsule?

    private var sorted: [TimeCapsule] { vault.data.capsules.sorted { $0.openOn < $1.openOn } }

    var body: some View {
        ZStack {
            StudioBackdrop()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Time Capsules").font(Ink.serif(34, .bold)).foregroundStyle(Ink.paper)
                    Text("Seal stories for someone you love. They stay closed until the day you pick — a birthday, a wedding, a graduation.")
                        .font(.system(size: 15, design: .rounded)).foregroundStyle(Ink.mist)
                    Button {
                        if CapsuleRules.canCreate(existing: vault.data.capsules.count, pro: vault.data.pro) { making = true } else { showPro = true }
                    } label: { Label("Seal a new capsule", systemImage: "envelope.badge.shield.half.filled") }
                    .buttonStyle(AmberButton())
                    .disabled(vault.data.stories.isEmpty)
                    if vault.data.stories.isEmpty {
                        Text("Record a story first, then seal it here.").font(.footnote).foregroundStyle(Ink.amber)
                    }
                    if !vault.data.pro {
                        Text("Free plan: \(CapsuleRules.freeLimit) capsule. Pro: unlimited.").font(.footnote).foregroundStyle(Ink.mist)
                    }
                    ForEach(sorted) { c in
                        Button { opened = c } label: { CapsuleCard(capsule: c) }.buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $making) { NewCapsule() }
        .sheet(isPresented: $showPro) { ProSheet() }
        .sheet(item: $opened) { CapsuleView(capsuleID: $0.id) }
    }
}

struct CapsuleCard: View {
    var capsule: TimeCapsule
    var body: some View {
        let sealed = CapsuleRules.isSealed(openOn: capsule.openOn, now: Date())
        let left = CapsuleRules.daysLeft(openOn: capsule.openOn, now: Date())
        return HStack(spacing: 16) {
            WaxSeal(initial: String(capsule.forWhom.prefix(1)).uppercased())
            VStack(alignment: .leading, spacing: 4) {
                Text(capsule.title).font(Ink.serif(19)).foregroundStyle(Ink.night)
                Text("For \(capsule.forWhom) · \(capsule.storyIDs.count) \(capsule.storyIDs.count == 1 ? "story" : "stories")").font(.system(size: 14, design: .rounded)).foregroundStyle(Ink.pencil)
                Text(sealed ? "Opens \(capsule.openOn.formatted(date: .long, time: .omitted)) · \(left) days" : "Open now")
                    .font(.system(size: 13, weight: .semibold, design: .rounded)).foregroundStyle(sealed ? Ink.seal : Ink.ember)
            }
            Spacer()
            Image(systemName: sealed ? "lock.fill" : "envelope.open.fill").foregroundStyle(sealed ? Ink.seal : Ink.ember)
        }
        .padding(16)
        .background(Ink.paper, in: RoundedRectangle(cornerRadius: 20))
    }
}

struct NewCapsule: View {
    @Environment(Vault.self) private var vault
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var forWhom = ""
    @State private var note = ""
    @State private var openOn = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
    @State private var picked: Set<UUID> = []

    private var tomorrow: Date { Calendar.current.date(byAdding: .day, value: CapsuleRules.minimumDays, to: Date()) ?? Date() }

    var body: some View {
        NavigationStack {
            Form {
                Section("Who is it for?") {
                    TextField("Name (e.g. Sofia)", text: $forWhom)
                    TextField("Title (e.g. For your 18th birthday)", text: $title)
                }
                Section("When can it open?") {
                    DatePicker("Opens on", selection: $openOn, in: tomorrow..., displayedComponents: .date)
                }
                Section("A note on the envelope") {
                    TextField("Optional", text: $note, axis: .vertical).lineLimit(3...6)
                }
                Section("Stories inside") {
                    ForEach(vault.data.stories.sorted { $0.created > $1.created }) { s in
                        Button {
                            if picked.contains(s.id) { picked.remove(s.id) } else { picked.insert(s.id) }
                        } label: {
                            HStack {
                                Image(systemName: picked.contains(s.id) ? "checkmark.circle.fill" : "circle").foregroundStyle(Ink.ember)
                                Text(Interview.question(for: s.questionKey) ?? "").foregroundStyle(.primary).lineLimit(2)
                            }
                        }
                    }
                }
            }
            .navigationTitle("New capsule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Seal") { seal() }
                        .disabled(forWhom.trimmingCharacters(in: .whitespaces).isEmpty || picked.isEmpty)
                }
            }
        }
    }

    private func seal() {
        let who = forWhom.trimmingCharacters(in: .whitespaces)
        let t = title.trimmingCharacters(in: .whitespaces)
        let c = TimeCapsule(title: t.isEmpty ? "For \(who)" : t, forWhom: who, note: note, storyIDs: Array(picked), sealedOn: Date(), openOn: openOn)
        vault.data.capsules.append(c)
        remind(c)
        dismiss()
    }

    private func remind(_ c: TimeCapsule) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { ok, _ in
            guard ok else { return }
            let content = UNMutableNotificationContent()
            content.title = "A Time Capsule is ready"
            content.body = "\"\(c.title)\" for \(c.forWhom) can be opened today."
            var comps = Calendar.current.dateComponents([.year, .month, .day], from: c.openOn)
            comps.hour = 9
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            center.add(UNNotificationRequest(identifier: c.id.uuidString, content: content, trigger: trigger))
        }
    }
}

struct CapsuleView: View {
    @Environment(Vault.self) private var vault
    @Environment(\.dismiss) private var dismiss
    var capsuleID: UUID
    @State private var shareURL: URL?
    @State private var confirmDelete = false

    var body: some View {
        NavigationStack {
            ZStack {
                StudioBackdrop()
                if let c = vault.data.capsules.first(where: { $0.id == capsuleID }) {
                    let sealed = CapsuleRules.isSealed(openOn: c.openOn, now: Date())
                    ScrollView {
                        VStack(spacing: 20) {
                            WaxSeal(initial: String(c.forWhom.prefix(1)).uppercased(), size: 96).padding(.top, 20)
                            Text(c.title).font(Ink.serif(28, .bold)).foregroundStyle(Ink.paper).multilineTextAlignment(.center)
                            Text("For \(c.forWhom)").font(Ink.serif(18, .regular)).foregroundStyle(Ink.amber)
                            if sealed {
                                GlassPanel {
                                    VStack(spacing: 8) {
                                        Text("\(CapsuleRules.daysLeft(openOn: c.openOn, now: Date()))")
                                            .font(Ink.serif(54, .bold)).foregroundStyle(Ink.amber)
                                        Text("days until it opens on \(c.openOn.formatted(date: .long, time: .omitted))")
                                            .font(.system(size: 15, design: .rounded)).foregroundStyle(Ink.mist).multilineTextAlignment(.center)
                                        Text("\(c.storyIDs.count) \(c.storyIDs.count == 1 ? "story" : "stories") sealed on \(c.sealedOn.formatted(date: .abbreviated, time: .omitted))")
                                            .font(.footnote).foregroundStyle(Ink.mist)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            } else {
                                if !c.note.isEmpty {
                                    PaperCard { Text(c.note).font(Ink.serif(18, .regular)).foregroundStyle(Ink.night) }
                                }
                                ForEach(c.storyIDs, id: \.self) { id in
                                    if let s = vault.story(id) { StoryRow(story: s) }
                                }
                                Button {
                                    let list = c.storyIDs.compactMap { vault.story($0) }
                                    shareURL = BookPress.make(teller: vault.data.teller?.name ?? "You", stories: list)
                                } label: { Label("Share as a PDF", systemImage: "square.and.arrow.up") }
                                .buttonStyle(AmberButton())
                            }
                            Button("Delete capsule", role: .destructive) { confirmDelete = true }
                                .foregroundStyle(Ink.ember).padding(.top, 10)
                        }
                        .padding(20)
                    }
                    .confirmationDialog("Delete this capsule? The stories stay in your Library.", isPresented: $confirmDelete, titleVisibility: .visible) {
                        Button("Delete", role: .destructive) {
                            vault.data.capsules.removeAll { $0.id == c.id }
                            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [c.id.uuidString])
                            dismiss()
                        }
                    }
                }
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { dismiss() }.foregroundStyle(Ink.amber) } }
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(item: Binding(get: { shareURL.map { URLBox(url: $0) } }, set: { shareURL = $0?.url })) { ShareSheet(items: [$0.url]) }
        }
    }
}
