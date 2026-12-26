import SwiftUI

struct AppointmentsView: View {
    @ObservedObject var store: NaillyStore
    @Binding var showAddSheet: Bool

    @State private var selectedDate: Date = Date()
    @State private var statusFilter: String = "Всі"
    @State private var showDatePicker = false
    @State private var editingAppointment: Appointment? = nil

    private let filters = ["Всі", "Заплановані", "Виконані", "Скасовані"]
    private let ukLocale = Locale(identifier: "uk_UA")

    private var weekDays: [Date] {
        var cal = Calendar.current
        cal.firstWeekday = 2 // Monday
        let start = cal.dateInterval(of: .weekOfYear, for: selectedDate)?.start ?? selectedDate
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
    }

    private var dayAppointments: [Appointment] {
        let cal = Calendar.current
        let forDay = store.appointments.filter { cal.isDate($0.date, inSameDayAs: selectedDate) }
        let filtered: [Appointment]
        switch statusFilter {
        case "Заплановані":
            filtered = forDay.filter { $0.status == .scheduled }
        case "Виконані":
            filtered = forDay.filter { $0.status == .completed || $0.isPaid }
        case "Скасовані":
            filtered = forDay.filter { $0.status == .cancelled }
        default:
            filtered = forDay
        }
        return filtered.sorted { $0.date < $1.date }
    }

    private var dayTotal: Double {
        let cal = Calendar.current
        return store.appointments
            .filter { cal.isDate($0.date, inSameDayAs: selectedDate) && $0.status != .cancelled }
            .reduce(0) { $0 + $1.price }
    }

    private var dayPaidTotal: Double {
        let cal = Calendar.current
        return store.appointments
            .filter { cal.isDate($0.date, inSameDayAs: selectedDate) && ($0.status == .completed || $0.isPaid) }
            .reduce(0) { $0 + $1.price }
    }

    private var monthYearTitle: String {
        let df = DateFormatter()
        df.locale = ukLocale
        df.dateFormat = "LLLL yyyy"
        return df.string(from: selectedDate).capitalized + " р."
    }

    private var selectedDateTitle: String {
        let cal = Calendar.current
        let df = DateFormatter()
        df.locale = ukLocale
        df.dateFormat = "EE, d MMMM"
        let formatted = df.string(from: selectedDate).capitalized
        return cal.isDateInToday(selectedDate) ? "Сьогодні, \(formatted)" : formatted
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                // Weekly calendar card
                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        Button {
                            selectedDate = Calendar.current.date(byAdding: .day, value: -7, to: selectedDate) ?? selectedDate
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.appTextSecondary)
                                .padding(6)
                        }

