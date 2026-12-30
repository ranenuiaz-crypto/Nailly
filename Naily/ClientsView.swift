import SwiftUI
import ContactsUI

struct ClientsView: View {
    @ObservedObject var store: NaillyStore
    var onBookClient: () -> Void

    @State private var filterIndex = 0
    @State private var searchText = ""
    @State private var sortMode = "За алфавітом"
    @State private var showAddClient = false
    @State private var editingClient: Client? = nil
    @State private var showContactsPicker = false

    private var baseList: [Client] {
        switch filterIndex {
        case 1: return store.clientsNeedingCorrection
        case 2: return store.waitingClients
        default: return store.clients
        }
    }

    private var filteredClients: [Client] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let q = trimmed.lowercased()
        let digitQ = store.normalizePhone(trimmed)
        let instaQ = q.replacingOccurrences(of: "@", with: "")
        let searched = q.isEmpty ? baseList : baseList.filter { c in
            c.name.localizedCaseInsensitiveContains(trimmed)
                || c.phone.localizedCaseInsensitiveContains(trimmed)
                || (!digitQ.isEmpty && store.normalizePhone(c.phone).contains(digitQ))
                || (!instaQ.isEmpty && c.instagram.lowercased().contains(instaQ))
                || c.note.localizedCaseInsensitiveContains(trimmed)
        }
        switch sortMode {
        case "За сумою":
            return searched.sorted { store.totalSpent(for: $0.id) > store.totalSpent(for: $1.id) }
        case "За візитами":
            return searched.sorted { store.visitCount(for: $0.id) > store.visitCount(for: $1.id) }
        default:
            return searched.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }
    }

    private var isBurgundy: Bool {
        ThemeManager.shared.current == .burgundy
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(spacing: 12) {
                    // Segmented tabs
                    HStack(spacing: 6) {
                        segmentButton(title: "Всі (\(store.clients.count))", index: 0)
                        segmentButton(title: "Корекція (\(store.clientsNeedingCorrection.count))", index: 1)
                        segmentButton(title: "Очікування (\(store.waitingClients.count))", index: 2)
                    }
                    .padding(4)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.appCardSurface))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.cardBorder, lineWidth: 1))
                    .padding(.horizontal, 16)

                    // Search + New Client row
                    HStack(spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .font(.subheadline)
                                .foregroundColor(.appTextSecondary)
                            TextField("Пошук за ім'ям, телефоном...", text: $searchText)
                                .font(.subheadline)
                                .foregroundColor(.appTextPrimary)
                                .autocapitalization(.none)
                            if !searchText.isEmpty {
                                Button { searchText = "" } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.appTextSecondary)
                                }
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.appCardSurface))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.cardBorder, lineWidth: 1))

                        Button {
                            showAddClient = true
                        } label: {
                            Label("Нова клієнтка", systemImage: "plus")
                                .font(.caption.weight(.bold))
                                .foregroundColor(isBurgundy ? Color(red: 24/255, green: 11/255, blue: 16/255) : .white)
                                .padding(.horizontal, 13)
                                .padding(.vertical, 11)
                                .background(
                                    Capsule().fill(
                                        isBurgundy
                                            ? AnyShapeStyle(LinearGradient(
                                                colors: [Color.appAccentGold, Color(red: 205/255, green: 164/255, blue: 92/255)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ))
                                            : AnyShapeStyle(Color.appAccentPink)
                                    )
                                )
                                .shadow(
                                    color: isBurgundy ? Color.appAccentGold.opacity(0.32) : .clear,
                                    radius: 8, x: 0, y: 0
                                )
                        }
                    }
                    .padding(.horizontal, 16)

                    // Contacts import + Sort bar
                    HStack(spacing: 10) {
                        Button {
                            showContactsPicker = true
                        } label: {
                            Label("З контактів iPhone", systemImage: "person.crop.circle.badge.plus")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appTextPrimary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(Color.appCardSurface))
                                .overlay(Capsule().stroke(Color.cardBorder, lineWidth: 1))
                        }

                        Spacer()

                        Menu {
                            Button("За алфавітом") { sortMode = "За алфавітом" }
                            Button("За сумою") { sortMode = "За сумою" }
                            Button("За візитами") { sortMode = "За візитами" }
                        } label: {
                            HStack(spacing: 4) {
                                Text(sortMode)
                                Image(systemName: "arrow.up.arrow.down")
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.appTextSecondary)
                        }
                    }
                    .padding(.horizontal, 18)

                    // Client Cards
                    if filteredClients.isEmpty {
                        let isSearching = !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        VStack(spacing: 8) {
                            Image(systemName: isSearching ? "magnifyingglass" : "person.2.slash")
                                .font(.system(size: 28))
                                .foregroundColor(.appAccentPink.opacity(0.65))
                            Text(isSearching ? "Нікого не знайдено" : "Клієнток ще немає")
                                .font(.headline)
                                .foregroundColor(.appTextPrimary)
                            Text(isSearching
                                 ? "Спробуйте інше ім'я, номер або @instagram."
                                 : "Натисніть «+ Нова клієнтка» або «З контактів iPhone».")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(32)
                        .appCard()
                        .padding(.horizontal, 16)
                    } else {
                        VStack(spacing: 10) {
                            ForEach(Array(filteredClients.enumerated()), id: \.element.id) { idx, client in
                                ClientCardRow(
                                    store: store,
                                    client: client,
                                    avatarColor: Color.avatarPalette[idx % Color.avatarPalette.count],
                                    onTapEdit: { editingClient = client },
                                    onTapBook: onBookClient
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.top, 12)
                .padding(.bottom, 84)
            }
            .background(Color.appBackground.ignoresSafeArea())

            // Floating "+" button
            Button {
                showAddClient = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 56, height: 56)
                    .background(
                        Circle().fill(
                            isBurgundy
                                ? AnyShapeStyle(LinearGradient(
                                    colors: [
                                        Color(red: 214/255, green: 102/255, blue: 134/255),
                                        Color(red: 178/255, green: 72/255, blue: 106/255)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                : AnyShapeStyle(Color.appAccentPink)
                        )
                    )
                    .overlay(
                        Circle().stroke(
                            isBurgundy ? Color.appAccentGold.opacity(0.85) : Color.white.opacity(0.25),
                            lineWidth: 1.4
                        )
                    )
                    .shadow(
                        color: isBurgundy
                            ? Color(red: 216/255, green: 104/255, blue: 137/255).opacity(0.55)
                            : Color.appAccentPink.opacity(0.35),
                        radius: 10, x: 0, y: 4
                    )
            }
            .padding(.trailing, 20)
            .padding(.bottom, 18)
        }
        .sheet(isPresented: $showAddClient) {
            ClientEditorSheet(store: store, existing: nil)
        }
        .sheet(item: $editingClient) { client in
            ClientEditorSheet(store: store, existing: client)
        }
        .sheet(isPresented: $showContactsPicker) {
            ContactsPickerRepresentable { contacts in
                _ = store.importContacts(contacts)
            }
        }
    }

    private func segmentButton(title: String, index: Int) -> some View {
        let active = filterIndex == index
        return Button {
            filterIndex = index
        } label: {
            Text(title)
                .font(.caption.weight(active ? .bold : .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.82)
                .foregroundColor(active ? .white : (isBurgundy ? Color.appTextSecondary : Color.appTextPrimary))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .padding(.horizontal, 4)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            active
                                ? (isBurgundy ? Color(red: 92/255, green: 56/255, blue: 70/255) : Color.appAccentPink)
                                : Color.clear
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(
                            (active && isBurgundy) ? Color.appAccentPink.opacity(0.65) : Color.clear,
                            lineWidth: 1
                        )
                )
        }
    }
}

struct ClientCardRow: View {
    @ObservedObject var store: NaillyStore
    let client: Client
    let avatarColor: Color
    var onTapEdit: () -> Void
    var onTapBook: () -> Void

    private var isBurgundy: Bool {
        ThemeManager.shared.current == .burgundy
    }

    private var lastCompletedDate: Date? {
        store.appointments
            .filter { $0.clientId == client.id && ($0.status == .completed || $0.isPaid) }
            .map { $0.date }
            .max()
    }

    private var correctionDaysAgo: Int? {
        guard let last = lastCompletedDate else { return nil }
        let cal = Calendar.current
        let now = Date()
        let days = cal.dateComponents([.day], from: last, to: now).day ?? 0
        let hasFuture = store.appointments.contains {
            $0.clientId == client.id && $0.status == .scheduled && $0.date >= cal.startOfDay(for: now)
        }
        return (days >= 21 && !hasFuture) ? days : nil
    }

    private var lastVisitShortString: String? {
        guard let last = lastCompletedDate else { return nil }
        let df = DateFormatter()
        df.locale = Locale(identifier: "uk_UA")
        df.dateFormat = "d MMM"
        return df.string(from: last)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                Circle()
                    .fill(
                        isBurgundy
                            ? AnyShapeStyle(LinearGradient(
                                colors: [
                                    Color(red: 214/255, green: 102/255, blue: 134/255),
                                    Color(red: 178/255, green: 72/255, blue: 106/255)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            : AnyShapeStyle(avatarColor)
                    )
                    .frame(width: 44, height: 44)
                    .overlay(
                        Text(client.initials)
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(isBurgundy ? .white : Color(red: 31/255, green: 26/255, blue: 29/255))
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text(client.name)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.appTextPrimary)
                    let phonePart = client.phone.isEmpty ? "Без номера" : client.phone
                    let instaPart = client.instagram.isEmpty ? "" : " • @\(client.instagram)"
                    Text(phonePart + instaPart)
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                        .lineLimit(1)
                }

                Spacer()

                Button(action: onTapEdit) {
                    Image(systemName: "pencil")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appTextSecondary)
                        .padding(7)
                        .background(Circle().fill(Color.appBackground))
                        .overlay(Circle().stroke(Color.cardBorder, lineWidth: 0.8))
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { onTapEdit() }

            // Stats line: "12 візитів • 4 800 ₴ • Останній: 28 груд."
            let visits = store.visitCount(for: client.id)
            let spent = store.totalSpent(for: client.id)
            let lastStr = lastVisitShortString.map { " • Останній: \($0)" } ?? ""
            Text("\(visits) візитів • \(spent.uahString)\(lastStr)")
                .font(.caption)
                .foregroundColor(.appTextPrimary.opacity(0.92))

            if let days = correctionDaysAgo {
                Label("Корекція: \(days) дн. тому", systemImage: "exclamationmark.triangle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(isBurgundy ? Color(red: 255/255, green: 138/255, blue: 101/255) : .orange)
            }

            if client.isWaiting {
                Text("Очікування (лист)")
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.appAccentGoldText)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.appAccentGoldSoft))
                    .overlay(Capsule().stroke(Color.appAccentGold.opacity(0.45), lineWidth: 0.8))
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Button(action: onTapBook) {
                        Label("Записати", systemImage: "calendar.badge.plus")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(isBurgundy ? Color(red: 238/255, green: 175/255, blue: 190/255) : .white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(isBurgundy ? Color.appAccentPinkSoft : Color.appAccentPink))
                            .overlay(
                                Capsule().stroke(
                                    isBurgundy ? Color.appAccentPink.opacity(0.45) : Color.clear,
                                    lineWidth: 1
                                )
                            )
                    }

                    if !client.instagram.isEmpty {
                        Button {
                            store.openInstagram(username: client.instagram)
                        } label: {
                            Label("Instagram", systemImage: "camera")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(isBurgundy ? .appTextPrimary : .appAccentPink)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(isBurgundy ? Color.appBackground.opacity(0.85) : Color.appAccentPinkSoft))
                                .overlay(Capsule().stroke(isBurgundy ? Color.cardBorder : Color.clear, lineWidth: 1))
                        }
                    }

                    if !client.phone.isEmpty {
                        Button {
                            store.openViber(phone: client.phone)
                        } label: {
                            Label("Viber", systemImage: "bubble.left")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(isBurgundy ? Color(red: 205/255, green: 168/255, blue: 255/255) : Color.purple)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(Color.purple.opacity(isBurgundy ? 0.22 : 0.10)))
                                .overlay(Capsule().stroke(Color.purple.opacity(isBurgundy ? 0.38 : 0), lineWidth: 1))
                        }
                        Button {
                            store.callClient(phone: client.phone)
                        } label: {
                            Image(systemName: "phone")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appGreenText)
                                .padding(7)
                                .background(Circle().fill(Color.appGreen.opacity(isBurgundy ? 0.20 : 0.12)))
                        }
                    }
                }
                .padding(.vertical, 1)
            }
        }
        .padding(14)
        .appCard()
    }
}

