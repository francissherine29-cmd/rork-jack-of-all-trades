import SwiftUI

struct BookingsView: View {
    @Environment(BookingsStore.self) private var store
    @State private var tab = "upcoming"
    @State private var cancelTarget: Booking?

    private var visible: [Booking] {
        store.bookings.filter {
            tab == "upcoming"
                ? ($0.status != .completed && $0.status != .cancelled)
                : $0.status == .completed
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 16) {
                Text("My Bookings").font(.system(size: 28, weight: .heavy)).foregroundStyle(.white)
                HStack(spacing: 4) {
                    tabButton("Upcoming", "upcoming")
                    tabButton("Completed", "completed")
                }
                .padding(4)
                .background(.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .sensoryFeedback(.selection, trigger: tab)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.cyan.ignoresSafeArea(edges: .top))

            ScrollView {
                if visible.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: tab == "upcoming" ? "calendar.badge.plus" : "checkmark.circle")
                            .font(.system(size: 44)).foregroundStyle(Theme.border)
                        Text(tab == "upcoming" ? LocalizedStringKey("No upcoming bookings") : LocalizedStringKey("No completed bookings"))
                            .font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.textDark)
                        Text(LocalizedStringKey(tab == "upcoming" ? "Book a service from the Home tab and it will show up here."
                                               : "Finished bookings will appear here."))
                            .font(.system(size: 14)).foregroundStyle(Theme.textMuted).multilineTextAlignment(.center)
                    }
                    .padding(40)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 40)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(visible) { booking in
                            BookingCard(booking: booking) { cancelTarget = booking }
                                .transition(.opacity.combined(with: .move(edge: .leading)))
                        }
                    }
                    .padding(16)
                }
            }
            .animation(.snappy, value: visible)
        }
        .background(Theme.background)
        .toolbar(.hidden, for: .navigationBar)
        .confirmationDialog("Cancel this booking?", isPresented: Binding(get: { cancelTarget != nil }, set: { if !$0 { cancelTarget = nil } }),
                            titleVisibility: .visible, presenting: cancelTarget) { booking in
            Button("Cancel Booking", role: .destructive) { store.cancel(booking.id) }
            Button("Keep Booking", role: .cancel) {}
        } message: { booking in
            Text("\(booking.service) with \(booking.provider)")
        }
    }

    private func tabButton(_ title: String, _ value: String) -> some View {
        Button {
            withAnimation(.snappy) { tab = value }
        } label: {
            Text(LocalizedStringKey(title))
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(tab == value ? Theme.cyan : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background {
                    if tab == value {
                        RoundedRectangle(cornerRadius: 9, style: .continuous).fill(.white)
                    }
                }
        }
        .buttonStyle(.plain)
    }
}

private struct BookingCard: View {
    let booking: Booking
    let onCancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(booking.service).font(.system(size: 17, weight: .bold)).foregroundStyle(Theme.textDark)
                    Text(booking.provider).font(.system(size: 14)).foregroundStyle(Theme.textMuted)
                }
                Spacer()
                StatusBadge(status: booking.status)
            }
            VStack(alignment: .leading, spacing: 6) {
                row("calendar", "\(booking.date) • \(booking.time)")
                if let from = booking.from, let to = booking.to {
                    row("arrow.triangle.turn.up.right.diamond", "\(from) → \(to)")
                }
                if let address = booking.address {
                    row("mappin.and.ellipse", address)
                }
            }
            Divider()
            HStack {
                Text(booking.price).font(.system(size: 18, weight: .heavy)).foregroundStyle(Theme.textDark)
                Spacer()
                if booking.status == .upcoming || booking.status == .confirmed {
                    Button("Cancel", action: onCancel)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.red)
                }
            }
        }
        .padding(16)
        .card()
    }

    private func row(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 13)).foregroundStyle(Theme.cyan).frame(width: 18)
            Text(text).font(.system(size: 14)).foregroundStyle(Theme.textBody)
        }
    }
}

private struct StatusBadge: View {
    let status: BookingStatus

    var body: some View {
        let (bg, fg): (String, String) = switch status {
        case .upcoming: ("#DBEAFE", "#1D4ED8")
        case .confirmed: ("#DCFCE7", "#15803D")
        case .completed: ("#F1F5F9", "#475569")
        case .cancelled: ("#FEE2E2", "#DC2626")
        }
        Text(LocalizedStringKey(status.label))
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(Color(hex: fg))
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(Color(hex: bg), in: Capsule())
    }
}
