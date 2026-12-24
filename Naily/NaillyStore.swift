import SwiftUI
import Contacts
import ContactsUI

class NaillyStore: ObservableObject {
    @Published var clients: [Client] = [] { didSet { save(clients, key: "nailly_clients") } }
    @Published var appointments: [Appointment] = [] { didSet { save(appointments, key: "nailly_appointments") } }
    @Published var expenses: [Expense] = [] { didSet { save(expenses, key: "nailly_expenses") } }
    @Published var services: [Service] = [] { didSet { save(services, key: "nailly_services") } }
    @Published var shoppingList: [ShoppingItem] = [] { didSet { save(shoppingList, key: "nailly_shopping_list") } }
    
    @Published var masterName: String = "Nailly Studio" { didSet { UserDefaults.standard.set(masterName, forKey: "master_name") } }
    @Published var masterAddress: String = "" { didSet { UserDefaults.standard.set(masterAddress, forKey: "master_address") } }
    @Published var masterInstagram: String = "" { didSet { UserDefaults.standard.set(masterInstagram, forKey: "master_instagram") } }
    @Published var reminderTemplate: String = "Привіт, {ім'я}! Чекаємо вас {дата} о {час} на {послуга}." { didSet { UserDefaults.standard.set(reminderTemplate, forKey: "reminder_template") } }
    @Published var enableSound: Bool = true { didSet { UserDefaults.standard.set(enableSound, forKey: "enable_sound") } }
    @Published var reminderMinutes: Int = 15 { didSet { UserDefaults.standard.set(reminderMinutes, forKey: "reminder_minutes") } }

    init() {
        self.clients = load([Client].self, key: "nailly_clients") ?? []
        self.appointments = load([Appointment].self, key: "nailly_appointments") ?? []
        self.expenses = load([Expense].self, key: "nailly_expenses") ?? []
        self.services = load([Service].self, key: "nailly_services") ?? []
        self.shoppingList = load([ShoppingItem].self, key: "nailly_shopping_list") ?? []
        
        self.masterName = UserDefaults.standard.string(forKey: "master_name") ?? "Nailly Studio"
        self.masterAddress = UserDefaults.standard.string(forKey: "master_address") ?? ""
        self.masterInstagram = UserDefaults.standard.string(forKey: "master_instagram") ?? ""
        self.reminderTemplate = UserDefaults.standard.string(forKey: "reminder_template") ?? "Привіт, {ім'я}! Чекаємо вас {дата} о {час} на {послуга}."
        self.enableSound = UserDefaults.standard.bool(forKey: "enable_sound") 
        self.reminderMinutes = UserDefaults.standard.integer(forKey: "reminder_minutes")
        if self.reminderMinutes == 0 { self.reminderMinutes = 15 }
    }

    private func save<T: Codable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load<T: Codable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode(type, from: data) else { return nil }
        return decoded
    // Actions
    func saveProfile(name: String, address: String, instagram: String) {
        self.masterName = name
        self.masterAddress = address
        self.masterInstagram = cleanInstagram(instagram)
    }
    
    func resetReminderTemplate() {
        self.reminderTemplate = "Привіт, {ім'я}! Чекаємо вас {дата} о {час} на {послуга}."
    }
    
    func addService(name: String, price: Double) {
        let newService = Service(name: name, price: price)
        self.services.append(newService)
    }
    
    func testSound() {
        // Simple haptic feedback as a "sound" test for now
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    func resetToDemoData() {
        self.clients = [
            Client(name: "Олена Коваль", phone: "+380501234567", instagram: "olena_k", note: "Корекція"),
            Client(name: "Марія Петренко", phone: "+380671234567", instagram: "mari_p", note: "Нарощування")
        ]
        self.services = [
            Service(name: "Манікюр + Гель-лак", price: 650),
            Service(name: "Педикюр", price: 800)
        ]
        self.appointments = [
            Appointment(clientId: clients[0].id, date: Date(), service: "Манікюр + Гель-лак", price: 650, isPaid: true)
        ]
        self.shoppingList = [
            ShoppingItem(title: "Пилки 180", isChecked: false),
            ShoppingItem(title: "База", isChecked: true)
        ]
    }

    }

    func cleanInstagram(_ input: String) -> String {
        var clean = input.replacingOccurrences(of: "https://www.instagram.com/", with: "")
                         .replacingOccurrences(of: "https://instagram.com/", with: "")
                         .replacingOccurrences(of: "http://instagram.com/", with: "")
                         .replacingOccurrences(of: "@", with: "")
        if let index = clean.firstIndex(of: "?") { clean = String(clean[..<index]) }
        if clean.hasSuffix("/") { clean.removeLast() }
        return clean
    }

    func openInstagram(username: String) {
        let appURL = URL(string: "instagram://user?username=\(username)")!
        let webURL = URL(string: "https://instagram.com/\(username)")!
        if UIApplication.shared.canOpenURL(appURL) {
            UIApplication.shared.open(appURL)
        } else {
            UIApplication.shared.open(webURL)
        }
    }
}
