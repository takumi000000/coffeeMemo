import PhotosUI
import SwiftData
import SwiftUI
import UIKit

struct EntryDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(SubscriptionManager.self) private var subscriptionManager
    let entry: CoffeeEntry

    @State private var isEditing = false
    @State private var isShowingCamera = false
    @State private var isShowingPremium = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var errorMessage: String?

    private var country: OriginCountry {
        CountryCatalog.country(id: entry.countryID)
    }

    private var canAddPhoto: Bool {
        PhotoPolicy.canAddPhoto(currentCount: entry.photos.count, isPremium: subscriptionManager.isPremium)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                factGrid
                photoSection
                NavigationLink {
                    GlobeView(country: country)
                } label: {
                    Label("globe.open", systemImage: "globe.americas.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(.coffeeBrown)
            }
            .padding()
        }
        .background(Color.pageBackground)
        .navigationTitle(entry.beanName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("action.edit") {
                    isEditing = true
                }
                Menu {
                    Button("action.delete", role: .destructive) {
                        deleteEntry()
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            EntryEditorView(entry: entry)
        }
        .sheet(isPresented: $isShowingCamera) {
            CameraPicker { image in
                addPhoto(image)
            }
        }
        .sheet(isPresented: $isShowingPremium) {
            PremiumView()
        }
        .alert("error.title", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("action.ok") { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
        .onChange(of: selectedPhoto) {
            loadSelectedPhoto()
        }
    }

    private var header: some View {
        ZStack(alignment: .bottomLeading) {
            EntryThumbnailView(entry: entry)
                .frame(height: 210)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))

            Text(country.name)
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, 13)
                .padding(.vertical, 8)
                .background(.black.opacity(0.42), in: Capsule())
                .padding(14)
        }
    }

    private var factGrid: some View {
        VStack(spacing: 10) {
            FactRow(icon: "calendar", title: "entry.date", value: entry.consumedAt.formatted(date: .long, time: .omitted))
            FactRow(icon: "flame", title: "entry.roast", value: entry.roast.localizedName)
            if !entry.storeName.isEmpty {
                FactRow(icon: "storefront", title: "entry.store", value: entry.storeName)
            }
        }
    }

    private var photoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("photo.title")
                    .font(.headline)
                Spacer()
                Text("\(entry.photos.count) / \(PhotoPolicy.maximumCount(isPremium: subscriptionManager.isPremium))")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            if !entry.orderedPhotos.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(entry.orderedPhotos) { asset in
                            PhotoTile(asset: asset) {
                                removePhoto(asset)
                            }
                        }
                    }
                }
            }

            if canAddPhoto {
                HStack {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label("photo.library", systemImage: "photo.on.rectangle")
                    }
                    .buttonStyle(.bordered)

                    Button {
                        isShowingCamera = true
                    } label: {
                        Label("photo.camera", systemImage: "camera")
                    }
                    .buttonStyle(.bordered)
                }
            } else {
                Button {
                    isShowingPremium = true
                } label: {
                    Label("photo.limit_message", systemImage: "lock.fill")
                        .font(.subheadline)
                }
                .buttonStyle(.bordered)
                .tint(.coffeeGold)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.cardBackground)
        )
    }

    private func loadSelectedPhoto() {
        guard canAddPhoto, let selectedPhoto else { return }
        Task {
            do {
                if let data = try await selectedPhoto.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    await MainActor.run { addPhoto(image) }
                }
            } catch {
                await MainActor.run { errorMessage = error.localizedDescription }
            }
            await MainActor.run { self.selectedPhoto = nil }
        }
    }

    private func addPhoto(_ image: UIImage) {
        guard canAddPhoto else {
            isShowingPremium = true
            return
        }

        do {
            let filename = try PhotoStorage.shared.save(image)
            let nextOrder = (entry.photos.map(\.sortOrder).max() ?? -1) + 1
            let asset = PhotoAsset(filename: filename, sortOrder: nextOrder, entry: entry)
            modelContext.insert(asset)
            entry.updatedAt = .now
            do {
                try modelContext.save()
            } catch {
                PhotoStorage.shared.delete(filename: filename)
                modelContext.rollback()
                throw error
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func removePhoto(_ asset: PhotoAsset) {
        let filename = asset.filename
        modelContext.delete(asset)
        entry.updatedAt = .now
        do {
            try modelContext.save()
            PhotoStorage.shared.delete(filename: filename)
        } catch {
            modelContext.rollback()
            errorMessage = error.localizedDescription
        }
    }

    private func deleteEntry() {
        let filenames = entry.photos.map(\.filename)
        modelContext.delete(entry)
        do {
            try modelContext.save()
            filenames.forEach { PhotoStorage.shared.delete(filename: $0) }
            dismiss()
        } catch {
            modelContext.rollback()
            errorMessage = error.localizedDescription
        }
    }
}

private struct FactRow: View {
    let icon: String
    let title: LocalizedStringKey
    let value: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .frame(width: 25)
                .foregroundStyle(.coffeeBrown)
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
        }
        .font(.subheadline)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(Color.cardBackground)
        )
    }
}

private struct PhotoTile: View {
    let asset: PhotoAsset
    let delete: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            if let image = PhotoStorage.shared.image(filename: asset.filename) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 112, height: 112)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            Button(action: delete) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, .black.opacity(0.55))
            }
            .padding(5)
        }
    }
}
