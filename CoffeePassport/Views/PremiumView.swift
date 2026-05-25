import Foundation
import StoreKit
import SwiftUI

struct PremiumView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Environment(\.openURL) private var openURL
    @State private var legalPage: LegalPage?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(spacing: 10) {
                        Image(systemName: "globe.europe.africa.fill")
                            .font(.system(size: 42))
                            .foregroundStyle(.coffeeGold)
                        Text("premium.heading")
                            .font(.title2.weight(.bold))
                        Text("premium.summary")
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)

                    FeatureRow(icon: "photo.stack.fill", text: "premium.feature.photos")
                    FeatureRow(icon: "book.pages.fill", text: "premium.feature.guides")
                    FeatureRow(icon: "arrow.triangle.2.circlepath", text: "premium.feature.updates")

                    if subscriptionManager.isPremium {
                        Label("premium.active_message", systemImage: "checkmark.seal.fill")
                            .font(.headline)
                            .foregroundStyle(.green)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    } else {
                        Button {
                            Task { await subscriptionManager.purchase() }
                        } label: {
                            VStack(spacing: 5) {
                                Text("premium.subscribe")
                                    .font(.headline)
                                if let product = subscriptionManager.product {
                                    Text(
                                        String(
                                            format: NSLocalizedString("premium.price_format", comment: "Subscription period"),
                                            product.displayPrice
                                        )
                                    )
                                    .font(.subheadline)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.coffeeBrown)
                        .disabled(subscriptionManager.product == nil)
                    }

                    Button("premium.restore") {
                        Task { await subscriptionManager.restorePurchases() }
                    }
                    .frame(maxWidth: .infinity)

                    if subscriptionManager.isPremium {
                        Button("premium.manage") {
                            openURL(URL(string: "https://apps.apple.com/account/subscriptions")!)
                        }
                        .frame(maxWidth: .infinity)
                    }

                    Text("premium.disclosure")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack {
                        Button("legal.terms") {
                            legalPage = .terms
                        }
                        Spacer()
                        Button("legal.privacy") {
                            legalPage = .privacy
                        }
                    }
                    .font(.footnote)
                }
                .padding(22)
            }
            .background(Color.pageBackground)
            .navigationTitle("premium.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("action.done") {
                        dismiss()
                    }
                }
            }
            .sheet(item: $legalPage) { page in
                LegalDocumentView(page: page)
            }
        }
    }
}

private struct FeatureRow: View {
    let icon: String
    let text: LocalizedStringKey

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .frame(width: 27)
                .foregroundStyle(.coffeeGold)
            Text(text)
                .font(.subheadline)
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.cardBackground)
        )
    }
}

enum LegalPage: String, Identifiable {
    case terms
    case privacy

    var id: String { rawValue }
}

private struct LegalDocumentView: View {
    @Environment(\.dismiss) private var dismiss
    let page: LegalPage

    private var title: LocalizedStringKey {
        page == .terms ? "legal.terms" : "legal.privacy"
    }

    private var bodyText: LocalizedStringKey {
        page == .terms ? "legal.terms_body" : "legal.privacy_body"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(bodyText)
                    .font(.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("action.done") { dismiss() }
            }
        }
    }
}
