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
                        .foregroundColor(.appAccentGoldText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.appAccentGoldSoft))
                        .overlay(Capsule().stroke(Color.appAccentGold.opacity(0.85), lineWidth: 1.2))
                .shadow(color: ThemeManager.shared.current == .burgundy ? Color.appAccentGold.opacity(0.25) : .clear, radius: 6, x: 0, y: 0)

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
                                store.selectedDate = day
                            } label: {
                                VStack(spacing: 4) {
                                    Text(dayShort)
                                        .font(.caption2)
                                        .foregroundColor(isSelected ? .white.opacity(0.9) : .appTextSecondary)
                                    Text("\(dayNum)")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundColor(isSelected ? .white : Color.appTextPrimary)
                                    Circle()
                                        .fill(hasApps ? (isSelected ? Color.appCardSurface : Color.appAccentGold) : Color.clear)
                                        .frame(width: 5, height: 5)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(
                                            isSelected
                                                ? (ThemeManager.shared.current == .burgundy
                                                   ? AnyShapeStyle(LinearGradient(
                                                       colors: [
                                                           Color(red: 214/255, green: 102/255, blue: 134/255),
                                                           Color(red: 178/255, green: 72/255, blue: 106/255)
                                                       ],
                                                       startPoint: .topLeading,
                                                       endPoint: .bottomTrailing
                                                   ))
                                                   : AnyShapeStyle(Color.appAccentPink))
                                                : AnyShapeStyle(Color.clear)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(
                                                    (isSelected && ThemeManager.shared.current == .burgundy) ? Color.appAccentGold.opacity(0.85) : Color.clear,
                                                    lineWidth: 1.2
                                                )
                                        )
                                        .shadow(
                                            color: (isSelected && ThemeManager.shared.current == .burgundy)
                                                ? Color(red: 216/255, green: 104/255, blue: 137/255).opacity(0.55)
                                                : .clear,
                                            radius: 9, x: 0, y: 0
                                        )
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
                            .foregroundColor(dayPaidTotal > 0 ? .appGreenText : .appGreenText.opacity(0.85))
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
                                    .foregroundColor(active ? .white : Color.appTextPrimary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Capsule().fill(active ? Color.appAccentPink : Color.appCardSurface.opacity(0.9)))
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
                            .fill(Color.appCardSurface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                            .foregroundColor(Color.appAccentPink.opacity(0.35))
                    )
                    .padding(.horizontal, 16)
                } else {
                    let conflictingIds = getConflictingIds()
                    VStack(spacing: 12) {
                        ForEach(dayAppointments) { app in
                            AppointmentCardView(
                                store: store,
                                appointment: app,
                                isConflicting: conflictingIds.contains(app.id)
                            ) {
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
                DatePicker("Оберіть дату", selection: $selectedDate, displayedComponents: .date).onChange(of: selectedDate) { store.selectedDate = $0 }
                    .datePickerStyle(.graphical)
                    .accentColor(.appAccentPink)
                    .padding()
                    .background(Color.appBackground)
                    .navigationTitle("Вибір дати")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Готово") { showDatePicker = false }
                                .foregroundColor(.appAccentPink)
                        }
                    }
            }
            .preferredColorScheme(ThemeManager.shared.current.colorScheme)
        }
        .sheet(item: $editingAppointment) { app in
            AddAppointmentSheet(store: store, defaultDate: app.date, existing: app)
        }
    }

    private func getConflictingIds() -> Set<UUID> {
        let active = dayAppointments.filter { $0.status != .cancelled }
        var conflicting = Set<UUID>()
        for i in 0..<active.count {
            for j in i+1..<active.count {
                let a = active[i]
                let b = active[j]
                let aEnd = a.date.addingTimeInterval(TimeInterval(a.durationMinutes * 60))
                let bEnd = b.date.addingTimeInterval(TimeInterval(b.durationMinutes * 60))
                if a.date < bEnd && b.date < aEnd {
                    conflicting.insert(a.id)
                    conflicting.insert(b.id)
                }
            }
        }
        return conflicting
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
    var isConflicting: Bool = false
    var onEdit: () -> Void = {}

    private var timeRangeString: String {
        let df = DateFormatter()
        df.dateFormat = "HH:mm"
        let end = appointment.date.addingTimeInterval(TimeInterval(max(appointment.durationMinutes, 1) * 60))
        return "\(df.string(from: appointment.date)) – \(df.string(from: end))"
    }

    private var startTimeString: String {
        let df = DateFormatter()
        df.dateFormat = "HH:mm"
        return df.string(from: appointment.date)
    }

    private var client: Client? {
        store.client(for: appointment.clientId)
    }

    private var clientName: String {
        client?.name ?? "Гість"
    }

    private var hasPhone: Bool {
        guard let phone = client?.phone else { return false }
        return !store.normalizePhone(phone).isEmpty
    }

    private var statusColor: Color {
        switch appointment.status {
        case .completed: return .appGreenText
        case .cancelled: return .red
        case .scheduled: return .appAccentGoldText
        }
    }

    private var accentBarColor: Color {
        switch appointment.status {
        case .completed: return .appGreen
        case .cancelled: return Color.red.opacity(0.65)
        case .scheduled: return .appAccentGold
        }
    }

    private var timeBadgeColor: Color {
        switch appointment.status {
        case .completed: return .appGreen
        case .cancelled: return Color.appTextSecondary.opacity(0.75)
        case .scheduled: return .appAccentPink
        }
    }

    private var trimmedNote: String {
        appointment.note.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(accentBarColor)
                    .frame(width: 4)
                    .padding(.vertical, 2)

                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Text(startTimeString)
                            .font(.caption.weight(.bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3.5)
                            .background(Capsule().fill(timeBadgeColor))

                        Text(appointment.status.singleTitle)
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(statusColor)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3.5)
                            .background(Capsule().fill(accentBarColor.opacity(ThemeManager.shared.current == .burgundy ? 0.22 : 0.13)))

                        if isConflicting {
                            Label("Накладка часу", systemImage: "exclamationmark.triangle.fill")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3.5)
                                .background(Capsule().fill(ThemeManager.shared.current == .burgundy ? Color(red: 214/255, green: 54/255, blue: 68/255) : Color.red))
                        }
                    }

                    Text(clientName)
                        .font(.headline)
                        .foregroundColor(appointment.status == .cancelled ? .appTextSecondary : .appTextPrimary)
                        .strikethrough(appointment.status == .cancelled, color: .appTextSecondary.opacity(0.7))

                    Text("\(appointment.service) • \(appointment.durationMinutes) хв (\(timeRangeString))")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                        .fixedSize(horizontal: false, vertical: true)

                    if !trimmedNote.isEmpty {
                        HStack(alignment: .top, spacing: 5) {
                            Image(systemName: "note.text")
                                .font(.caption2)
                                .foregroundColor(.appAccentGoldText)
                                .padding(.top, 2)
                            Text(trimmedNote)
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.top, 2)
                    }
                }

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: 4) {
                    Text(appointment.price.uahString)
                        .font(.headline.weight(.bold))
                        .foregroundColor(
                            appointment.status == .completed
                                ? .appGreenText
                                : (appointment.status == .cancelled ? .appTextSecondary : .appTextPrimary)
                        )
                        .strikethrough(appointment.status == .cancelled, color: .appTextSecondary.opacity(0.7))
                    if appointment.isPaid {
                        Label(appointment.paymentMethod.title, systemImage: appointment.paymentMethod.icon)
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(appointment.paymentMethod == .cash ? .appAccentGoldText : .appTextPrimary)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(
                                Capsule().fill(
                                    appointment.paymentMethod == .cash
                                        ? Color.appAccentGoldSoft
                                        : Color.appBackground.opacity(0.8)
                                )
                            )
                            .overlay(
                                Capsule().stroke(
                                    appointment.paymentMethod == .cash
                                        ? Color.appAccentGold.opacity(0.45)
                                        : Color.cardBorder,
                                    lineWidth: 0.8
                                )
                            )
                    }
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                onEdit()
            }

            Divider().overlay(Color.cardBorder)

            ScrollView(.horizontal, showsIndicators: false) {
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
                            Label("Готово", systemImage: "checkmark.circle.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(Color.appGreen))
                        }
                    } else if appointment.status == .completed {
                        Label("Оплачено", systemImage: "checkmark.seal.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.appGreenText)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color.appGreen.opacity(ThemeManager.shared.current == .burgundy ? 0.22 : 0.12)))
                    }

                    Button {
                        store.copyReminderText(for: appointment)
                    } label: {
                        Label("Текст", systemImage: "doc.on.doc")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.appAccentGoldText)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color.appAccentGoldSoft))
                            .overlay(Capsule().stroke(Color.appAccentGold.opacity(0.45), lineWidth: 1))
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
                            .overlay(Capsule().stroke(Color.appAccentPink.opacity(ThemeManager.shared.current == .burgundy ? 0.35 : 0), lineWidth: 1))
                    }

                    if hasPhone {
                        Button {
                            store.copyReminderAndOpenViber(for: appointment)
                        } label: {
                            Label("Viber", systemImage: "bubble.left.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(ThemeManager.shared.current == .burgundy ? Color(red: 205/255, green: 168/255, blue: 255/255) : Color.purple)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(Color.purple.opacity(ThemeManager.shared.current == .burgundy ? 0.24 : 0.10)))
                                .overlay(Capsule().stroke(Color.purple.opacity(ThemeManager.shared.current == .burgundy ? 0.38 : 0), lineWidth: 1))
                        }

                        Button {
                            store.openSMS(for: appointment)
                        } label: {
                            Label("SMS", systemImage: "message.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appTextPrimary)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(Color.appBackground))
                                .overlay(Capsule().stroke(Color.cardBorder, lineWidth: 1))
                        }
                    }

                    Button {
                        onEdit()
                    } label: {
                        Image(systemName: "pencil")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.appTextSecondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(Circle().fill(Color.appBackground))
                    }

                    Button(role: .destructive) {
                        store.deleteAppointment(appointment)
                    } label: {
                        Image(systemName: "trash")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.red.opacity(0.85))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(Circle().fill(Color.red.opacity(ThemeManager.shared.current == .burgundy ? 0.18 : 0.08)))
                    }
                }
                .padding(.vertical, 1)
            }
        }
        .padding(14)
        .appCard(cornerRadius: 20)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(isConflicting && ThemeManager.shared.current == .burgundy ? Color.appOverlapRed.opacity(0.08) : Color.clear)
                .allowsHitTesting(false)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.appOverlapRed.opacity(isConflicting ? 0.92 : 0), lineWidth: isConflicting ? 1.8 : 0)
        )
        .shadow(
            color: (isConflicting && ThemeManager.shared.current == .burgundy) ? Color.appOverlapRed.opacity(0.38) : .clear,
            radius: 10, x: 0, y: 0
        )
        .opacity(appointment.status == .cancelled ? 0.85 : 1.0)
    }
}

