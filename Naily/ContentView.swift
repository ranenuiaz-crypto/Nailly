import SwiftUI
import UserNotifications

// MARK: - Themes
enum NaillyThemeType: String, CaseIterable, Codable, Identifiable {
    case pinkGold = "Рожево-золота"
    case nude = "Пудра / Нюд"
    case lavender = "Лаванда"
    case darkLux = "Графіт і золото"
    var id: String { rawValue }

    var primary: Color {
        switch self {
        case .pinkGold: return Color(red: 0.89, green: 0.45, blue: 0.62)
        case .nude: return Color(red: 0.76, green: 0.57, blue: 0.49)
        case .lavender: return Color(red: 0.58, green: 0.46, blue: 0.82)
        case .darkLux: return Color(red: 0.20, green: 0.20, blue: 0.22)
        }
    }

    var accent: Color {
        switch self {
        case .pinkGold, .darkLux: return Color(red: 0.83, green: 0.69, blue: 0.35)
        case .nude: return Color(red: 0.62, green: 0.43, blue: 0.35)
        case .lavender: return Color(red: 0.82, green: 0.62, blue: 0.35)
        }
    }

    var bg: C    var bg: C    var bg: C    var bg:ca    var bgld: return Color(red: 0.99, green: 0.96, blue: 0.97)
        case .nude: return Color(red: 0.98, green: 0.96, blue: 0.94)
        case .lavender: return Color(red: 0.97, green: 0.96, blue: 0.99)
        case .darkLux: return Color(red: 0.95, green: 0.95, blue: 0.96)
        }
    }
}

// MARK: - Models
struct Client: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var phone: String
    var instagram: String
    var note: String
    var birthday: String = "" // формат "ДД.ММ"
    var lastVisit: Date?
}

struct Appointment: Identifiable, Codable {
    var id = UUID()
    var clientName: String
    var clientPhone: String
    va    va    va    va    var price: Double
    var date: Date
    var isCompleted: Bool = false
    var isCancelled: Bool = false
}

struct WaitlistEntry: Identifiable, Codable {
    var id = UUID()
    var clientName: String
    var phone: String
    var note: String
}

struct SupplyItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isBought: Bool = false
}