                        Text(monthYearTitle)
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.appTextPrimary)

                        Button {
                            selectedDate = Calendar.current.date(byAdding: .day, value: 7, to: selectedDate) ?? selectedDate
                        } label: {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.appTextSecondary)
                                .padding(6)
                        }

                        Spacer()

                        Button("Сьогодні") {
                            selectedDate = Date()
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appAccentGold)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.appAccentGoldSoft))
                        .overlay(Capsule().stroke(Color.appAccentGold.opacity(0.6), lineWidth: 1))

                        Button {
                            showDatePicker = true
                        } label: {
                            Image(systemName: "calendar")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.appTextSecondary)
                                .frame(width: 32, height: 32)
                                .background(RoundedRectangle(cornerRadius: 10).fill(Color.appBackground))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.cardBorder, lineWidth: 1))
                        }
                    }

                    HStack(spacing: 4) {
                        ForEach(weekDays, id: \.self) { day in
                            let isSelected = Calendar.current.isDate(day, inSameDayAs: selectedDate)
                            let hasApps = store.appointments.contains {
                                Calendar.current.isDate($0.date, inSameDayAs: day) && $0.status != .cancelled
                            }
                            let dayShort = weekdayShort(for: day)
                            let dayNum = Calendar.current.component(.day, from: day)

                            Button {
                                selectedDate = day
                            } label: {
                                VStack(spacing: 4) {
                                    Text(dayShort)
                                        .font(.caption2)
                                        .foregroundColor(isSelected ? .white.opacity(0.9) : .appTextSecondary)
                                    Text("\(dayNum)")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundColor(isSelected ? .white : .appTextPrimary)
                                    Circle()
                                        .fill(hasApps ? (isSelected ? Color.white : Color.appAccentGold) : Color.clear)
                                        .frame(width: 5, height: 5)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(isSelected ? Color.appAccentPink : Color.clear)
                                )
                            }
                        }
                    }
                }
                .padding(14)
                .appCard()
                .padding(.horizontal, 16)

                // Daily summary gold card
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(selectedDateTitle)
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.appTextPrimary)
                        let activeCount = store.appointments.filter {
                            Calendar.current.isDate($0.date, inSameDayAs: selectedDate) && $0.status != .cancelled
                        }.count
                        Text("\(activeCount) записів")
                            .font(.caption)
                            .foregroundColor(.appTextSecondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 3) {
                        Text(dayTotal.uahString)
                            .font(.title3.weight(.bold))
                            .foregroundColor(.appTextPrimary)
                        Text(dayPaidTotal > 0 ? "Оплачено: \(dayPaidTotal.uahString)" : "Ще без оплат")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(dayPaidTotal > 0 ? .appGreen : .appGreen.opacity(0.85))
                    }
                }
                .padding(14)
                .appCard(isGold: true, cornerRadius: 18)
                .padding(.horizontal, 16)

                // Birthday banner
                if !store.todayBirthdayClients.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "gift.fill")
                            .foregroundColor(.appAccentPink)
                        Text("День народження сьогодні: " + store.todayBirthdayClients.map { $0.name }.joined(separator: ", "))
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.appTextPrimary)
                        Spacer()
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.appAccentPinkSoft))
                    .padding(.horizontal, 16)
                }

                // Filter pills
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(filters, id: \.self) { filter in
                            let active = statusFilter == filter
                            Button {
                                statusFilter = filter
                            } label: {
                                Text(filter)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(active ? .white : .appTextPrimary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Capsule().fill(active ? Color.appAccentPink : Color.white))
                                    .overlay(Capsule().stroke(active ? Color.clear : Color.cardBorder, lineWidth: 1))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }

                // Appointments list or empty state
                if dayAppointments.isEmpty {
                    VStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.appAccentPinkSoft)
                                .frame(width: 56, height: 56)
                            Image(systemName: "calendar.badge.plus")
                                .font(.system(size: 24))
                                .foregroundColor(.appAccentPink)
                        }
                        Text("На цей день немає записів")
                            .font(.headline)
                            .foregroundColor(.appTextPrimary)
                        Text("Натисніть кнопку «+ Запис», щоб додати віконце.")
                            .font(.caption)
                            .foregroundColor(.appTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .padding(.horizontal, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.white)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                            .foregroundColor(Color.appAccentPink.opacity(0.35))
                    )
                    .padding(.horizontal, 16)
                } else {
                    VStack(spacing: 12) {
                        ForEach(dayAppointments) { app in
                            AppointmentCardView(store: store, appointment: app) {
                                editingAppointment = app
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.vertical, 14)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .sheet(isPresented: $showDatePicker) {
            NavigationView {
                DatePicker("Оберіть дату", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .accentColor(.appAccentPink)
                    .padding()
                    .navigationTitle("Вибір дати")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Готово") { showDatePicker = false }
                                .foregroundColor(.appAccentPink)
                        }
                    }
            }
            .preferredColorScheme(.light)
        }
        .sheet(item: $editingAppointment) { app in
            AddAppointmentSheet(store: store, defaultDate: app.date, existing: app)
        }
    }

    private func weekdayShort(for date: Date) -> String {
        let df = DateFormatter()
        df.locale = ukLocale
        df.dateFormat = "EE"
        return df.string(from: date).capitalized.replacingOccurrences(of: ".", with: "")
    }
}

struct AppointmentCardView: View {
    @ObservedObject var store: NaillyStore
    let appointment: Appointment
    var onEdit: () -> Void = {}

    private var timeString: String {
        let df = DateFormatter()
        df.dateFormat = "HH:mm"
        return df.string(from: appointment.date)
    }

    private var clientName: String {
        store.client(for: appointment.clientId)?.name ?? "Гість"
    }

    private var statusColor: Color {
        switch appointment.status {
        case .completed: return .appGreen
        case .cancelled: return .red
        case .scheduled: return .appAccentGold
        }
    }

    private var trimmedNote: String {
        appointment.note.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(timeString)
                            .font(.caption.weight(.bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(appointment.status == .completed ? Color.appGreen : Color.appAccentPink))

                        Text(appointment.status.singleTitle)
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(statusColor)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(statusColor.opacity(0.12)))
                    }