struct AddAppointmentSheet: View {
    private enum ServiceChoice: Hashable {
        case preset(UUID)
        case custom
    }

    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: NaillyStore
    var defaultDate: Date
    let existing: Appointment?

    @State private var selectedClientId: UUID?
    @State private var isCreatingNewClient: Bool = false
    @State private var showClientPicker: Bool = false
    @State private var quickClientName: String = ""
    @State private var quickClientPhone: String = ""
    @State private var quickClientInsta: String = ""
    @State private var selectedServiceChoice: ServiceChoice = .custom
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

    private var selectedClient: Client? {
        guard let id = selectedClientId else { return nil }
        return store.client(for: id)
    }

    private var selectedPresetService: Service? {
        if case .preset(let id) = selectedServiceChoice {
            return store.services.first(where: { $0.id == id })
        }
        return nil
    }

    private var effectiveDurationMinutes: Int {
        selectedPresetService?.durationMinutes ?? durationMinutes
    }

    private var overlappingAppointment: Appointment? {
        guard (existing?.status ?? .scheduled) != .cancelled else { return nil }
        return store.conflictingAppointment(
            for: date,
            durationMinutes: effectiveDurationMinutes,
            excluding: existing?.id
        )
    }

    private func formatTime(_ value: Date) -> String {
        let df = DateFormatter()
        df.dateFormat = "HH:mm"
        return df.string(from: value)
    }

