import SwiftUI
import StoreKit

/// Settings: plan, privacy, delete everything.
struct ProfilePage: View {
    @Environment(Vault.self) private var vault
    @Environment(Till.self) private var till
    @State private var showPro = false
    @State private var confirmErase = false

    var body: some View {
        ZStack {
            StudioBackdrop()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("You").font(Ink.serif(34, .bold)).foregroundStyle(Ink.paper)
                    GlassPanel {
                        HStack(spacing: 14) {
                            WaxSeal(initial: String((vault.data.teller?.name ?? "S").prefix(1)).uppercased(), size: 52)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(vault.data.teller?.name ?? "Storyteller").font(Ink.serif(20)).foregroundStyle(Ink.paper)
                                Text(account).font(.footnote).foregroundStyle(Ink.mist)
                            }
                            Spacer()
                        }
                    }
                    GlassPanel {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(vault.data.pro ? "EchoMind Pro" : "Free plan").font(Ink.serif(20)).foregroundStyle(Ink.paper)
                                Spacer()
                                if vault.data.pro { Chip(text: "Active", symbol: "checkmark.seal.fill") }
                            }
                            Text(vault.data.pro ? "All 120 questions, unlimited Time Capsules, the printable Book and no ads."
                                 : "3 chapters, 4 questions each, 1 Time Capsule.")
                                .font(.system(size: 15, design: .rounded)).foregroundStyle(Ink.mist)
                            if !vault.data.pro { Button("See Pro") { showPro = true }.buttonStyle(AmberButton()) }
                            Button("Restore purchases") { Task { await till.restore() } }
                                .font(.system(size: 15, weight: .medium, design: .rounded)).foregroundStyle(Ink.amber)
                            if let m = till.message { Text(m).font(.footnote).foregroundStyle(Ink.amber) }
                        }
                    }
                    GlassPanel {
                        VStack(alignment: .leading, spacing: 14) {
                            link("Privacy policy", "hand.raised", "https://md5to.com/apps/echomind/privacy.html")
                            link("Terms of use (EULA)", "doc.text", "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")
                            link("Help & contact", "envelope", "mailto:contact@md5to.com")
                            link("Manage subscription", "creditcard", "https://apps.apple.com/account/subscriptions")
                        }
                    }
                    GlassPanel {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Your data").font(Ink.serif(20)).foregroundStyle(Ink.paper)
                            Text("Stories, recordings and capsules live only on this iPhone (and in your own iPhone backup). MD5TO never receives them.")
                                .font(.system(size: 14, design: .rounded)).foregroundStyle(Ink.mist)
                            Button(role: .destructive) { confirmErase = true } label: {
                                Label("Delete account and all stories", systemImage: "trash")
                            }
                            .font(.system(size: 15, weight: .semibold, design: .rounded)).foregroundStyle(Ink.ember)
                        }
                    }
                    Text("EchoMind by MD5TO · A&M Olivieri LLC").font(.footnote).foregroundStyle(Ink.mist).frame(maxWidth: .infinity)
                }
                .padding(20)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showPro) { ProSheet() }
        .confirmationDialog("Delete your account, every story, every recording and every capsule? This can't be undone.",
                            isPresented: $confirmErase, titleVisibility: .visible) {
            Button("Delete everything", role: .destructive) { vault.eraseEverything() }
        }
    }

    private var account: String {
        guard let t = vault.data.teller else { return "" }
        if t.appleUser != nil { return "Signed in with Apple" }
        return t.guest ? "Guest" : "Profile on this iPhone"
    }

    private func link(_ t: String, _ s: String, _ u: String) -> some View {
        Link(destination: URL(string: u)!) {
            HStack {
                Label(t, systemImage: s).foregroundStyle(Ink.paper)
                Spacer()
                Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(Ink.mist)
            }
            .font(.system(size: 16, design: .rounded))
        }
    }
}

/// Paywall. Prices and the trial come from the App Store.
struct ProSheet: View {
    @Environment(Till.self) private var till
    @Environment(Vault.self) private var vault
    @Environment(\.dismiss) private var dismiss
    @State private var choice: String = Till.ids[0]

    var body: some View {
        ZStack {
            StudioBackdrop()
            ScrollView {
                VStack(spacing: 20) {
                    HStack { Spacer(); Button { dismiss() } label: { Image(systemName: "xmark").foregroundStyle(Ink.mist).padding(10) } }
                    WaxSeal(initial: "E", size: 78)
                    Text("EchoMind Pro").font(Ink.serif(34, .bold)).foregroundStyle(Ink.paper)
                    Text("Keep the whole story, not just the start.").font(Ink.serif(18, .regular)).foregroundStyle(Ink.amber)
                    VStack(alignment: .leading, spacing: 12) {
                        perk("All 8 chapters · 120 questions")
                        perk("Unlimited Time Capsules")
                        perk("The Book: a printable PDF of your life story")
                        perk("No ads, ever")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if till.products.isEmpty {
                        ProgressView().tint(Ink.amber).padding()
                        Text("Loading prices from the App Store…").font(.footnote).foregroundStyle(Ink.mist)
                    }
                    ForEach(till.products, id: \.id) { p in
                        Button { choice = p.id } label: { plan(p) }.buttonStyle(.plain)
                    }
                    Button(vault.data.pro ? "You're Pro" : cta) {
                        if let p = till.products.first(where: { $0.id == choice }) { Task { await till.buy(p); if vault.data.pro { dismiss() } } }
                    }
                    .buttonStyle(AmberButton())
                    .disabled(till.busy || till.products.isEmpty || vault.data.pro)
                    Button("Restore purchases") { Task { await till.restore() } }.foregroundStyle(Ink.amber).font(.subheadline)
                    if let m = till.message { Text(m).font(.footnote).foregroundStyle(Ink.amber) }
                    Text("Subscriptions renew automatically unless cancelled at least 24 hours before the period ends. Manage or cancel in your Apple ID settings. Lifetime is a one-time purchase.")
                        .font(.caption).foregroundStyle(Ink.mist).multilineTextAlignment(.center)
                    HStack(spacing: 18) {
                        Link("Terms (EULA)", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                        Link("Privacy", destination: URL(string: "https://md5to.com/apps/echomind/privacy.html")!)
                    }
                    .font(.caption).foregroundStyle(Ink.amber)
                }
                .padding(22)
            }
        }
    }

    private var cta: String {
        guard let p = till.products.first(where: { $0.id == choice }) else { return "Continue" }
        return till.hasTrial(p) ? "Start 3-day free trial" : "Continue"
    }

    private func perk(_ t: String) -> some View {
        Label { Text(t).foregroundStyle(Ink.paper) } icon: { Image(systemName: "checkmark.circle.fill").foregroundStyle(Ink.amber) }
            .font(.system(size: 16, design: .rounded))
    }

    private func plan(_ p: Product) -> some View {
        let on = choice == p.id
        return HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(p.displayName.isEmpty ? p.id : p.displayName).font(.system(size: 17, weight: .semibold, design: .rounded)).foregroundStyle(Ink.paper)
                Text(till.hasTrial(p) ? "3 days free, then \(p.displayPrice) \(till.cadence(p))" : "\(p.displayPrice) \(till.cadence(p))")
                    .font(.system(size: 14, design: .rounded)).foregroundStyle(Ink.mist)
            }
            Spacer()
            Image(systemName: on ? "largecircle.fill.circle" : "circle").foregroundStyle(Ink.amber).font(.title3)
        }
        .padding(16)
        .background(Color.white.opacity(on ? 0.14 : 0.06), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(on ? Ink.amber : Color.clear, lineWidth: 1.5))
    }
}