                    Text(clientName)
                        .font(.headline)
                        .foregroundColor(.appTextPrimary)

                    Text("\(appointment.service) • \(appointment.durationMinutes) хв")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)

                    if !trimmedNote.isEmpty {
                        HStack(alignment: .top, spacing: 5) {
                            Image(systemName: "note.text")
                                .font(.caption2)
                                .foregroundColor(.appAccentGold)
                                .padding(.top, 2)
                            Text(trimmedNote)
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.top, 2)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(appointment.price.uahString)
                        .font(.headline.weight(.bold))
                        .foregroundColor(appointment.status == .completed ? .appGreen : .appTextPrimary)
                    if appointment.isPaid {
                        Label(appointment.paymentMethod.title, systemImage: appointment.paymentMethod.icon)
                            .font(.caption2)
                            .foregroundColor(.appTextSecondary)
                    }
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                onEdit()
            }

            Divider().background(Color.cardBorder)

            HStack(spacing: 8) {
                if appointment.status == .scheduled {
                    Menu {
                        Button {
                            store.completeAppointment(appointment, paymentMethod: .cash)
                        } label: {
                            Label("Оплачено (Готівка)", systemImage: "banknote")
                        }
                        Button {
                            store.completeAppointment(appointment, paymentMethod: .card)
                        } label: {
                            Label("Оплачено (Картка)", systemImage: "creditcard")
                        }
                        Button(role: .destructive) {
                            store.cancelAppointment(appointment)
                        } label: {
                            Label("Скасувати запис", systemImage: "xmark.circle")
                        }
                    } label: {
                        Label("Закрити", systemImage: "checkmark.circle.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color.appGreen))
                    }
                }

                Button {
                    store.copyReminderAndOpenInstagram(for: appointment)
                } label: {
                    Label("Insta", systemImage: "camera")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appAccentPink)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Color.appAccentPinkSoft))
                }

                Spacer()

                Button {
                    onEdit()
                } label: {
                    Image(systemName: "pencil")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                        .padding(7)
                }

                Button(role: .destructive) {
                    store.deleteAppointment(appointment)
                } label: {
                    Image(systemName: "trash")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                        .padding(7)
                }
            }
        }
        .padding(14)
        .appCard()
    }
}

