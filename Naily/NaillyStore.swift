import SwiftUI
import UIKit
import Contacts
import AudioToolbox
import UserNotifications

final class NotificationManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined

    private let identifierPrefix = "nailly_appt_"
    private let testIdentifier = "nailly_test_notification"

    private override init() {
        super.init()
    }

    func configure() {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        refreshAuthorizationStatus()
    }

    func refreshAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.authorizationStatus = settings.authorizationStatus
            }
        }
    }

    func requestAuthorization(completion: ((Bool) -> Void)? = nil) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                self.refreshAuthorizationStatus()
                completion?(granted)
            }
        }
    }

    // Ensure banners and sound play even when the app is open in the foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        let enableSound = UserDefaults.standard.object(forKey: "enable_sound") == nil
            ? true
            : UserDefaults.standard.bool(forKey: "enable_sound")
        if enableSound {
            completionHandler([.banner, .list, .sound, .badge])
        } else {
            completionHandler([.banner, .list, .badge])
        }
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        DispatchQueue.main.async {
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
        completionHandler()
    }

    func scheduleReminder(
        for appointment: Appointment,
        clientName: String,
        minutesBefore: Int,
        enableSound: Bool
    ) {
        let center = UNUserNotificationCenter.current()
        let identifier = reminderIdentifier(for: appointment.id)
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        guard appointment.status == .scheduled else { return }
        let fireDate = appointment.date.addingTimeInterval(TimeInterval(-minutesBefore * 60))
        guard fireDate > Date() else { return }

        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                self.addReminderRequest(
                    for: appointment,
                    clientName: clientName,
                    minutesBefore: minutesBefore,
                    enableSound: enableSound
                )
            case .notDetermined:
                self.requestAuthorization { granted in
                    if granted {
                        self.addReminderRequest(
                            for: appointment,
                            clientName: clientName,
                            minutesBefore: minutesBefore,
                            enableSound: enableSound
                        )
                    }
                }
            default:
                break
            }
        }
    }

    private func addReminderRequest(
        for appointment: Appointment,
        clientName: String,
        minutesBefore: Int,
        enableSound: Bool
    ) {
        let fireDate = appointment.date.addingTimeInterval(TimeInterval(-minutesBefore * 60))
        guard appointment.status == .scheduled, fireDate > Date() else { return }

        let timeFormatter = DateFormatter()
        timeFormatter.locale = Locale(identifier: "uk_UA")
        timeFormatter.dateFormat = "HH:mm"
        let timeStr = timeFormatter.string(from: appointment.date)

        let content = UNMutableNotificationContent()
        content.title = "Нагадування про запис"
        content.body = "\(clientName) о \(timeStr) — \(appointment.service) (через \(minutesBefore) хв)"
        content.sound = enableSound ? .default : nil
        content.badge = 1

        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(
            identifier: reminderIdentifier(for: appointment.id),
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }

    func cancelReminder(for appointmentId: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [reminderIdentifier(for: appointmentId)])
    }

    func rescheduleAll(appointments: [Appointment], clients: [Client], minutesBefore: Int, enableSound: Bool) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            let isAllowed = settings.authorizationStatus == .authorized
                || settings.authorizationStatus == .provisional
                || settings.authorizationStatus == .ephemeral

            center.getPendingNotificationRequests { requests in
                let oldIds = requests.map(\.identifier).filter { $0.hasPrefix(self.identifierPrefix) }
                if !oldIds.isEmpty {
                    center.removePendingNotificationRequests(withIdentifiers: oldIds)
                }
                guard isAllowed else { return }
                for appointment in appointments where appointment.status == .scheduled {
                    let name = clients.first(where: { $0.id == appointment.clientId })?.name ?? "Клієнтка"
                    self.addReminderRequest(
                        for: appointment,
                        clientName: name,
                        minutesBefore: minutesBefore,
                        enableSound: enableSound
                    )
                }
            }
        }
    }

    func scheduleTestNotification(enableSound: Bool, completion: ((Bool) -> Void)? = nil) {
        requestAuthorization { granted in
            guard granted else {
                completion?(false)
                return
            }
            let content = UNMutableNotificationContent()
            content.title = "Тест сповіщення Nailly"
            content.body = enableSound
                ? "Звукове нагадування працює коректно ✨"
                : "Сповіщення працює (звук вимкнено в налаштуваннях)."
            content.sound = enableSound ? .default : nil
            content.badge = 1

            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
            let request = UNNotificationRequest(
                identifier: self.testIdentifier,
                content: content,
                trigger: trigger
            )
            UNUserNotificationCenter.current().add(request) { error in
                DispatchQueue.main.async {
                    completion?(error == nil)
                }
            }
        }
    }

    private func reminderIdentifier(for appointmentId: UUID) -> String {
        "\(identifierPrefix)\(appointmentId.uuidString)"
    }
}

