import UIKit

enum PhotoStorageError: LocalizedError {
    case cannotEncode

    var errorDescription: String? {
        switch self {
        case .cannotEncode:
            return NSLocalizedString("error.photo_encoding", comment: "Image encoding error")
        }
    }
}

struct PhotoStorage {
    static let shared = PhotoStorage()

    private var folderURL: URL {
        let root = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return root.appendingPathComponent("CoffeePhotos", isDirectory: true)
    }

    func save(_ source: UIImage) throws -> String {
        try FileManager.default.createDirectory(
            at: folderURL,
            withIntermediateDirectories: true,
            attributes: nil
        )

        let image = source.resized(maxDimension: 2048)
        guard let data = image.jpegData(compressionQuality: 0.82) else {
            throw PhotoStorageError.cannotEncode
        }

        let filename = "\(UUID().uuidString).jpg"
        try data.write(to: folderURL.appendingPathComponent(filename), options: .atomic)
        return filename
    }

    func image(filename: String) -> UIImage? {
        UIImage(contentsOfFile: folderURL.appendingPathComponent(filename).path)
    }

    func delete(filename: String) {
        try? FileManager.default.removeItem(at: folderURL.appendingPathComponent(filename))
    }
}

private extension UIImage {
    func resized(maxDimension: CGFloat) -> UIImage {
        let largestDimension = max(size.width, size.height)
        guard largestDimension > maxDimension else { return self }

        let scale = maxDimension / largestDimension
        let targetSize = CGSize(width: size.width * scale, height: size.height * scale)
        return UIGraphicsImageRenderer(size: targetSize).image { _ in
            draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}
