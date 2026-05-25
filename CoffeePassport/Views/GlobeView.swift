import MapKit
import SwiftUI

struct GlobeView: View {
    @Environment(SubscriptionManager.self) private var subscriptionManager
    let country: OriginCountry

    @State private var cameraPosition: MapCameraPosition = .camera(
        MapCamera(
            centerCoordinate: CLLocationCoordinate2D(latitude: 16, longitude: 10),
            distance: 44_000_000,
            heading: 0,
            pitch: 0
        )
    )
    @State private var isShowingPremium = false

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Map(position: $cameraPosition, interactionModes: [.pan, .zoom, .rotate]) {
                    Marker(country.name, coordinate: country.coordinate)
                        .tint(.coffeeGold)
                }
                .mapStyle(.hybrid(elevation: .realistic))
                .frame(height: 330)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(alignment: .topLeading) {
                    Text(country.name)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(.black.opacity(0.43), in: Capsule())
                        .padding()
                }

                if subscriptionManager.isPremium {
                    GuideCard(country: country)
                } else {
                    lockedGuide
                }
            }
            .padding()
        }
        .background(Color.pageBackground)
        .navigationTitle("globe.title")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isShowingPremium) {
            PremiumView()
        }
        .task(id: country.id) {
            try? await Task.sleep(for: .milliseconds(500))
            withAnimation(.easeInOut(duration: 1.7)) {
                cameraPosition = .camera(
                    MapCamera(
                        centerCoordinate: country.coordinate,
                        distance: 2_200_000,
                        heading: 0,
                        pitch: 34
                    )
                )
            }
        }
    }

    private var lockedGuide: some View {
        VStack(spacing: 12) {
            Image(systemName: "book.closed.fill")
                .font(.title)
                .foregroundStyle(.coffeeGold)
            Text("guide.locked_title")
                .font(.headline)
            Text("guide.locked_message")
                .multilineTextAlignment(.center)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Button("premium.open") {
                isShowingPremium = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.coffeeBrown)
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.cardBackground)
        )
    }
}

private struct GuideCard: View {
    let country: OriginCountry

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Image(country.imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 154)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            Text(country.guideTitle)
                .font(.title3.weight(.semibold))
            Label("guide.coffee", systemImage: "cup.and.saucer.fill")
                .font(.headline)
                .foregroundStyle(.coffeeBrown)
            Text(country.coffeeGuide)
                .font(.subheadline)
                .foregroundStyle(.primary)
            Label("guide.travel", systemImage: "map.fill")
                .font(.headline)
                .foregroundStyle(.coffeeBrown)
            Text(country.travelGuide)
                .font(.subheadline)
                .foregroundStyle(.primary)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.cardBackground)
        )
    }
}