struct ClientEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: NaillyStore
    let existing: Client?

    @State private var name: String = ""
    @State private var phone: String = ""
    @State private var instagram: String = ""
    @State private var note: String = ""
    @State private var isWaiting: Bool = false
    @State private var hasBirthday: Bool = false
    @State private var birthday: Date = Date()

    init(store: NaillyStore, existing: Client?) {
        self.store = store
        self.existing = existing
        _name = State(initialValue: existing?.name ?? "")
        _phone = State(initialValue: existing?.phone ?? "")
        _instagram = State(initialValue: existing?.instagram ?? "")
        _note = State(initialValue: existing?.note ?? "")
        _isWaiting = State(initialValue: existing?.isWaiting ?? false)
        _hasBirthday = State(initialValue: existing?.birthday != nil)
        _birthday = State(initialValue: existing?.birthday ?? Date())
    }

    var body: some View {
        NavigationView {
            Form {
                Section("Основне") {
                    TextField("Ім'я та прізвище", text: $name)
                    TextField("Телефон (+380...)", text: $phone)
                        .keyboardType(.phonePad)
                    HStack {
                        TextField("Instagram (без @)", text: $instagram)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                        Button("Вставити") {
                            if let pasted = UIPasteboard.general.string {
                                instagram = store.cleanInstagram(pasted)
                            }
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appAccentPink)
                    }
                }

                Section("Додатково") {
                    TextField("Нотатки (форма, колір, база...)", text: $note)
                    Toggle("У листі очікування", isOn: $isWaiting)
                    Toggle("Вказати день народження", isOn: $hasBirthday)
                    if hasBirthday {
                        DatePicker("Дата народження", selection: $birthday, displayedComponents: .date).environment(\.locale, Locale(identifier: "uk_UA")).tint(ThemeManager.shared.current.accent)
                    }
                }

                if let existing = existing {
                    Section {
                        Button("Видалити клієнтку", role: .destructive) {
                            store.clients.removeAll { $0.id == existing.id }
                            dismiss()
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .navigationTitle(existing == nil ? "Нова клієнтка" : "Редагувати")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") {
                        let client = Client(
                            id: existing?.id ?? UUID(),
                            name: name,
                            phone: phone,
                            instagram: store.cleanInstagram(instagram),
                            note: note,
                            birthday: hasBirthday ? birthday : nil,
                            isWaiting: isWaiting,
                            createdAt: existing?.createdAt ?? Date()
                        )
                        store.addOrUpdateClient(client)
                        dismiss()
                    }
                    .bold()
                    .foregroundColor(.appAccentPink)
                }
            }
        }
        .preferredColorScheme(ThemeManager.shared.current.colorScheme)
    }
}

struct ContactsPickerRepresentable: UIViewControllerRepresentable {
    var onSelect: ([CNContact]) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onSelect: onSelect)
    }

    func makeUIViewController(context: Context) -> CNContactPickerViewController {
        let picker = CNContactPickerViewController()
        picker.delegate = context.coordinator
        picker.overrideUserInterfaceStyle = ThemeManager.shared.current == .burgundy ? .dark : .light
        return picker
    }

    func updateUIViewController(_ uiViewController: CNContactPickerViewController, context: Context) {
        uiViewController.overrideUserInterfaceStyle = ThemeManager.shared.current == .burgundy ? .dark : .light
    }

    class Coordinator: NSObject, CNContactPickerDelegate {
        var onSelect: ([CNContact]) -> Void
        init(onSelect: @escaping ([CNContact]) -> Void) { self.onSelect = onSelect }

        func contactPicker(_ picker: CNContactPickerViewController, didSelect contacts: [CNContact]) {
            onSelect(contacts)
        }
    }
}
