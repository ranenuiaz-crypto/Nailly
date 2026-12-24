import Foundation

struct Client: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var phone: String
    var instagram: String
    var note: String
}

struct Appointment: Identifiable, Codable, Hashable {
    var id = UUID()
    var clientId: UUID
    var date: Date
    var service: String
    var price: Double
    var isPaid: Bool = false
}

struct Expense: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var amount: Double
    var date: Date
}

struct Service: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var price: Double
}

struct ShoppingItem: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var isChecked: Bool = false
}