// MARK: - Store (Persistence + Notifications)
class NaillyStore: ObservableObject {
    @Published var theme: NaillyThemeType = .pinkGold {
        didSet { UserDefaults.standard.set(theme.rawValue, forKey: "nailly_theme") }
    }
    @Published var appointments: [Appointment] = [] {
        didSet { save(appointments, key: "nailly_appointments") }
    }
    @Published var clients: [Client] = [] {
        didSet { save(c        didSet { save(c        didSet { save(c        dir         didSet { save(cy] = [] {
        didSet { save(waitlist, key: "nailly_waitlist") }
    }
    @Published var sup    @Published vem] = [] {
                                          ly_supplies") }
    }

    init() {
        if let savedTh        if let savedTh        ifng(forKey: "nailly_theme"),
           let parsed = NaillyThemeType(rawValue: savedTheme) {
            self.theme = parsed
        }

        self.appointments = load([Appointment].self, key: "nailly_appointments") ?? [
            Appointment(clientName: "Олена Коваль", clientPhone: "+380991112233", service: "Комбі манікюр + гель-лак", price: 650, date: Date().addingTimeInterval(3600)),
            Appointment(clientName: "Марія Ткачук", clientPhone: "+380672223344", service: "Нарощування + френч", price: 950, date: Date().addingTimeInterval(10800))
        ]
        self.clients = load([Client].sel        self.clients = load([Client].sel        self.clients = load([Client].sel        self.clients = load([Cligr        self", note: "Любить нюд і квадрат", birthday: "24.12", lastVisit: Calendar.current.date        self.clients = load([Client].sel        self.c Client(name: "Марія Ткачук", phone: "+380672223344", instagram: "mariia_nail", note: "Укріплення базою", birthday: "15.05", lastVisit: Calendar        self.clients = loday, value: -10, t        self.clients = load([Client].sel        self.clients = load([Client].selailly_waitlist") ?? [
            WaitlistEntry(clientName: "Ірина Б.", phone: "+380501234567", note: "Хоче віконце на вечір")
        ]
        self.supplies = load([SupplyItem].self, key: "nailly_supplies") ?? [
            SupplyItem(title: "База прозора 15 мл", isBought: false),
            SupplyItem(title: "Пилочки 180/240 (упаковка)", isBought: false),
            SupplyItem(title: "Топ без липкого шару", isBought: true)
        ]

        requestNotificationPermission()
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
    }

    func requestNotificationPermissi    func requestNotificationPermissi    func requestNotificationPermissi    func requestNotificationPermissi    func requestNot  func scheduleReminder(for appointment: Appointment) {
        let content = UNMutableNotificationContent()
        content.title = "Nailly: Запис через 15 хв"        content.title = "Nailly: Запис через 15 хв"        content.title = "Nantm        content.title = "Nailly: Запис через 15 хв"        content.title me       .add        content.title = "Nailly: За�        if triggerDate > Date() {
            let comps = Calendar.cur            let comps = Calendar.cur            let come]            let comps = Calendar.cur            let comar        ti    igg            let comps = Calendar.cur            let comps = Calendar.otificationRequest(identifier: appointment.id.uuidString, content: c            let comps = Calendar.cur            let comps = Calendar.cur            let co    }
    }

    // Analytics
    var activeAppointments: [Appointment] {
        appointments.filter { !$0.isCancelled }
    }
    var todayIncome: Double {
        activeAppointments.filter { Calendar.current.isDateInToday($0.date) }.reduce(0) { $0         activeAppointmevar monthIncome: Double {
                                                                                                                                                                                                                                                                                                                                       {
                                                                                                                                                                                                                                                                                                                                                                                                               turn clients.filter { $0.b                                          Ro                                              bject private var store = NaillyStore()

    var body: some View {
        TabView {
            AppointmentsView(store: store)
                .tabItem { Label("Записи", systemImage: "calendar") }

            ClientsView(store: store)
                .tabItem { Label("Клієнти", systemImage: "person.2.fill") }

            IncomeView(store: store)
                .tabItem { Label("Дохід", systemImage: "chart.bar.fill") }

            SuppliesSettingsView(store: store)
                .tabItem { Label("Закупки", systemImage: "bag.fill") }
        }
        .accentColor(store.theme.primary)
    }
}

// MARK: - 1. Appointments Tab
struct AppointmentsView: View {
    @ObservedObject var store: NaillyStore
    @State private var showAdd = false
    @State private var showWaitlist = false

    private var sorted: [Appointment] {
        store.activeAppointments.sorted { $0.date < $1.date }
    }

    var body: some View {
        NavigationView {
            ZStack {
                store.theme.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 14) {
                        // Top Summary Card
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Сьогодні")
                                    .font(.caption).foregroundColor(.secondary)
                                Text("\(Int(store.todayIncome)) ₴")
                                    .font(.title2.bold()).foregroundColor(store.theme.accent)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Активних записів")
                                    .font(.caption).foregroundColor(.secondary)
                                Text("\(store.activeAppointments.count)")
                                    .font(.title2.bold())
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(18)
                        .shadow(color: store.theme.primary.opacity(0.1), radius: 8, y: 3)

                        // Quick Birthday Alert
                        if !store.birthdayClients.isEmpty {
                            HStack {
                                Image(systemName: "gift.fill").foregroundColor(store.theme.primary)
                                Text("День народження сьогодні: \(store.birthdayClients.map(\.name).joined(separator: ", "))")
                                    .font(.caption.bold())
                                Spacer()
                            }
                            .padding(12)
                            .background(store.theme.pr                            .background(store.theme.pr                                     }

                        // Waitlist Banner
                        B                        rue } label: {
                            HStack {
                                Image(systemName: "clock.badge.exclamationmark")
                                Text("Лист очікування (\(store.waitlist.                                Text("Лис� .f                                Text("Лист очіку�pacer()
                                                                                                                                                                                                                                                                                                            .cornerRadius(14)
                        }

                        // Appointment List
                        ForEach(sorted) { item in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 12) {
                                    Button {
                                        if let idx = store.appointments.firstIndex(where: { $0.id == item.id }) {
                                                                                                                                 }
                                    } label: {
                                        Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                                            .font(.title2)
                                            .foregroundColor(item.isCompleted ? .green : store.theme.primary)
                                    }

                                    VStack(alignment: .leading, spacing: 4) {
                                        Tex                                                                   Te.h                                        Tex                                               Tex                                 Text(item.service)
                                            .font(.subheadline).foreground                                            .font(.subheadline).foreground                                                 Text(item.date, style: .date)
                                            Text("•")
                                                                                 fo                                                                                 fo                                                                                                                                                                          fo                         Te                                                                     .font(.subheadline.bold())
                                        .foregroundColor(store.theme.accent)
                                }

                                // Quick Actions Row
                                HStack(spacing: 14) {
                                    if !item.clientPhone.isEmpty, let viberUrl = URL(string: "viber://chat?number=\(item.clientPhone.filter { $0.isNumber })") {
                                        Link(destination: viberUrl) {
                                            Label("Нагадати у Viber", systemImage: "message.fill")
                                                .font(.caption).foregroundColor(.purple)
                                        }
                                    }
                                    Spacer()
                                    Button(role: .destructive) {
                                        store.appointments.removeAll { $0.id == item.id }
                                    } label: {
                                        Label("Видалити", systemImage: "trash")
                                            .font(.caption).foregroundColor(.red.opacity(0.8))
                                    }
                                }
                                .padding(.top, 2)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.04), radius: 5, y: 2)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Nailly ✨")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAdd = true } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2).foregroundColor(store.theme.primary)
                    }
                }
            }
            .sheet(isPresented: $showAdd) { AddAppointmentView(store: store) }
            .sheet(isPresented: $showWaitlist) { WaitlistSheet(store: store) }
        }
    }
}

struct AddAppointmentView: View {
    @ObservedObject var store: NaillyStore
    @Environment(\.dismiss) var dismiss

    @State private var clientName = ""
    @State private var clientPhone = ""
    @State private var service = "Комбі манікюр + гель-лак"
    @State private var price = "650"
    @State private var date = Date().addingTimeInterval(3600)

    var body: some View {
        NavigationView {
                                   Section("Клієнтка") {
                    TextField("Ім'я", text: $clientName)
                    TextField("Телефон (+380...)", text: $clientPhone).keyboardType(.phonePad)
                }
                Section("Послуга та час") {
                    TextField("Послуга", text: $service)
                    TextField("Ціна (₴)", text: $price).keyboardType(.decimalPad)
                    DatePicker("Дата і ч                    DatePicker("Дата і ч                    DatePicker(io        Новий запис")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Скасувати") { dismiss() } }
                                                    Ac                                                    Ac                           let newItem = Appointment(
                            clientName: clientName.isEmpty ? "Без імені" : clientName,
                            clientPhone: clientPhone,
                            service: s                            service: s                    ? 0,
                            date: date
                        )
                        store.appo                newItem)
                        store.scheduleReminder(fo                        store.scheduleReminder(fo             !s                        store.scheduleReminder(fo                        store.sched                            store.scheduleReminder(fo                        store.scheduleReminder(fo             !s                        store.scheduleR                               dismiss()
                    }
                    .foregroundColor(store.theme.primary)
                                                                                                                                                                              pr                                                                                             ar body: some View {
        NavigationView {
            List {
                Section("Додати у лист очікування") {
                    TextField("Ім'я", text: $name)
                    TextField("Телефон", text: $phone).keyboardType(.phonePad)
                    TextField("Коментар (коли зручно)", text: $note)
                    Button("Додати") {
                        guard !name.isEmpty else { return }
                        store.waitlist.append(WaitlistEntry(clientName: name, phone: phone, note: note))
                        name = ""; phone = ""; note = ""
                    }
                    .foregroundColor(store.theme.primary)
                }
                Section("Чекають віконця") {
                    ForEach(store.waitlist) { entry in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.clientName).font(.headline)
                            if !entry.note.isEmpty { Text(entry.note).font(.caption).foregroundColor(.secondary) }
                            if !entry.phone.isEmpty, let url = URL(string: "tel:\(entry.phone.filter { $0.isNumber || $0 == "+" })") {
                                Link("Подзвонити: \(entry.phone)", destination: url).font(.caption)
                            }
                        }
                    }
                    .onDelete { store.waitlist.remove(atOffsets: $0) }
                }
            }
            .navigationTitle("Лист очікування")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Готово") { dismiss() } } }
        }
    }
}

// MARK: - 2. Clients Tab
struct ClientsView: View {
    @ObservedObject var store: NaillyStore
    @State private var showAdd = false

    var body: some View {
        NavigationView {
            List {
                if !store.correctionClients.isEmpty {
                    Section("На корекцію (21–35 днів)") {
                        ForEach(store.correctionClients) { client in
                            ClientRow(client: client, theme: store.theme, badge: "Час на корекцію")
                        }
                    }
                }
                Section("Усі клієнти (\(store.clients.count))") {
                    ForEach(store.clients) { client in
                        ClientRow(client: client, theme: store.theme, badge: nil)
                    }
                    .onDelete { store.clients.remove(atOffsets: $0) }
                }
            }
            .navigationTitle("Клієнти")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAdd = true } label: {
                        Image(systemName: "plus.circle.fill").font(.title2).foregroundColor(store.theme.primary)
                    }
                }
            }
            .sheet(isPresented: $showAdd) { AddClientView(store: store) }
        }
    }
}

struct ClientRow: View {
    let client: Client
    let theme: NaillyThemeType
    let badge: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(client.name).font(.headline)
                if let badge = badge {
                    Text(badge)
                        .font(.caption2.bold())
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(theme.primary.opacity(0.15))
                        .foregroundColor(theme.primary)
                        .cornerRadius(6)
                }
            }
            if !client.note.isEmpty { Text(client.note).font(.caption).foregroundColor(.secondary) }
            HStack(spacing: 14) {
                if !client.phone.isEmpty, let url = URL(string: "tel:\(client.phone.filter { $0.isNumber || $0 == "+" })") {
                    Link(destination: url) { Label("Дзвінок", systemImage: "phone.fill").font(.caption) }
                }
                if !client.phone.isEmpty, let viberUrl = URL(string: "viber://chat?number=\(client.phone.filter { $0.isNumber })") {
                    Link(destination: viberUrl) { Label("Viber", systemImage: "message.fill").font(.caption).foregroundColor(.purple) }
                }
                if !client.phone.isEmpty, let smsUrl = URL(string: "sms:\(client.phone.filter { $0.isNumber || $0 == "+" })") {
                    Link(destination: smsUrl) { Label("SMS", systemImage: "envelope.fill").font(.caption).foregroundColor(.green) }
                }
                if !client.instagram.isEmpty, let igUrl = URL(string: "https://instagram.com/\(client.instagram.replacingOccurrences(of: "@", with: ""))") {
                    Link(destination: igUrl) { Label("IG", systemImage: "camera.fill").font(.caption).foregroundColor(theme.primary) }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddClientView: View {
    @ObservedObject var store: NaillyStore
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var phone = ""
    @State private var instagram = ""
    @State private var note = ""
    @State private var birthday = ""

    var body: some View {
        NavigationView {
            For                    TextField("Ім'я", text: $name)
                TextField("Телефон", text: $phone).keyboardType(.phonePad)
                TextField("Instagram (без @)", text: $instagram)
                TextField("День народження (напр. 24.12)", text: $birthday)
                TextField("Нотатка (форма, колір, база)", text: $note)
            }
            .navigationTitle("Нова клієнтка")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Скасувати") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") {
                        store.clients.append(Client(name: name.isEmpty ? "Клієнтка" : name, phone: phone, instagram: instagram, note: note, birthday: birthday, lastVisit: Date()))
                        dismiss()
                    }
                    .foregroundColor(store.theme.primary)
                }
            }
        }
    }
}

// MARK: - 3. Income T// MARK: - 3. Income T// MARK: - 3. Income T// MARK: - 3. Income T// MARK: - 3.r b// MARK: - 3. Income T// MARK: - 3. Income T// MARK: - 3. Income               store.theme.bg.ignoresSafeArea()
                VStack(spacing: 16) {
                    StatCard(title: "Дохід за сьогодні", amount: store.todayIncome, color: store.theme.primary)
                    StatCard(title: "Дохід за поточний місяць", amount: store.monthIncome, color: store.theme.accent)
                    StatCard(title: "Уже отримано (виконані)", amount: store.completedIncome, color: .green)
                    Spa                    Spa                    Spa                    Spa                    Spa                    Spa                    Spa                    Spa                    Spa  t:                    Spa           var body: some View {
        HStack {
            Text(title).font(.headline)
            Spacer()
            Text("\(In (amount)) ₴").font(.title2.bold()).foregroundColor(color)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.04), radius: 5, y: 2)
    }
}

// MARK: - 4. Supplies & Theme Settings Tab
struct SuppliesSettingsView: View {
    @ObservedObject var store: NaillyStore
    @State private var newItem = ""

    var body: some View {
        NavigationView {
            List {
                Section("Тема оформлення") {
                    Picker("Кольорова тема", selection: $store.theme) {
                        ForEach(NaillyThemeType.allCases) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }
                }
                Section("Список розхідників") {
                    HStack {
                        TextField("Додати матеріал...",                         TextField                   дати") {
                            guard !newItem.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            store.supplies.append(SupplyItem(title: newItem))
                            newItem = ""
                        }
                        .foregroundColor(store.theme.primary)
                    }
                    ForEach($store.supplies) { $item in
                          tack {
                            Image(systemName: item.isBought ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(item.isBought ? .green : store.theme.primary)
                            Text(item.title).strikethrough(item.isBought)
                        }
                        .onTapGesture { item.isBought.toggle() }
                    }
                    .onDelete { store.supplies.remove(atOf                    .onDele  }
            }
            .navigationTitle("Закупки")
        }
    }
}