struct AddAppointmentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: NaillyStore
    var defaultDate: Date
    let existing: Appointment?

    @State private var selectedClientId: UUID?
    @State private var quickClientName: String = ""
    @State private var quickClientInsta: String = ""
    @State private var selectedServiceId: UUID? = nil
    @State private var serviceName: String = ""
    @State private var priceText: String = "800"
    @State private var durationMinutes: Int = 90
    @State private var date: Date = Date()
    @State private var paymentMethod: PaymentMethod = .cash
    @State private var note: String = ""

    private static func priceInputString(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(value))
        }
        return String(value)
    }

    init(store: NaillyStore, defaultDate: Date, existing: Appointment? = nil) {
        self.store = store
        self.defaultDate = defaultDate
        self.existing = existing

        if let existing = existing {
            _date = State(initialValue: existing.date)
            _selectedClientId = State(initialValue: store.clients.contains(where: { $0.id == existing.clientId }) ? existing.clientId : nil)
            _priceText = State(initialValue: Self.priceInputString(existing.price))
            _durationMinutes = State(initialValue: existing.durationMinutes)
            _paymentMethod = State(initialValue: existing.paymentMethod)
            _note = State(initialValue: existing.note)

            let normalizedService = existing.service.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if let matched = store.services.first(where: {
                $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == normalizedService
            }) {
                _selectedServiceId = State(initialValue: matched.id)
                _serviceName = State(initialValue: matched.name)
            } else {
                _selectedServiceId = State(initialValue: nil)
                _serviceName = State(initialValue: existing.service)
            }
        } else {
            _date = State(initialValue: defaultDate)
            _selectedClientId = State(initialValue: store.clients.first?.id)
            if let firstService = store.services.first {
                _selectedServiceId = State(initialValue: firstService.id)
                _serviceName = State(initialValue: firstService.name)
                _priceText = State(initialValue: Self.priceInputString(firstService.price))
                _durationMinutes = State(initialValue: firstService.durationMinutes)
            } else {
                _selectedServiceId = State(initialValue: nil)
                _serviceName = State(initialValue: "")
            }
        }
    }

    var body: some View {
        NavigationView {
            Form {
                Section("Клієнтка") {
                    if !store.clients.isEmpty {
                        Picker("Оберіть з бази", selection: $selectedClientId) {
                            Text("— Нова клієнтка —").tag(UUID?.none)
                            ForEach(store.clients.sorted { $0.name < $1.name }) { c in
                                Text(c.name).tag(UUID?.some(c.id))
                            }
                        }
                    }

                    if selectedClientId == nil || store.clients.isEmpty {
                        TextField("Ім'я нової клієнтки", text: $quickClientName)
                        HStack {
                            TextField("@instagram (необов'язково)", text: $quickClientInsta)
                            Button("Вставити") {
                                if let pasted = UIPasteboard.general.string {
                                    quickClientInsta = store.cleanInstagram(pasted)
                                }
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.appAccentPink)
                        }
                    }
                }

                Section("Послуга") {
                    Picker("Послуга", selection: $selectedServiceId) {
                        ForEach(store.services) { srv in
                            Text("\(srv.name) • \(srv.price.uahString) • \(srv.durationMinutes) хв")
                                .tag(UUID?.some(srv.id))
                        }
                        Text("Своя послуга")
                            .tag(UUID?.none)
                    }
                    .pickerStyle(.menu)
                    .tint(.appAccentPink)
                    .onChange(of: selectedServiceId) { newId in
                        if let id = newId, let srv = store.services.first(where: { $0.id == id }) {
                            serviceName = srv.name
                            priceText = Self.priceInputString(srv.price)
                            durationMinutes = srv.durationMinutes
                        } else if store.services.contains(where: {
                            $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ==
                                serviceName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                        }) {
                            serviceName = ""
                        }
                    }

                    if selectedServiceId == nil {
                        TextField("Введіть назву послуги", text: $serviceName)
                    }

                    HStack {
                        Text("Ціна (₴)")
                            .foregroundColor(.appTextSecondary)
                        Spacer()
                        TextField("0", text: $priceText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    Stepper("Тривалість: \(durationMinutes) хв", value: $durationMinutes, in: 15...360, step: 15)
                }

                Section("Дата та оплата") {
                    DatePicker("Дата і час", selection: $date)
                    Picker("Спосіб оплати", selection: $paymentMethod) {
                        ForEach(PaymentMethod.allCases) { m in
                            Text(m.title).tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Нотатки") {
                    TextField("Нотатки (форма, дизайн, побажання)", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                }

                if let existing = existing {
                    Section {
                        Button("Видалити запис", role: .destructive) {
                            store.deleteAppointment(existing)
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(existing == nil ? "Новий запис" : "Редагувати запис")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") { save() }
                        .bold()
                        .foregroundColor(.appAccentPink)
                }
            }
        }
        .preferredColorScheme(.light)
    }

    private func save() {
        var clientId = selectedClientId
        if clientId == nil {
            let trimmedName = quickClientName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedName.isEmpty else { return }
            let newClient = Client(name: trimmedName, instagram: store.cleanInstagram(quickClientInsta))
            store.clients.append(newClient)
            clientId = newClient.id
        }
        guard let cid = clientId else { return }

        let finalService: String
        if let serviceId = selectedServiceId, let srv = store.services.first(where: { $0.id == serviceId }) {
            finalService = srv.name
        } else {
            let trimmedService = serviceName.trimmingCharacters(in: .whitespacesAndNewlines)
            finalService = trimmedService.isEmpty ? "Своя послуга" : trimmedService
        }

        let price = Double(priceText.replacingOccurrences(of: ",", with: ".")) ?? 0
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)

        if let existing = existing {
            store.updateAppointment(Appointment(
                id: existing.id,
                clientId: cid,
                date: date,
                service: finalService,
                durationMinutes: durationMinutes,
                price: price,
                isPaid: existing.isPaid,
                status: existing.status,
                paymentMethod: paymentMethod,
                note: trimmedNote
            ))
        } else {
            store.addAppointment(Appointment(
                clientId: cid,
                date: date,
                service: finalService,
                durationMinutes: durationMinutes,
                price: price,
                isPaid: false,
                status: .scheduled,
                paymentMethod: paymentMethod,
                note: trimmedNote
            ))
        }
        dismiss()
    }
}
