import Foundation

/// Static catalog data for St. Maarten services (same as the Android and Expo apps).
enum MockData {

    /// Number every "Message" button goes to while testing (+1 721 588-9667).
    static let messageNumber = "17215889667"

    static let categories: [ServiceCategory] = [
        .init(id: "landscaping", name: "Landscaping", description: "Lawn care, gardening, tree trimming", icon: "leaf.fill", color: "#22C55E", bgLight: "#DCFCE7"),
        .init(id: "taxi", name: "Taxi & Transport", description: "Airport transfers, island tours, rides", icon: "car.fill", color: "#3B82F6", bgLight: "#DBEAFE"),
        .init(id: "babysitting", name: "Babysitting", description: "Child care and nanny services", icon: "figure.and.child.holdinghands", color: "#F472B6", bgLight: "#FCE7F3"),
        .init(id: "food-delivery", name: "Food Delivery", description: "Restaurant meals delivered to you", icon: "fork.knife", color: "#F97316", bgLight: "#FFEDD5"),
        .init(id: "home-repair", name: "Home Repair", description: "Plumbing, electrical, handyman", icon: "wrench.and.screwdriver.fill", color: "#6366F1", bgLight: "#E0E7FF"),
        .init(id: "cleaning", name: "Cleaning", description: "House cleaning and deep cleaning", icon: "sparkles", color: "#14B8A6", bgLight: "#CCFBF1"),
        .init(id: "pet-care", name: "Pet Care", description: "Dog walking, pet sitting, grooming", icon: "pawprint.fill", color: "#A855F7", bgLight: "#F3E8FF"),
        .init(id: "moving", name: "Moving & Hauling", description: "Furniture moving, deliveries", icon: "truck.box.fill", color: "#EAB308", bgLight: "#FEF9C3"),
        .init(id: "construction", name: "Construction", description: "Renovations, painting, repairs", icon: "hammer.fill", color: "#78716C", bgLight: "#F5F5F4"),
        .init(id: "property", name: "Property Care", description: "Pool maintenance, property management", icon: "house.fill", color: "#0EA5E9", bgLight: "#E0F2FE"),
        .init(id: "car-rental", name: "Car Rental", description: "Rent vehicles for island exploration", icon: "key.fill", color: "#0D9488", bgLight: "#CCFBF1"),
        .init(id: "mechanic", name: "Mechanic", description: "Auto repairs, maintenance, towing", icon: "gearshape.fill", color: "#B45309", bgLight: "#FEF3C7"),
        .init(id: "tutoring", name: "Tutoring", description: "Academic tutoring, test prep, lessons", icon: "graduationcap.fill", color: "#7C3AED", bgLight: "#EDE9FE"),
        .init(id: "haircare", name: "Hair Care", description: "Haircuts, styling, braids, treatments", icon: "scissors", color: "#DB2777", bgLight: "#FCE7F3"),
        .init(id: "pool-service", name: "Pool Service", description: "Pool cleaning, maintenance, repairs", icon: "figure.pool.swim", color: "#0284C7", bgLight: "#E0F2FE"),
        .init(id: "self-care", name: "Self Care", description: "Manicure, pedicure, massage", icon: "hands.sparkles.fill", color: "#E11D48", bgLight: "#FFE4E6"),
        .init(id: "tax-accounting", name: "Tax & Accounting", description: "Bookkeeping, taxes, business filing", icon: "banknote.fill", color: "#059669", bgLight: "#D1FAE5"),
    ]

    /// Extra everyday words people type, so search finds the right service.
    private static let categoryKeywords: [String: String] = [
        "landscaping": "lawn grass garden gardener yard tree trim mow plants",
        "taxi": "taxi cab ride driver airport transfer tour transport",
        "babysitting": "babysitter nanny child kids childcare sitter",
        "food-delivery": "food meal restaurant delivery eat lunch dinner takeout",
        "home-repair": "plumber plumbing electrician electrical handyman fix leak carpenter ac",
        "cleaning": "clean cleaner maid housekeeping deep clean laundry",
        "pet-care": "dog cat pet walk walker groom grooming sitter vet",
        "moving": "move mover moving hauling furniture truck delivery",
        "construction": "builder build renovation paint painter tile roof contractor",
        "property": "villa property management caretaker housekeeping",
        "car-rental": "car rent rental vehicle suv jeep scooter hire",
        "mechanic": "mechanic car repair garage tire tyre oil brakes battery tow towing engine",
        "tutoring": "tutor teacher lesson homework math english school exam",
        "haircare": "hair haircut barber salon braids stylist fade beard",
        "pool-service": "pool swimming clean chlorine filter",
        "self-care": "self care manicure pedicure massage nails nail spa facial wax waxing relax beauty",
        "tax-accounting": "tax taxes accounting accountant bookkeeping bookkeeper payroll invoice audit business filing",
    ]

