import Foundation
import Observation

/// Bookings saved on this device.
@Observable
final class BookingsStore {
    private let key = "bookings"
    private(set) var bookings: [Booking]

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let stored = try? JSONDecoder().decode([Booking].self, from: data) {
            bookings = stored
        } else {
            bookings = MockData.defaultBookings
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(bookings) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    @discardableResult
    func add(service: String, provider: String, date: String, time: String, price: String,
             from: String? = nil, to: String? = nil, address: String? = nil) -> Booking {
        let booking = Booking(id: String(Int(Date().timeIntervalSince1970 * 1000)), service: service, provider: provider,
                              date: date, time: time, from: from, to: to, address: address, price: price)
        bookings.insert(booking, at: 0)
        persist()
        return booking
    }

    func cancel(_ id: String) {
        guard let index = bookings.firstIndex(where: { $0.id == id }) else { return }
        bookings[index].status = .cancelled
        persist()
    }
}

/// The provider signup application, saved on this device.
@Observable
final class ProviderStore {
    private let key = "provider_application"
    private(set) var application: ProviderApplication?

    init() {
        if let data = UserDefaults.standard.data(forKey: key) {
            application = try? JSONDecoder().decode(ProviderApplication.self, from: data)
        }
    }

    private func persist() {
        if let application, let data = try? JSONEncoder().encode(application) {
            UserDefaults.standard.set(data, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    /// Submits the application for review after the $25 fee step.
    func submit(_ form: ProviderApplication) {
        var app = form
        let digits = form.cardNumber.filter(\.isNumber)
        app.cardLast4 = String(digits.suffix(4))
        app.cardNumber = ""
        app.cvc = ""
        app.feePaid = true
        app.status = .pending
        app.submittedAt = Date()
        application = app
        persist()
    }

    /// Providers can toggle availability only after approval.
    func toggleAvailability() {
        guard var app = application, app.status == .approved else { return }
        app.isAvailable.toggle()
        application = app
        persist()
    }
}
