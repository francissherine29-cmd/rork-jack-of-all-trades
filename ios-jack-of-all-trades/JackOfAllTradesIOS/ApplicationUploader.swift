import PhotosUI
import SwiftUI
import UIKit

/// Sends a provider application — details plus the three document photos —
/// to the app's inbox, which stores it and emails the owner. Debug builds
/// talk to the preview inbox; release builds use the published one.
@MainActor
enum ApplicationUploader {

    private static var baseURL: URL {
        #if DEBUG
        URL(string: "https://ccf0yozyn1v7lawctjjg9-web-jack-of-all-trades-api.rork.live")!
        #else
        URL(string: "https://jack-of-all-trades-api.rork.app")!
        #endif
    }

    private struct DocumentPayload: Encodable {
        let mime: String
        let dataBase64: String
    }

    private struct Payload: Encodable {
        let businessName: String
        let category: String
        let area: String
        let phone: String
        let email: String
        let description: String
        let idType: String
        let documents: [String: DocumentPayload]
    }

    /// Returns true when the inbox accepted the application.
    static func send(
        form: ProviderApplication,
        photo: PhotosPickerItem?,
        id: PhotosPickerItem?,
        license: PhotosPickerItem?
    ) async -> Bool {
        guard let photo = await loadResizedJPEG(from: photo),
              let id = await loadResizedJPEG(from: id),
              let license = await loadResizedJPEG(from: license)
        else { return false }

        let categoryName = MockData.categories.first { $0.id == form.category }?.name ?? form.category
        let areaName = MockData.areas.first { $0.id == form.area }?.name ?? form.area
        let payload = Payload(
            businessName: form.businessName,
            category: categoryName,
            area: areaName,
            phone: form.phone,
            email: form.email,
            description: form.description,
            idType: form.idType == .passport ? "Passport" : "ID card",
            documents: [
                "photo": DocumentPayload(mime: "image/jpeg", dataBase64: photo),
                "id": DocumentPayload(mime: "image/jpeg", dataBase64: id),
                "license": DocumentPayload(mime: "image/jpeg", dataBase64: license),
            ]
        )

        guard let body = try? JSONEncoder().encode(payload) else { return false }
        var request = URLRequest(url: baseURL.appendingPathComponent("provider-applications"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body
        request.timeoutInterval = 60

        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else { return false }
            return (200...299).contains(http.statusCode)
        } catch {
            return false
        }
    }

    /// Loads a picked photo, downscales it to a JPEG (max 1400px) and returns base64.
    private static func loadResizedJPEG(from item: PhotosPickerItem?) async -> String? {
        guard let item, let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data)
        else { return nil }

        let maxDimension: CGFloat = 1400
        let longest = max(image.size.width, image.size.height)
        let resized: UIImage
        if longest > maxDimension {
            let scale = maxDimension / longest
            let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            let format = UIGraphicsImageRendererFormat()
            format.scale = image.scale
            resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in
                image.draw(in: CGRect(origin: .zero, size: size))
            }
        } else {
            resized = image
        }
        return resized.jpegData(compressionQuality: 0.82)?.base64EncodedString()
    }
}
