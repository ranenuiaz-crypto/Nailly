import Foundation

enum PaymentMethod: String, Codable, CaseIterable, Identifiable {
    case cash
    case card

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cash: return "Готівка"
        case .card: return "Картка"
        }
    }

    var icon: String {
        switch self {
        case .cash: return "banknote"
        case .card: return "creditcard"
        }
    }
}

enum AppointmentStatus: String, Codable, CaseIterable, Identifiable {
    case scheduled
    case completed
    case cancelled

    var id: String { rawValue }

    var title: String {
        switch self {
        case .scheduled: return "Заплановані"
        case .completed: return "Виконані"
        case .cancelled: return "Скасовані"
        }
    }

    var singleTitle: String {
        switch self {
        case .scheduled: return "Заплановано"
        case .completed: return "Виконано"
        case .cancelled: return "Скасовано"
        }
    }
}

struct Client: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var phone: String = ""
    var instagram: String = ""
    var note: String = ""
    var birthday: Date? = nil
    var isWaiting: Bool = false
    var createdAt: Date = Date()

    enum CodingKeys: String, CodingKey {
        case id, name, phone, instagram, note, birthday, isWaiting, createdAt
    }

    init(
        id: UUID = UUID(),
        name: String,
        phone: String = "",
        instagram: String = "",
        note: String = "",
        birthday: Date? = nil,
        isWaiting: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.phone = phone
        self.instagram = instagram
        self.note = note
        self.birthday = birthday
        self.isWaiting = isWaiting
        self.createdAt = createdAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "Без імені"
        phone = try c.decodeIfPresent(String.self, forKey: .phone) ?? ""
        instagram = try c.decodeIfPresent(String.self, forKey: .instagram) ?? ""
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        birthday = try c.decodeIfPresent(Date.self, forKey: .birthday)
        isWaiting = try c.decodeIfPresent(Bool.self, forKey: .isWaiting) ?? false
        createdAt = try c.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
    }

    var initials: String {
        let parts = name.split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map { String($0).uppercased() }
        return letters.isEmpty ? "?" : letters.joined()
    }
}

struct Appointment: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var clientId: UUID
    var date: Date
    var service: String
    var durationMinutes: Int = 90
    var price: Double
    var isPaid: Bool = false
    var status: AppointmentStatus = .scheduled
    var paymentMethod: PaymentMethod = .cash
    var note: String = ""

    enum CodingKeys: String, CodingKey {
        case id, clientId, date, service, durationMinutes, price, isPaid, status, paymentMethod, note
    }

    init(
        id: UUID = UUID(),
        clientId: UUID,
        date: Date,
        service: String,
        durationMinutes: Int = 90,
        price: Double,
        isPaid: Bool = false,
        status: AppointmentStatus? = nil,
        paymentMethod: PaymentMethod = .cash,
        note: String = ""
    ) {
        self.id = id
        self.clientId = clientId
        self.date = date
        self.service = service
        self.durationMinutes = durationMinutes
        self.price = price
        self.isPaid = isPaid
        self.status = status ?? (isPaid ? .completed : .scheduled)
        self.paymentMethod = paymentMethod
        self.note = note
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        clientId = try c.decode(UUID.self, forKey: .clientId)
        date = try c.decodeIfPresent(Date.self, forKey: .date) ?? Date()
        service = try c.decodeIfPresent(String.self, forKey: .service) ?? "Послуга"
        durationMinutes = try c.decodeIfPresent(Int.self, forKey: .durationMinutes) ?? 90
        price = try c.decodeIfPresent(Double.self, forKey: .price) ?? 0
        isPaid = try c.decodeIfPresent(Bool.self, forKey: .isPaid) ?? false
        status = try c.decodeIfPresent(AppointmentStatus.self, forKey: .status) ?? (isPaid ? .completed : .scheduled)
        paymentMethod = try c.decodeIfPresent(PaymentMethod.self, forKey: .paymentMethod) ?? .cash
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
    }
}

struct Expense: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var amount: Double
    var date: Date = Date()
}

struct Service: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var price: Double
    var durationMinutes: Int = 90

    enum CodingKeys: String, CodingKey {
        case id, name, price, durationMinutes
    }

    init(id: UUID = UUID(), name: String, price: Double, durationMinutes: Int = 90) {
        self.id = id
        self.name = name
        self.price = price
        self.durationMinutes = durationMinutes
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "Послуга"
        price = try c.decodeIfPresent(Double.self, forKey: .price) ?? 0
        durationMinutes = try c.decodeIfPresent(Int.self, forKey: .durationMinutes) ?? 90
    }
}

struct ShoppingItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var isChecked: Bool = false
}

struct NaillyBackup: Codable {
    var clients: [Client]
    var appointments: [Appointment]
    var expenses: [Expense]
    var services: [Service]
    var shoppingList: [ShoppingItem]
    var masterName: String
    var masterAddress: String
    var masterInstagram: String
    var reminderTemplate: String
    var enableSound: Bool
    var reminderMinutes: Int
}