final class NaillyStore: ObservableObject {
    static let defaultReminderTemplate = "Привіт, {ім'я} ✨ Нагадую про запис на {дата} о {час} ({послуга}, {ціна}). Адреса: {адреса}. Якщо плани зміняться — напиши, будь ласка 💕 До зустрічі!"

    @Published var clients: [Client] = [] { didSet { save(clients, key: "nailly_clients") } }
    @Published var appointments: [Appointment] = [] { didSet { save(appointments, key: "nailly_appointments") } }
    @Published var expenses: [Expense] = [] { didSet { save(expenses, key: "nailly_expenses") } }
    @Published var services: [Service] = [] { didSet { save(services, key: "nailly_services") } }
    @Published var shoppingList: [ShoppingItem] = [] { didSet { save(shoppingList, key: "nailly_shopping_list") } }

    @Published var masterName: String = "Nailly Studio" { didSet { UserDefaults.standard.set(masterName, forKey: "master_name") } }
    @Published var masterAddress: String = "" { didSet { UserDefaults.standard.set(masterAddress, forKey: "master_address") } }
    @Published var masterInstagram: String = "" { didSet { UserDefaults.standard.set(masterInstagram, forKey: "master_instagram") } }
    @Published var reminderTemplate: String = NaillyStore.defaultReminderTemplate { didSet { UserDefaults.standard.set(reminderTemplate, forKey: "reminder_template") } }
    @Published var enableSound: Bool = true {
        didSet {
            UserDefaults.standard.set(enableSound, forKey: "enable_sound")
            rescheduleAllNotifications()
        }
    }
    @Published var reminderMinutes: Int = 15 {
        didSet {
            UserDefaults.standard.set(reminderMinutes, forKey: "reminder_minutes")
            rescheduleAllNotifications()
        }
    }
    @Published var selectedSoundId: Int = 1007 { didSet { UserDefaults.standard.set(selectedSoundId, forKey: "selected_sound_id") } }

    static let iosSounds: [(id: Int, name: String)] = [
        (1007, "Три-тон (Ніжний)"),
        (1013, "Дзвіночок (Glass)"),
        (1008, "Передзвін (Chime)"),
        (1103, "М'який акорд (Tink)"),
        (1016, "Легке повідомлення"),
        (1005, "Класичний сигнал")
    ]

    @Published var toastMessage: String? = nil