    private func timeRangeString(start: Date, durationMinutes: Int) -> String {
        let end = start.addingTimeInterval(TimeInterval(max(durationMinutes, 1) * 60))
        return "\(formatTime(start)) – \(formatTime(end))"
    }

    private var canSave: Bool {
        if selectedClient != nil {
            return true
        }
        return !quickClientName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(store: NaillyStore, defaultDate: Date, existing: Appointment? = nil) {
        self.store = store
        self.defaultDate = defaultDate
        self.existing = existing

        if let existing = existing {
            _date = State(initialValue: existing.date)
            let clientExists = store.clients.contains(where: { $0.id == existing.clientId })
            _selectedClientId = State(initialValue: clientExists ? existing.clientId : nil)
            _isCreatingNewClient = State(initialValue: !clientExists && store.clients.isEmpty)
            _priceText = State(initialValue: Self.priceInputString(existing.price))
            _durationMinutes = State(initialValue: existing.durationMinutes)
            _paymentMethod = State(initialValue: existing.paymentMethod)
            _note = State(initialValue: existing.note)

            let normalizedService = existing.service.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if let matched = store.services.first(where: {
                $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == normalizedService
                    && abs($0.price - existing.price) < 0.01
                    && $0.durationMinutes == existing.durationMinutes
            }) {
                _selectedServiceChoice = State(initialValue: .preset(matched.id))
                _serviceName = State(initialValue: matched.name)
            } else {
                _selectedServiceChoice = State(initialValue: .custom)
                _serviceName = State(initialValue: existing.service)
            }
        } else {
            _date = State(initialValue: defaultDate)
            _selectedClientId = State(initialValue: nil)
            _isCreatingNewClient = State(initialValue: store.clients.isEmpty)
            if let firstService = store.services.first {
                _selectedServiceChoice = State(initialValue: .preset(firstService.id))
                _serviceName = State(initialValue: firstService.name)
                _priceText = State(initialValue: Self.priceInputString(firstService.price))
                _durationMinutes = State(initialValue: firstService.durationMinutes)
            } else {
                _selectedServiceChoice = State(initialValue: .custom)
                _serviceName = State(initialValue: "")
            }
        }
    }

    private func clientSubtitle(for client: Client) -> String {
        var parts: [String] = []
        if !client.phone.isEmpty { parts.append(client.phone) }
        if !client.instagram.isEmpty { parts.append("@\(client.instagram)") }
        return parts.joined(separator: " • ")
    }

    var body: some View {
        NavigationView {
            Form {
                Section("Клієнтка") {
                    if !store.clients.isEmpty {
                        Button {
                            showClientPicker = true
                        } label: {
                            HStack(spacing: 12) {
                                if let client = selectedClient {
                                    Circle()
                                        .fill(Color.appAccentPinkSoft)
                                        .frame(width: 36, height: 36)
                                        .overlay(
                                            Text(client.initials)
                                                .font(.caption.weight(.bold))
                                                .foregroundColor(.appAccentPink)
                                        )

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(client.name)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundColor(.appTextPrimary)
                                        let detail = clientSubtitle(for: client)
                                        if !detail.isEmpty {
                                            Text(detail)
                                                .font(.caption)
                                                .foregroundColor(.appTextSecondary)
                                                .lineLimit(1)
                                        }
                                    }
                                } else {
                                    Image(systemName: "magnifyingglass")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(.appAccentPink)
                                        .frame(width: 36, height: 36)
                                        .background(Circle().fill(Color.appAccentPinkSoft))

                                    Text(isCreatingNewClient
                                         ? "Знайти існуючу клієнтку"
                                         : "Пошук за ім'ям або телефоном...")
                                        .font(.subheadline)
                                        .foregroundColor(isCreatingNewClient ? .appAccentPink : .appTextSecondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.appTextSecondary.opacity(0.6))
                            }
                            .padding(.vertical, 2)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }

                    if (isCreatingNewClient && selectedClient == nil) || store.clients.isEmpty {
                        TextField("Ім'я нової клієнтки", text: $quickClientName)
                        TextField("Телефон (необов'язково)", text: $quickClientPhone)
                            .keyboardType(.phonePad)
                        HStack {
                            TextField("@instagram (необов'язково)", text: $quickClientInsta)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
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

                Section {
                    Picker("Послуга", selection: $selectedServiceChoice) {
                        ForEach(store.services) { srv in
                            Text("\(srv.name) • \(srv.price.uahString) • \(srv.durationMinutes) хв")
                                .tag(ServiceChoice.preset(srv.id))
                        }
                        Text("Своя послуга")
                            .tag(ServiceChoice.custom)
                    }
                    .pickerStyle(.menu)
                    .tint(.appAccentPink)
                    .onChange(of: selectedServiceChoice) { newChoice in
                        switch newChoice {
                        case .preset(let id):
                            if let srv = store.services.first(where: { $0.id == id }) {
                                serviceName = srv.name
                                priceText = Self.priceInputString(srv.price)
                                durationMinutes = srv.durationMinutes
                            }
                        case .custom:
                            if store.services.contains(where: {
                                $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ==
                                    serviceName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                            }) {
                                serviceName = ""
                            }
                        }
                    }

                    if let preset = selectedPresetService {
                        HStack {
                            HStack(spacing: 5) {
                                Text("Ціна (₴)")
                                    .foregroundColor(.appTextSecondary)
                                Image(systemName: "lock.fill")
                                    .font(.caption2)
                                    .foregroundColor(.appTextSecondary.opacity(0.65))
                            }
                            Spacer()
                            Text(preset.price.uahString)
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.appTextPrimary)
                        }

                        HStack {
                            HStack(spacing: 5) {
                                Text("Тривалість (хв)")
                                    .foregroundColor(.appTextSecondary)
                                Image(systemName: "lock.fill")
                                    .font(.caption2)
                                    .foregroundColor(.appTextSecondary.opacity(0.65))
                            }
                            Spacer()
                            Text("\(preset.durationMinutes) хв")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.appTextPrimary)
                        }
                    } else {
                        TextField("Введіть назву послуги", text: $serviceName)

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
                } header: {
                    Text("Послуга")
                } footer: {
                    if selectedPresetService != nil {
                        Text("Ціна та тривалість підставляються з прайс-листа. Щоб змінити вручну, оберіть «Своя послуга».")
                    }
                }

                Section("Дата та оплата") {
                    DatePicker("Дата і час", selection: $date)

                    HStack {
                        Text("Закінчення візиту")
                            .font(.subheadline)
                            .foregroundColor(.appTextSecondary)
                        Spacer()
                        Text(formatTime(date.addingTimeInterval(TimeInterval(max(effectiveDurationMinutes, 1) * 60))))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(overlappingAppointment == nil ? .appTextPrimary : .red)
                    }

                    if let conflict = overlappingAppointment {
                        let conflictName = store.client(for: conflict.clientId)?.name ?? "Інша клієнтка"
                        let conflictRange = timeRangeString(start: conflict.date, durationMinutes: conflict.durationMinutes)
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.subheadline)
                                .foregroundColor(.red)
                                .padding(.top, 2)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Накладка часу! Перетин із записом: \(conflictName) (\(conflictRange)) — збереження дозволено")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(.red)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.red.opacity(0.09)))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.red.opacity(0.35), lineWidth: 1))
                    }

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
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .navigationTitle(existing == nil ? "Новий запис" : "Редагувати запис")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") { save() }
                        .bold()
                        .foregroundColor(canSave ? .appAccentPink : .appTextSecondary.opacity(0.5))
                        .disabled(!canSave)
                }
            }
        }
        .preferredColorScheme(ThemeManager.shared.current.colorScheme)
        .sheet(isPresented: $showClientPicker) {
            ClientPickerSheet(
                store: store,
                selectedClientId: selectedClientId,
                onSelect: { client in
                    selectedClientId = client.id
                    isCreatingNewClient = false
                },
                onCreateNew: { initialName, initialPhone in
                    selectedClientId = nil
                    isCreatingNewClient = true
                    quickClientName = initialName
                    quickClientPhone = initialPhone
                    quickClientInsta = ""
                }
            )
        }
    }

    private func save() {

        var clientId = selectedClient?.id
        if clientId == nil {
            let trimmedName = quickClientName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedName.isEmpty else { return }
            let trimmedPhone = quickClientPhone.trimmingCharacters(in: .whitespacesAndNewlines)
            let newClient = Client(
                name: trimmedName,
                phone: trimmedPhone,
                instagram: store.cleanInstagram(quickClientInsta)
            )
            store.clients.append(newClient)
            clientId = newClient.id
        }
        guard let cid = clientId else { return }

        let finalService: String
        let finalPrice: Double
        let finalDuration: Int
        if let srv = selectedPresetService {
            finalService = srv.name
            finalPrice = srv.price
            finalDuration = srv.durationMinutes
        } else {
            let trimmedService = serviceName.trimmingCharacters(in: .whitespacesAndNewlines)
            finalService = trimmedService.isEmpty ? "Своя послуга" : trimmedService
            finalPrice = Double(
                priceText
                    .replacingOccurrences(of: " ", with: "")
                    .replacingOccurrences(of: ",", with: ".")
            ) ?? 0
            finalDuration = durationMinutes
        }

        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)

        if let existing = existing {
            store.updateAppointment(Appointment(
                id: existing.id,
                clientId: cid,
                date: date,
                service: finalService,
                durationMinutes: finalDuration,
                price: finalPrice,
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
                durationMinutes: finalDuration,
                price: finalPrice,
                isPaid: false,
                status: .scheduled,
                paymentMethod: paymentMethod,
                note: trimmedNote
            ))
        }
        dismiss()
    }
}

private struct ClientPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: NaillyStore
    let selectedClientId: UUID?
    var onSelect: (Client) -> Void
    var onCreateNew: (_ initialName: String, _ initialPhone: String) -> Void

    @State private var searchText: String = ""

    private var trimmedQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var queryLooksLikePhone: Bool {
        guard !trimmedQuery.isEmpty else { return false }
        let digitsCount = trimmedQuery.filter { $0.isNumber }.count
        let allowed = CharacterSet(charactersIn: "0123456789+-() ")
        return trimmedQuery.unicodeScalars.allSatisfy { allowed.contains($0) } && digitsCount >= 5
    }

    private var filteredClients: [Client] {
        let sorted = store.clients.sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
        guard !trimmedQuery.isEmpty else { return sorted }

        let cleanedInstaQuery = trimmedQuery.lowercased().replacingOccurrences(of: "@", with: "")
        let digitQuery = store.normalizePhone(trimmedQuery)

        return sorted.filter { client in
            if client.name.localizedCaseInsensitiveContains(trimmedQuery) {
                return true
            }
            if !client.phone.isEmpty {
                if client.phone.localizedCaseInsensitiveContains(trimmedQuery) {
                    return true
                }
                if !digitQuery.isEmpty && store.normalizePhone(client.phone).contains(digitQuery) {
                    return true
                }
            }
            if !cleanedInstaQuery.isEmpty && client.instagram.lowercased().contains(cleanedInstaQuery) {
                return true
            }
            return false
        }
    }

    private var newClientButtonTitle: String {
        if trimmedQuery.isEmpty {
            return "+ Нова клієнтка..."
        } else if queryLooksLikePhone {
            return "+ Нова клієнтка (\(trimmedQuery))"
        } else {
            return "+ Нова клієнтка «\(trimmedQuery)»"
        }
    }

    private func subtitle(for client: Client) -> String {
        var parts: [String] = []
        if !client.phone.isEmpty { parts.append(client.phone) }
        if !client.instagram.isEmpty { parts.append("@\(client.instagram)") }
        return parts.joined(separator: " • ")
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        if queryLooksLikePhone {
                            onCreateNew("", trimmedQuery)
                        } else {
                            onCreateNew(trimmedQuery, "")
                        }
                        dismiss()
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color.appAccentPinkSoft)
                                    .frame(width: 36, height: 36)
                                Image(systemName: "person.badge.plus")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.appAccentPink)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(newClientButtonTitle)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.appAccentPink)
                                if !trimmedQuery.isEmpty {
                                    Text(queryLooksLikePhone
                                         ? "Додати новий контакт із цим номером"
                                         : "Створити запис із цим ім'ям")
                                        .font(.caption2)
                                        .foregroundColor(.appTextSecondary)
                                }
                            }
                            Spacer()
                        }
                        .padding(.vertical, 2)
                    }
                }

                Section {
                    if filteredClients.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 24))
                                .foregroundColor(.appAccentPink.opacity(0.6))
                            Text(trimmedQuery.isEmpty
                                 ? "Список клієнток порожній"
                                 : "Нікого не знайдено за «\(trimmedQuery)»")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.appTextPrimary)
                                .multilineTextAlignment(.center)
                            Text("Натисніть кнопку вище, щоб швидко створити нову клієнтку.")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(Array(filteredClients.enumerated()), id: \.element.id) { idx, client in
                            let isSelected = selectedClientId == client.id
                            let detail = subtitle(for: client)
                            Button {
                                onSelect(client)
                                dismiss()
                            } label: {
                                HStack(spacing: 12) {
                                    Circle()
                                        .fill(Color.avatarPalette[idx % Color.avatarPalette.count])
                                        .frame(width: 36, height: 36)
                                        .overlay(
                                            Text(client.initials)
                                                .font(.caption.weight(.bold))
                                                .foregroundColor(.appTextPrimary)
                                        )

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(client.name)
                                            .font(.subheadline.weight(isSelected ? .bold : .medium))
                                            .foregroundColor(.appTextPrimary)
                                        if !detail.isEmpty {
                                            Text(detail)
                                                .font(.caption)
                                                .foregroundColor(.appTextSecondary)
                                                .lineLimit(1)
                                        }
                                    }

                                    Spacer()

                                    if isSelected {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.appAccentPink)
                                    }
                                }
                                .padding(.vertical, 2)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } header: {
                    if !filteredClients.isEmpty {
                        Text(trimmedQuery.isEmpty
                             ? "Усі клієнтки (\(filteredClients.count))"
                             : "Знайдено (\(filteredClients.count))")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .navigationTitle("Вибір клієнтки")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Ім'я, телефон або @instagram"
            )
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрити") { dismiss() }
                }
            }
        }
        .tint(.appAccentPink)
        .preferredColorScheme(ThemeManager.shared.current.colorScheme)
    }
}
