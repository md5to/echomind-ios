import Foundation
import StoreKit
import Observation

/// EchoMind Pro through StoreKit 2. Prices shown are always the App Store's.
@MainActor
@Observable
final class Till {
    static let ids = ["com.md5to.echomind.pro.yearly", "com.md5to.echomind.pro.monthly", "com.md5to.echomind.pro.lifetime"]
    var products: [Product] = []
    var busy = false
    var message: String?
    @ObservationIgnored private weak var vault: Vault?
    @ObservationIgnored private var updates: Task<Void, Never>?

    func connect(_ v: Vault) {
        vault = v
        if updates == nil {
            updates = Task { [weak self] in
                for await u in Transaction.updates {
                    if case .verified(let t) = u { await t.finish() }
                    await self?.check()
                }
            }
        }
        Task { await fetch(); await check() }
    }

    func fetch() async {
        if let p = try? await Product.products(for: Self.ids) {
            products = p.sorted { (Self.ids.firstIndex(of: $0.id) ?? 9) < (Self.ids.firstIndex(of: $1.id) ?? 9) }
        }
    }

    func check() async {
        var owns = false
        for await e in Transaction.currentEntitlements {
            if case .verified(let t) = e, t.revocationDate == nil, Self.ids.contains(t.productID) { owns = true }
        }
        if owns { vault?.data.pro = true } else if !products.isEmpty { vault?.data.pro = false }
    }

    func buy(_ p: Product) async {
        busy = true; defer { busy = false }
        message = nil
        do {
            switch try await p.purchase() {
            case .success(let r):
                if case .verified(let t) = r { await t.finish(); vault?.data.pro = true }
            case .pending: message = "Waiting for approval."
            default: break
            }
        } catch { message = "The purchase didn't go through. Please try again." }
    }

    func restore() async {
        busy = true; defer { busy = false }
        try? await AppStore.sync()
        await check()
        message = vault?.data.pro == true ? "EchoMind Pro restored." : "No purchase found for this Apple ID."
    }

    func hasTrial(_ p: Product) -> Bool { p.subscription?.introductoryOffer?.paymentMode == .freeTrial }

    func cadence(_ p: Product) -> String {
        guard let s = p.subscription else { return "once, yours forever" }
        switch s.subscriptionPeriod.unit {
        case .year: return "a year"
        case .month: return "a month"
        default: return "per period"
        }
    }
}
