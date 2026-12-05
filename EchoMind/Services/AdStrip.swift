import SwiftUI
import UIKit
import GoogleMobileAds

/// One small banner in the Library for the free plan. Never while recording or listening.
enum AdStrip {
    nonisolated static var unit: String { (Bundle.main.object(forInfoDictionaryKey: "EMBannerUnitID") as? String) ?? "" }
    nonisolated static var off: Bool { ProcessInfo.processInfo.arguments.contains("-em-noads") }

    @MainActor static func start() {
        guard !off else { return }
        MobileAds.shared.start(completionHandler: nil)
    }
}

struct LibraryBanner: View {
    @Environment(Vault.self) private var vault
    var body: some View {
        if !vault.data.pro && !AdStrip.off {
            BannerHost().frame(width: 320, height: 50).frame(maxWidth: .infinity)
        }
    }
}

private struct BannerHost: UIViewRepresentable {
    func makeUIView(context: Context) -> BannerView {
        let b = BannerView(adSize: AdSizeBanner)
        b.adUnitID = AdStrip.unit
        b.rootViewController = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow?.rootViewController }.first
        let r = Request()
        let x = Extras()
        x.additionalParameters = ["npa": "1"]
        r.register(x)
        b.load(r)
        return b
    }
    func updateUIView(_ uiView: BannerView, context: Context) {}
}