    init() {
        self.clients = load([Client].self, key: "nailly_clients") ?? []
        self.appointments = load([Appointment].self, key: "nailly_appointments") ?? []
        self.expenses = load([Expense].self, key: "nailly_expenses") ?? []
        self.services = load([Service].self, key: "nailly_services") ?? []
        self.shoppingList = load([ShoppingItem].self, key: "nailly_shopping_list") ?? []

        self.masterName = UserDefaults.standard.string(forKey: "master_name") ?? "Natali_kuzmich_nails"
        self.masterAddress = UserDefaults.standard.string(forKey: "master_address") ?? ""
        self.masterInstagram = UserDefaults.standard.string(forKey: "master_instagram") ?? "natali_kuzmich_nails"
        self.reminderTemplate = UserDefaults.standard.string(forKey: "reminder_template") ?? NaillyStore.defaultReminderTemplate
        if UserDefaults.standard.object(forKey: "enable_sound") != nil {
            self.enableSound = UserDefaults.standard.bool(forKey: "enable_sound")
        } else {
            self.enableSound = true
        }
        let savedMinutes = UserDefaults.standard.integer(forKey: "reminder_minutes")
        self.reminderMinutes = savedMinutes == 0 ? 15 : savedMinutes
        let savedSound = UserDefaults.standard.integer(forKey: "selected_sound_id")
        self.selectedSoundId = savedSound == 0 ? 1007 : savedSound

        // Clean any old query strings in saved Instagram handles
        let cleanedClients = self.clients.map { c -> Client in
            var copy = c
            copy.instagram = cleanInstagram(c.instagram)
            return copy
        }
        if cleanedClients != self.clients {
            self.clients = cleanedClients
        }
        rescheduleAllNotifications()
    }

