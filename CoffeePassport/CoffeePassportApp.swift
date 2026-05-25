import SwiftData
import SwiftUI

@main
struct CoffeePassportApp: App {
    @State private var subscriptionManager = SubscriptionManager()

    var body: some Scene {
        WindowGroup {
            EntryListView()
                .environment(subscriptionManager)
                .task {
                    await subscriptionManager.prepare()
                }
        }
        .modelContainer(for: [CoffeeEntry.self, PhotoAsset.self])
    }
}
