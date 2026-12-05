import SwiftUI
import AuthenticationServices

/// First screen: sign up with Apple or a first name. Guests welcome.
struct Onboard: View {
    @Environment(Vault.self) private var vault
    @State private var name = ""
    @State private var step = 0

    var body: some View {
        ZStack {
            StudioBackdrop()
            ScrollView {
                VStack(spacing: 24) {
                    Spacer(minLength: 30)
                    Reels(spinning: true).scaleEffect(0.9)
                    VStack(spacing: 10) {
                        Text("EchoMind").font(Ink.serif(42, .bold)).foregroundStyle(Ink.paper)
                        Text("Your life story, in your own voice.")
                            .font(Ink.serif(20, .regular)).foregroundStyle(Ink.amber)
                            .multilineTextAlignment(.center)
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        point("mic.fill", "Answer one question a day", "120 guided questions, chapter by chapter.")
                        point("text.quote", "Words appear as you speak", "Recordings turn into text right on your iPhone.")
                        point("envelope.badge.shield.half.filled", "Seal Time Capsules", "Stories that open on a birthday, years from now.")
                    }
                    .padding(.horizontal, 4)

                    VStack(spacing: 12) {
                        SignInWithAppleButton(.signUp) { req in
                            req.requestedScopes = [.fullName]
                        } onCompletion: { result in
                            if case .success(let auth) = result, let cred = auth.credential as? ASAuthorizationAppleIDCredential {
                                let first = cred.fullName?.givenName ?? ""
                                vault.data.teller = Storyteller(name: first.isEmpty ? "Storyteller" : first, appleUser: cred.user, guest: false)
                            }
                        }
                        .signInWithAppleButtonStyle(.white)
                        .frame(height: 54)
                        .clipShape(Capsule())

                        HStack {
                            Rectangle().fill(Ink.mist.opacity(0.3)).frame(height: 1)
                            Text("or").font(.footnote).foregroundStyle(Ink.mist)
                            Rectangle().fill(Ink.mist.opacity(0.3)).frame(height: 1)
                        }

                        TextField("", text: $name, prompt: Text("Your first name").foregroundColor(Ink.mist))
                            .font(.system(size: 18, design: .rounded))
                            .foregroundStyle(Ink.paper)
                            .padding(.horizontal, 18).frame(height: 54)
                            .background(Color.white.opacity(0.08), in: Capsule())
                            .textContentType(.givenName)
                            .submitLabel(.done)

                        Button("Start my story") {
                            let n = name.trimmingCharacters(in: .whitespaces)
                            vault.data.teller = Storyteller(name: n.isEmpty ? "Storyteller" : n, appleUser: nil, guest: n.isEmpty)
                        }
                        .buttonStyle(AmberButton())

                        Button("Continue as guest") {
                            vault.data.teller = Storyteller(name: "Storyteller", appleUser: nil, guest: true)
                        }
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(Ink.mist)
                        .padding(.top, 2)
                    }
                    Text("Everything stays on this iPhone. No account server, no uploads.")
                        .font(.footnote).foregroundStyle(Ink.mist).multilineTextAlignment(.center)
                }
                .padding(.horizontal, 26)
                .padding(.bottom, 30)
            }
        }
    }

    private func point(_ s: String, _ t: String, _ d: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: s).font(.system(size: 20, weight: .semibold)).foregroundStyle(Ink.night)
                .frame(width: 44, height: 44).background(Ink.amber, in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                Text(t).font(.system(size: 17, weight: .semibold, design: .rounded)).foregroundStyle(Ink.paper)
                Text(d).font(.system(size: 14, design: .rounded)).foregroundStyle(Ink.mist)
            }
        }
    }
}