    // MARK: - Persistence
    private func save<T: Codable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load<T: Codable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode(type, from: data) else {
            return nil
        }
        return decoded
    }

    func showToast(_ message: String) {
        DispatchQueue.main.async {
            withAnimation { self.toastMessage = message }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                if self.toastMessage == message {
                    withAnimation { self.toastMessage = nil }
                }
            }
        }
    }

    // MARK: - Profile & Settings
    func saveProfile(name: String, address: String, instagram: String) {
        self.masterName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.masterAddress = address.trimmingCharacters(in: .whitespacesAndNewlines)
        self.masterInstagram = cleanInstagram(instagram)
        showToast("Профіль збережено")
    }

    func resetReminderTemplate() {
        self.reminderTemplate = NaillyStore.defaultReminderTemplate
        showToast("Повернуто стандартний шаблон")
    }

    func previewSound(_ soundId: Int) {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        AudioServicesPlaySystemSound(SystemSoundID(soundId))
    }

    func testSound() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        NotificationManager.shared.scheduleTestNotification(enableSound: enableSound) { [weak self] success in
            if success {
                self?.showToast("Тест сповіщення надіслано")
            } else {
                self?.showToast("Дозвольте сповіщення в Налаштуваннях iPhone")
            }
        }
    }

    // MARK: - Services
    func addService(name: String, price: Double, durationMinutes: Int = 90) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        services.append(Service(name: trimmed, price: price, durationMinutes: durationMinutes))
        showToast("Послугу додано")
    }

    func updateService(_ service: Service) {
        if let idx = services.firstIndex(where: { $0.id == service.id }) {
            services[idx] = service
            showToast("Послугу оновлено")
        }
    }

    func deleteService(_ service: Service) {
        services.removeAll { $0.id == service.id }
    }

    // MARK: - Clients
    func addOrUpdateClient(_ client: Client) {
        var copy = client
        copy.name = copy.name.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.phone = copy.phone.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.instagram = cleanInstagram(copy.instagram)
        guard !copy.name.isEmpty else { return }

        if let idx = clients.firstIndex(where: { $0.id == copy.id }) {
            clients[idx] = copy
            showToast("Клієнтку оновлено")
        } else {
            clients.append(copy)
            showToast("Клієнтку додано")
        }
    }

    func client(for id: UUID) -> Client? {
        clients.first(where: { $0.id == id })
    }

    func visitCount(for clientId: UUID) -> Int {
        appointments.filter { $0.clientId == clientId && $0.status != .cancelled }.count
    }

    func totalSpent(for clientId: UUID) -> Double {
        appointments
            .filter { $0.clientId == clientId && ($0.status == .completed || $0.isPaid) }
            .reduce(0) { $0 + $1.price }
    }

    var waitingClients: [Client] {
        clients.filter { $0.isWaiting }.sorted { $0.name < $1.name }
    }

    var clientsNeedingCorrection: [Client] {
        let cal = Calendar.current
        let now = Date()
        return clients.filter { client in
            guard let lastCompleted = appointments
                .filter({ $0.clientId == client.id && ($0.status == .completed || $0.isPaid) })
                .map({ $0.date })
                .max()
            else { return false }

            let days = cal.dateComponents([.day], from: lastCompleted, to: now).day ?? 0
            let hasFuture = appointments.contains {
                $0.clientId == client.id && $0.status == .scheduled && $0.date >= cal.startOfDay(for: now)
            }
            return days >= 21 && !hasFuture
        }
    }

    var todayBirthdayClients: [Client] {
        let cal = Calendar.current
        let today = cal.dateComponents([.month, .day], from: Date())
        return clients.filter { client in
            guard let bday = client.birthday else { return false }
            let bc = cal.dateComponents([.month, .day], from: bday)
            return bc.month == today.month && bc.day == today.day
        }
    }

    // MARK: - Contacts Import (iPhone + Instagram parsing)
    func importContacts(_ contacts: [CNContact]) -> Int {
        var added = 0
        for contact in contacts {
            let fullName = [contact.givenName, contact.familyName]
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
                .joined(separator: " ")
            let phone = contact.phoneNumbers.first?.value.stringValue.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let insta = extractInstagram(from: contact)

            guard !fullName.isEmpty || !phone.isEmpty || !insta.isEmpty else { continue }
            let displayName = fullName.isEmpty ? (insta.isEmpty ? phone : "@\(insta)") : fullName

            // Deduplicate by normalized phone or instagram
            let normPhone = normalizePhone(phone)
            let exists = clients.contains { existing in
                if !normPhone.isEmpty && normalizePhone(existing.phone) == normPhone { return true }
                if !insta.isEmpty && existing.instagram.lowercased() == insta.lowercased() { return true }
                return false
            }
            if exists { continue }

            var birthdayDate: Date? = nil
            if let b = contact.birthday, let month = b.month, let day = b.day {
                var comps = DateComponents()
                comps.year = b.year ?? 2000
                comps.month = month
                comps.day = day
                birthdayDate = Calendar.current.date(from: comps)
            }

            clients.append(Client(
                name: displayName,
                phone: phone,
                instagram: insta,
                note: contact.note.trimmingCharacters(in: .whitespacesAndNewlines),
                birthday: birthdayDate
            ))
            added += 1
        }
        showToast(added > 0 ? "Імпортовано контактів: \(added)" : "Нових контактів немає (уже є в базі)")
        return added
    }

    private func extractInstagram(from contact: CNContact) -> String {
        // 1) Social Profiles
        for social in contact.socialProfiles {
            let service = social.value.service.lowercased()
            if service.contains("instagram") {
                let cleaned = cleanInstagram(social.value.username)
                if !cleaned.isEmpty { return cleaned }
            }
        }
        // 2) URL addresses
        for url in contact.urlAddresses {
            let str = url.value as String
            if str.lowercased().contains("instagram.com") || str.lowercased().contains("instagr.am") {
                let cleaned = cleanInstagram(str)
                if !cleaned.isEmpty { return cleaned }
            }
        }
        // 3) Notes
        let note = contact.note
        if !note.isEmpty {
            if let range = note.range(of: #"(?:https?://)?(?:www\.)?(?:instagram\.com|instagr\.am)/[A-Za-z0-9._]+"#, options: .regularExpression) {
                let cleaned = cleanInstagram(String(note[range]))
                if !cleaned.isEmpty { return cleaned }
            }
            if let range = note.range(of: #"@[A-Za-z0-9._]{2,30}"#, options: .regularExpression) {
                let cleaned = cleanInstagram(String(note[range]))
                if !cleaned.isEmpty { return cleaned }
            }
        }
        return ""
    }

    func normalizePhone(_ phone: String) -> String {
        phone.filter { $0.isNumber }
    }

    // MARK: - Appointments
    func conflictingAppointment(
        for start: Date,
        durationMinutes: Int,
        excluding appointmentId: UUID? = nil
    ) -> Appointment? {
        let cal = Calendar.current
        let end = start.addingTimeInterval(TimeInterval(max(durationMinutes, 1) * 60))
        return appointments
            .filter { app in
                if let excludeId = appointmentId, app.id == excludeId { return false }
                guard app.status != .cancelled else { return false }
                guard cal.isDate(app.date, inSameDayAs: start) else { return false }
                let existingStart = app.date
                let existingEnd = existingStart.addingTimeInterval(TimeInterval(max(app.durationMinutes, 1) * 60))
                return start < existingEnd && end > existingStart
            }
            .sorted { $0.date < $1.date }
            .first
    }

    func addAppointment(_ appointment: Appointment) {
        appointments.append(appointment)
        appointments.sort { $0.date < $1.date }
        scheduleNotification(for: appointment)
        showToast("Запис додано")
    }

    func updateAppointment(_ appointment: Appointment) {
        if let idx = appointments.firstIndex(where: { $0.id == appointment.id }) {
            appointments[idx] = appointment
            appointments.sort { $0.date < $1.date }
            scheduleNotification(for: appointment)
            showToast("Запис оновлено")
        }
    }

    func completeAppointment(_ appointment: Appointment, paymentMethod: PaymentMethod) {
        if let idx = appointments.firstIndex(where: { $0.id == appointment.id }) {
            appointments[idx].status = .completed
            appointments[idx].isPaid = true
            appointments[idx].paymentMethod = paymentMethod
            NotificationManager.shared.cancelReminder(for: appointment.id)
            showToast("Оплачено (\(paymentMethod.title))")
        }
    }

    func cancelAppointment(_ appointment: Appointment) {
        if let idx = appointments.firstIndex(where: { $0.id == appointment.id }) {
            appointments[idx].status = .cancelled
            appointments[idx].isPaid = false
            NotificationManager.shared.cancelReminder(for: appointment.id)
            showToast("Запис скасовано")
        }
    }

    func deleteAppointment(_ appointment: Appointment) {
        appointments.removeAll { $0.id == appointment.id }
        NotificationManager.shared.cancelReminder(for: appointment.id)
    }

    func scheduleNotification(for appointment: Appointment) {
        let name = client(for: appointment.clientId)?.name ?? "Клієнтка"
        NotificationManager.shared.scheduleReminder(
            for: appointment,
            clientName: name,
            minutesBefore: reminderMinutes,
            enableSound: enableSound
        )
    }

    func rescheduleAllNotifications() {
        NotificationManager.shared.rescheduleAll(
            appointments: appointments,
            clients: clients,
            minutesBefore: reminderMinutes,
            enableSound: enableSound
        )
    }

    // MARK: - Expenses & Shopping List
    func addExpense(title: String, amount: Double, date: Date = Date()) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, amount > 0 else { return }
        expenses.append(Expense(title: trimmed, amount: amount, date: date))
        showToast("Витрату додано")
    }

    func deleteExpense(_ expense: Expense) {
        expenses.removeAll { $0.id == expense.id }
    }

    func addShoppingItem(title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        shoppingList.append(ShoppingItem(title: trimmed, isChecked: false))
    }

    func toggleShoppingItem(_ item: ShoppingItem) {
        if let idx = shoppingList.firstIndex(where: { $0.id == item.id }) {
            shoppingList[idx].isChecked.toggle()
        }
    }

    func deleteShoppingItem(_ item: ShoppingItem) {
        shoppingList.removeAll { $0.id == item.id }
    }

    func clearCheckedShoppingItems() {
        shoppingList.removeAll { $0.isChecked }
    }

    // MARK: - Instagram & Reminders
    func cleanInstagram(_ input: String) -> String {
        var clean = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if clean.isEmpty { return "" }

        let prefixes = [
            "https://www.instagram.com/",
            "http://www.instagram.com/",
            "https://instagram.com/",
            "http://instagram.com/",
            "https://instagr.am/",
            "http://instagr.am/",
            "www.instagram.com/",
            "instagram.com/",
            "instagr.am/"
        ]
        for prefix in prefixes {
            if clean.lowercased().hasPrefix(prefix) {
                clean = String(clean.dropFirst(prefix.count))
                break
            }
        }
        if let qIdx = clean.firstIndex(of: "?") {
            clean = String(clean[..<qIdx])
        }
        if let hIdx = clean.firstIndex(of: "#") {
            clean = String(clean[..<hIdx])
        }
        clean = clean.replacingOccurrences(of: "@", with: "")
        if let sIdx = clean.firstIndex(of: "/") {
            clean = String(clean[..<sIdx])
        }
        return clean.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func openInstagram(username: String) {
        let cleaned = cleanInstagram(username)
        guard !cleaned.isEmpty else {
            showToast("Instagram не вказано")
            return
        }
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "._"))
        let encoded = cleaned.addingPercentEncoding(withAllowedCharacters: allowed) ?? cleaned
        if let appURL = URL(string: "instagram://user?username=\(encoded)") {
            UIApplication.shared.open(appURL, options: [:]) { success in
                if !success, let webURL = URL(string: "https://instagram.com/\(encoded)") {
                    DispatchQueue.main.async {
                        UIApplication.shared.open(webURL)
                    }
                }
            }
        } else if let webURL = URL(string: "https://instagram.com/\(encoded)") {
            UIApplication.shared.open(webURL)
        }
    }

    func formattedReminder(for appointment: Appointment) -> String {
        let clientName = client(for: appointment.clientId)?.name ?? "красуне"
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "uk_UA")
        dateFormatter.dateFormat = "d MMMM"
        let timeFormatter = DateFormatter()
        timeFormatter.locale = Locale(identifier: "uk_UA")
        timeFormatter.dateFormat = "HH:mm"

        return reminderTemplate
            .replacingOccurrences(of: "{ім'я}", with: clientName)
            .replacingOccurrences(of: "{дата}", with: dateFormatter.string(from: appointment.date))
            .replacingOccurrences(of: "{час}", with: timeFormatter.string(from: appointment.date))
            .replacingOccurrences(of: "{послуга}", with: appointment.service)
            .replacingOccurrences(of: "{ціна}", with: appointment.price.uahString)
            .replacingOccurrences(of: "{адреса}", with: masterAddress.isEmpty ? masterName : masterAddress)
    }

    func copyReminderText(for appointment: Appointment) {
        UIPasteboard.general.string = formattedReminder(for: appointment)
        showToast("Текст нагадування скопійовано")
    }

    func copyReminderAndOpenInstagram(for appointment: Appointment) {
        let text = formattedReminder(for: appointment)
        UIPasteboard.general.string = text
        if let insta = client(for: appointment.clientId)?.instagram, !insta.isEmpty {
            showToast("Текст скопійовано — відкриваю Insta")
            openInstagram(username: insta)
        } else {
            showToast("Нагадування скопійовано в буфер")
        }
    }

    func copyReminderAndOpenViber(for appointment: Appointment) {
        UIPasteboard.general.string = formattedReminder(for: appointment)
        if let phone = client(for: appointment.clientId)?.phone, !normalizePhone(phone).isEmpty {
            showToast("Текст скопійовано — відкриваю Viber")
            openViber(phone: phone)
        } else {
            showToast("Телефон не вказано — текст скопійовано")
        }
    }

    func openViber(phone: String) {
        let digits = normalizePhone(phone)
        guard !digits.isEmpty else {
            showToast("Номер телефону не вказано")
            return
        }
        let formatted = digits.hasPrefix("380") ? "+\(digits)" : (digits.hasPrefix("0") ? "+38\(digits)" : "+\(digits)")
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "+"))
        let encoded = formatted.addingPercentEncoding(withAllowedCharacters: allowed) ?? formatted
        guard let url = URL(string: "viber://chat?number=\(encoded)") else { return }
        UIApplication.shared.open(url, options: [:]) { [weak self] success in
            if !success {
                self?.showToast("Viber не встановлено на iPhone")
            }
        }
    }

    func openSMS(for appointment: Appointment) {
        guard let phone = client(for: appointment.clientId)?.phone else {
            showToast("Номер телефону не вказано")
            return
        }
        let digits = phone.filter { $0.isNumber || $0 == "+" }
        guard !digits.isEmpty else {
            showToast("Номер телефону не вказано")
            return
        }
        let body = formattedReminder(for: appointment)
        UIPasteboard.general.string = body
        let allowed = CharacterSet.urlQueryAllowed.subtracting(CharacterSet(charactersIn: "&+=#"))
        let encodedBody = body.addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
        if let url = URL(string: "sms:\(digits)&body=\(encodedBody)") {
            UIApplication.shared.open(url, options: [:]) { [weak self] success in
                if !success {
                    self?.showToast("SMS недоступні — текст скопійовано")
                }
            }
        } else if let fallback = URL(string: "sms:\(digits)") {
            UIApplication.shared.open(fallback)
        }
    }

    func callClient(phone: String) {
        let digits = phone.filter { $0.isNumber || $0 == "+" }
        guard !digits.isEmpty, let url = URL(string: "tel://\(digits)") else { return }
        UIApplication.shared.open(url)
    }

    // MARK: - Backup JSON
    func exportBackupJSON() -> Data? {
        let backup = NaillyBackup(
            clients: clients,
            appointments: appointments,
            expenses: expenses,
            services: services,
            shoppingList: shoppingList,
            masterName: masterName,
            masterAddress: masterAddress,
            masterInstagram: masterInstagram,
            reminderTemplate: reminderTemplate,
            enableSound: enableSound,
            reminderMinutes: reminderMinutes
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try? encoder.encode(backup)
    }

    func importBackupJSON(_ data: Data) -> Result<Int, Error> {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            let backup = try decoder.decode(NaillyBackup.self, from: data)
            clients = backup.clients
            appointments = backup.appointments
            expenses = backup.expenses
            services = backup.services
            shoppingList = backup.shoppingList
            masterName = backup.masterName
            masterAddress = backup.masterAddress
            masterInstagram = cleanInstagram(backup.masterInstagram)
            reminderTemplate = backup.reminderTemplate
            enableSound = backup.enableSound
            reminderMinutes = backup.reminderMinutes
            showToast("Відновлено клієнтів: \(backup.clients.count)")
            return .success(backup.clients.count)
        } catch {
            return .failure(error)
        }
    }

    // MARK: - Demo Data
    func resetToDemoData() {
        let c1 = Client(name: "Олена Коваль", phone: "+380501234567", instagram: "olena_k", note: "Любить нюд і квадрат", birthday: Date())
        let c2 = Client(name: "Марія Петренко", phone: "+380671234567", instagram: "mari_p", note: "Нарощування")
        let c3 = Client(name: "Анастасія", phone: "", instagram: "nast.siia.12", note: "Укріплення гелем", isWaiting: true)
        self.clients = [c1, c2, c3]
        self.services = [
            Service(name: "Укріплення гелем", price: 800, durationMinutes: 90),
            Service(name: "Нарощування нігтів", price: 1000, durationMinutes: 120),
            Service(name: "Педикюр + покриття", price: 800, durationMinutes: 90),
            Service(name: "Манікюр + педикюр", price: 1600, durationMinutes: 150)
        ]
        self.appointments = [
            Appointment(clientId: c1.id, date: Date(), service: "Укріплення гелем", durationMinutes: 90, price: 800, isPaid: true, status: .completed, paymentMethod: .card),
            Appointment(clientId: c2.id, date: Calendar.current.date(byAdding: .hour, value: 2, to: Date()) ?? Date(), service: "Нарощування нігтів", durationMinutes: 120, price: 1000, isPaid: false, status: .scheduled, paymentMethod: .cash)
        ]
        self.expenses = [
            Expense(title: "База та пилки", amount: 450, date: Date())
        ]
        self.shoppingList = [
            ShoppingItem(title: "Молочна база 15 мл", isChecked: false),
            ShoppingItem(title: "Одноразові пилки 180/240", isChecked: false),
            ShoppingItem(title: "Крафт-пакети для стерилізації", isChecked: true)
        ]
        rescheduleAllNotifications()
        showToast("Демо-дані завантажено")
    }
}
