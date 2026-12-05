import SwiftUI

@main
struct EchoMindApp: App {
    @State private var vault = Vault()
    @State private var till = Till()
    @State private var recorder = Recorder()

    init() { AdStrip.start() }

    var body: some Scene {
        WindowGroup {
            Group {
                if let shot = ShotMode.name {
                    ShotRouter(name: shot)
                } else if vault.data.teller == nil {
                    Onboard()
                } else {
                    MainTabs()
                }
            }
            .environment(vault)
            .environment(till)
            .environment(recorder)
            .preferredColorScheme(.dark)
            .tint(Ink.amber)
            .onAppear {
                ShotMode.seed(vault)
                till.connect(vault)
            }
        }
    }
}

struct MainTabs: View {
    var body: some View {
        TabView {
            NavigationStack { ChaptersHome() }
                .tabItem { Label("Home", systemImage: "mic.circle") }
            NavigationStack { Library() }
                .tabItem { Label("Library", systemImage: "books.vertical") }
            NavigationStack { Capsules() }
                .tabItem { Label("Capsules", systemImage: "envelope.badge.shield.half.filled") }
            NavigationStack { ProfilePage() }
                .tabItem { Label("You", systemImage: "person.crop.circle") }
        }
    }
}
