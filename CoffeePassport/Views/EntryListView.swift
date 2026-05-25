import SwiftData
import SwiftUI

struct EntryListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(SubscriptionManager.self) private var subscriptionManager
    @Query(sort: \CoffeeEntry.consumedAt, order: .reverse) private var entries: [CoffeeEntry]
    @State private var isCreatingEntry = false
    @State private var isShowingPremium = false

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    ContentUnavailableView {
                        Label("empty.title", systemImage: "cup.and.saucer")
                    } description: {
                        Text("empty.message")
                    } actions: {
                        Button("entry.add") {
                            isCreatingEntry = true
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.coffeeBrown)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 14) {
                            ForEach(entries) { entry in
                                NavigationLink {
                                    EntryDetailView(entry: entry)
                                } label: {
                                    EntryCardView(entry: entry)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                    .background(Color.pageBackground)
                }
            }
            .navigationTitle("app.name")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isShowingPremium = true
                    } label: {
                        Label {
                            Text(LocalizedStringKey(subscriptionManager.isPremium ? "premium.active" : "premium.title"))
                        } icon: {
                            Image(systemName: "sparkles")
                        }
                    }
                    .tint(.coffeeGold)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isCreatingEntry = true
                    } label: {
                        Label("entry.add", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isCreatingEntry) {
                EntryEditorView()
            }
            .sheet(isPresented: $isShowingPremium) {
                PremiumView()
            }
        }
    }
}

private struct EntryCardView: View {
    let entry: CoffeeEntry

    private var country: OriginCountry {
        CountryCatalog.country(id: entry.countryID)
    }

    var body: some View {
        HStack(spacing: 14) {
            EntryThumbnailView(entry: entry)
                .frame(width: 68, height: 68)
                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text(entry.beanName)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(country.name)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    Text(entry.roast.localizedName)
                    Text(entry.consumedAt, style: .date)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.cardBackground)
        )
    }
}

struct EntryThumbnailView: View {
    let entry: CoffeeEntry

    var body: some View {
        if let first = entry.orderedPhotos.first,
           let image = PhotoStorage.shared.image(filename: first.filename) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                LinearGradient(
                    colors: [.coffeeCream, .coffeeGold.opacity(0.5)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "cup.and.saucer.fill")
                    .font(.title3)
                    .foregroundStyle(.coffeeBrown)
            }
        }
    }
}