    static let searchSuggestions = ["Massage", "Plumber", "Taxi", "Nails", "Mechanic", "Cleaning"]

    private static func words(_ query: String) -> [String] {
        query.lowercased().split(separator: " ").map(String.init).filter { !$0.isEmpty }
    }

    /// Categories whose name, description or keywords match the typed text.
    static func searchCategories(_ query: String) -> [ServiceCategory] {
        let w = words(query)
        guard !w.isEmpty else { return [] }
        return categories.filter { c in
            let haystack = "\(c.name) \(c.description) \(categoryKeywords[c.id] ?? "")".lowercased()
            return w.allSatisfy { haystack.contains($0) }
        }
    }

    /// Providers matching the typed text, or belonging to a matching service.
    static func searchProviders(_ query: String) -> [ServiceProvider] {
        let w = words(query)
        guard !w.isEmpty else { return [] }
        let matched = Set(searchCategories(query).map(\.id))
        return providers.filter { p in
            let haystack = "\(p.name) \(p.description) \(category(p.category)?.name ?? "")".lowercased()
            return matched.contains(p.category) || w.allSatisfy { haystack.contains($0) }
        }
        .sorted { $0.rating > $1.rating }
    }

    static let areas: [SxmArea] = [
        .init(id: "philipsburg", name: "Philipsburg", zone: "Dutch Side"),
        .init(id: "simpson-bay", name: "Simpson Bay", zone: "Dutch Side"),
        .init(id: "maho", name: "Maho", zone: "Dutch Side"),
        .init(id: "cupecoy", name: "Cupecoy", zone: "Dutch Side"),
        .init(id: "cole-bay", name: "Cole Bay", zone: "Dutch Side"),
        .init(id: "marigot", name: "Marigot", zone: "French Side"),
        .init(id: "grand-case", name: "Grand Case", zone: "French Side"),
        .init(id: "orient-bay", name: "Orient Bay", zone: "French Side"),
        .init(id: "cul-de-sac", name: "Cul-de-Sac", zone: "French Side"),
        .init(id: "french-quarter", name: "French Quarter", zone: "French Side"),
        .init(id: "south-reward", name: "South Reward", zone: "Dutch Side"),
        .init(id: "cay-hill", name: "Cay Hill", zone: "Dutch Side"),
    ]

    static let arrivalTimes: [ArrivalTime] = [
        .init(id: "asap", name: "ASAP", minutes: 0),
        .init(id: "15min", name: "15 min", minutes: 15),
        .init(id: "30min", name: "30 min", minutes: 30),
        .init(id: "1hour", name: "1 hour", minutes: 60),
        .init(id: "2hours", name: "2 hours", minutes: 120),
        .init(id: "today", name: "Today", minutes: 480),
        .init(id: "tomorrow", name: "Tomorrow", minutes: 1440),
    ]

    static func category(_ id: String) -> ServiceCategory? { categories.first { $0.id == id } }
    static func provider(_ id: String) -> ServiceProvider? { providers.first { $0.id == id } }
    static func areaName(_ id: String) -> String {
        areas.first { $0.id == id }?.name ?? id.replacingOccurrences(of: "-", with: " ")
    }
    static func providers(in categoryId: String) -> [ServiceProvider] {
        providers.filter { $0.category == categoryId }
    }

    static let priceEstimate: [String: Int] = ["$": 35, "$$": 75, "$$$": 120, "$$$$": 250]

    private static func p(_ id: String, _ name: String, _ category: String, _ rating: Double, _ reviews: Int,
                          _ price: String, _ areas: [String], _ response: String, _ desc: String,
                          _ phone: String, _ available: Bool, _ eta: String?) -> ServiceProvider {
        ServiceProvider(id: id, name: name, category: category, rating: rating, reviews: reviews, priceRange: price,
                        areas: areas, responseTime: response, description: desc, phone: phone,
                        isAvailable: available, eta: eta)
    }

