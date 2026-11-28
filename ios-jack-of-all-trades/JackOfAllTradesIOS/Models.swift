import Foundation

nonisolated struct ServiceCategory: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let description: String
    /// SF Symbol name.
    let icon: String
    let color: String
    let bgLight: String
}

nonisolated struct SxmArea: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let zone: String
}

nonisolated struct ArrivalTime: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let minutes: Int
}

nonisolated struct ServiceProvider: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let category: String
    let rating: Double
    let reviews: Int
    let priceRange: String
    let areas: [String]
    let responseTime: String
    let description: String
    let phone: String
    let isAvailable: Bool
    let eta: String?
}

nonisolated enum BookingStatus: String, Codable, Sendable {
    case upcoming, confirmed, completed, cancelled

    var label: String { rawValue.capitalized }
}

nonisolated struct Booking: Identifiable, Codable, Hashable, Sendable {
    var id: String
    var service: String
    var provider: String
    var date: String
    var time: String
    var status: BookingStatus = .upcoming
    var from: String? = nil
    var to: String? = nil
    var address: String? = nil
    var price: String
    var createdAt: Date = Date()
}

nonisolated enum IdType: String, Codable, Sendable {
    case idCard, passport
}

nonisolated enum ApplicationStatus: String, Codable, Sendable {
    case pending, approved, rejected
}

/// A provider signup application with verification documents and the $25 fee state.
nonisolated struct ProviderApplication: Codable, Hashable, Sendable {
    var businessName = ""
    var category = ""
    var area = ""
    var phone = ""
    var email = ""
    var description = ""
    var photoAttached = false
    var idType: IdType = .idCard
    var idAttached = false
    var licenseAttached = false
    var cardName = ""
    var cardNumber = ""
    var expiry = ""
    var cvc = ""
    var cardLast4 = ""
    var feePaid = false
    var status: ApplicationStatus = .pending
    var isAvailable = true
    var submittedAt: Date? = nil
}