    static let providers: [ServiceProvider] = [
        p("1", "Island Gardens", "landscaping", 4.8, 124, "$$", ["simpson-bay", "maho", "cupecoy", "cole-bay"], "15 min",
          "Professional landscaping services for villas and commercial properties. Lawn mowing, tree trimming, garden design.", "+1-721-555-0101", true, "20 min"),
        p("2", "Tropical Trim", "landscaping", 4.6, 89, "$", ["philipsburg", "cay-hill", "south-reward"], "30 min",
          "Affordable lawn care and maintenance. Weekly or one-time services available.", "+1-721-555-0102", true, "45 min"),
        p("3", "SXM Rides", "taxi", 4.9, 342, "$$", ["philipsburg", "simpson-bay", "maho", "marigot", "grand-case"], "5 min",
          "Reliable taxi service across St. Maarten. Airport transfers, island tours, and late-night rides.", "+1-721-555-0103", true, "5 min"),
        p("4", "Island Cruisers", "taxi", 4.7, 156, "$$$", ["simpson-bay", "maho", "cupecoy", "orient-bay"], "10 min",
          "Luxury vehicle service with professional drivers. Perfect for airport pickups and special occasions.", "+1-721-555-0104", true, "12 min"),
        p("5", "Caring Hands", "babysitting", 5.0, 67, "$$", ["simpson-bay", "cupecoy", "cole-bay", "marigot"], "20 min",
          "Experienced and certified childcare providers. CPR certified, background checked.", "+1-721-555-0105", true, "30 min"),
        p("6", "Island Nannies", "babysitting", 4.8, 92, "$$$", ["maho", "orient-bay", "grand-case", "cul-de-sac"], "1 hour",
          "Professional nanny services for tourists and residents. Multilingual staff available.", "+1-721-555-0106", false, "2 hours"),
        p("7", "SXM Eats Express", "food-delivery", 4.5, 523, "$", ["philipsburg", "simpson-bay", "maho", "marigot"], "45 min",
          "Fast food delivery from your favorite local restaurants. Real-time tracking.", "+1-721-555-0107", true, "35 min"),
        p("8", "Gourmet Go", "food-delivery", 4.7, 198, "$$", ["cupecoy", "cole-bay", "grand-case", "orient-bay"], "1 hour",
          "Premium delivery from fine dining restaurants. Temperature-controlled transport.", "+1-721-555-0108", true, "55 min"),
        p("9", "Fix-It Felix", "home-repair", 4.6, 145, "$$", ["simpson-bay", "cole-bay", "south-reward", "cay-hill"], "1 hour",
          "All-around handyman services. Plumbing, electrical, carpentry, and general repairs.", "+1-721-555-0109", true, "1 hour"),
        p("10", "SXM Plumbers", "home-repair", 4.9, 203, "$$$", ["philipsburg", "marigot", "french-quarter", "cay-hill"], "30 min",
          "Licensed plumbing professionals. Emergency services available 24/7.", "+1-721-555-0110", true, "25 min"),
        p("11", "Sparkle Squad", "cleaning", 4.8, 178, "$$", ["maho", "cupecoy", "orient-bay", "cul-de-sac"], "2 hours",
          "Professional cleaning for homes and vacation rentals. Deep cleaning available.", "+1-721-555-0111", true, "3 hours"),
        p("12", "Fresh Start", "cleaning", 4.5, 134, "$", ["simpson-bay", "cole-bay", "grand-case"], "1 hour",
          "Affordable cleaning services. Regular maintenance or one-time deep cleans.", "+1-721-555-0112", true, "1.5 hours"),
        p("13", "Paws & Relax", "pet-care", 5.0, 87, "$$", ["simpson-bay", "maho", "marigot", "french-quarter"], "30 min",
          "Dog walking, pet sitting, and basic grooming. Insured and pet-first-aid certified.", "+1-721-555-0113", true, "40 min"),
        p("14", "Island Movers", "moving", 4.7, 112, "$$$", ["philipsburg", "simpson-bay", "cole-bay", "marigot"], "2 hours",
          "Professional moving services. Trucks, packing supplies, and careful handling.", "+1-721-555-0114", false, "4 hours"),
        p("15", "Build Right SXM", "construction", 4.8, 76, "$$$$", ["cupecoy", "cole-bay", "orient-bay", "cul-de-sac"], "1 day",
          "Licensed construction and renovation. Painting, tiling, and major renovations.", "+1-721-555-0115", true, "Tomorrow"),
        p("16", "Villa Care Pro", "property", 4.9, 94, "$$$", ["maho", "simpson-bay", "orient-bay", "grand-case"], "1 hour",
          "Complete property management. Pool maintenance, housekeeping, and guest services.", "+1-721-555-0116", true, "45 min"),
        p("17", "Island Wheels", "car-rental", 4.7, 186, "$", ["simpson-bay", "maho", "philipsburg", "marigot"], "30 min",
          "Wide selection of vehicles from compact cars to SUVs. Airport pickup and drop-off available.", "+1-721-555-0117", true, "30 min"),
        p("18", "SXM Auto Rentals", "car-rental", 4.5, 134, "$", ["cole-bay", "cay-hill", "south-reward", "french-quarter"], "1 hour",
          "Affordable daily and weekly rentals. Free delivery to your hotel or villa.", "+1-721-555-0118", true, "1 hour"),
        p("19", "SXM Auto Care", "mechanic", 4.9, 211, "$", ["cole-bay", "simpson-bay", "philipsburg", "cay-hill"], "1 hour",
          "Full-service auto repair shop. Engine diagnostics, brake service, AC repair, and more.", "+1-721-555-0119", true, "1 hour"),
        p("20", "Quick Fix Garage", "mechanic", 4.6, 98, "$$", ["marigot", "grand-case", "french-quarter", "cul-de-sac"], "2 hours",
          "Mobile mechanic service. We come to you for oil changes, tire repairs, and roadside assistance.", "+1-721-555-0120", true, "2 hours"),
        p("21", "SXM Scholars", "tutoring", 4.9, 145, "$", ["philipsburg", "simpson-bay", "cole-bay", "cay-hill"], "1 hour",
          "Certified tutors for all ages. Math, English, Science, SAT/ACT prep, and homework help.", "+1-721-555-0121", true, "1 hour"),
        p("22", "Island Tutors", "tutoring", 4.7, 89, "$$", ["marigot", "grand-case", "orient-bay", "french-quarter"], "2 hours",
          "Bilingual tutoring in French and English. Primary school through university level subjects.", "+1-721-555-0122", true, "2 hours"),
        p("23", "Island Glam Studio", "haircare", 4.8, 234, "$", ["simpson-bay", "maho", "cupecoy", "cole-bay"], "30 min",
          "Full-service hair salon. Cuts, color, braids, extensions, and special occasion styling.", "+1-721-555-0123", true, "45 min"),
        p("24", "Fresh Cuts SXM", "haircare", 4.6, 178, "$", ["philipsburg", "cay-hill", "south-reward", "marigot"], "15 min",
          "Modern barbershop and hair care. Fades, lineups, beard trims, and hair treatments.", "+1-721-555-0124", true, "20 min"),
        p("25", "Crystal Clear Pools", "pool-service", 4.9, 112, "$", ["maho", "cupecoy", "simpson-bay", "orient-bay"], "1 hour",
          "Professional pool cleaning and maintenance. Chemical balancing, filter cleaning, and equipment repair.", "+1-721-555-0125", true, "1 hour"),
        p("26", "AquaPro SXM", "pool-service", 4.7, 76, "$$", ["cole-bay", "cay-hill", "grand-case", "cul-de-sac"], "2 hours",
          "Complete pool services for villas and resorts. Weekly maintenance plans and emergency repairs available.", "+1-721-555-0126", true, "2 hours"),
        p("27", "Island Bliss Spa", "self-care", 4.9, 168, "$$", ["simpson-bay", "maho", "cupecoy", "philipsburg"], "30 min",
          "Relaxing massages, manicures, and pedicures. Visit our studio or book an in-villa session.", "+1-721-555-0127", true, "45 min"),
        p("28", "Polished Nail Bar", "self-care", 4.7, 121, "$", ["cole-bay", "cay-hill", "marigot", "grand-case"], "20 min",
          "Manicures, pedicures, gel and acrylic nails. Walk-ins welcome, mobile service available.", "+1-721-555-0128", true, "30 min"),
        p("29", "SXM Tax Services", "tax-accounting", 4.8, 87, "$$", ["philipsburg", "simpson-bay", "cole-bay", "cay-hill"], "1 day",
          "Personal and business tax preparation. Bookkeeping, annual filings, and tax advisory.", "+1-721-555-0129", true, "Tomorrow"),
        p("30", "Ledger Pro Accounting", "tax-accounting", 4.7, 64, "$$$", ["marigot", "grand-case", "orient-bay", "simpson-bay"], "2 hours",
          "Full-service accounting firm. Payroll, incorporation, audits, and financial planning.", "+1-721-555-0130", false, "2 hours"),
    ]

    static let defaultBookings: [Booking] = [
        Booking(id: "1", service: "Taxi Service", provider: "SXM Rides", date: "Today", time: "2:30 PM",
                status: .upcoming, from: "Princess Juliana Airport", to: "Simpson Bay Resort", price: "$35"),
        Booking(id: "2", service: "Home Cleaning", provider: "Sparkle Squad", date: "Tomorrow", time: "10:00 AM",
                status: .confirmed, address: "Cupecoy Villa 12", price: "$120"),
        Booking(id: "3", service: "Landscaping", provider: "Island Gardens", date: "Apr 5, 2026", time: "9:00 AM",
                status: .completed, address: "Maho Beach Villa", price: "$85"),
    ]
}
