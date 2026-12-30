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

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Segmented tabs
                HStack(spacing: 6) {
                    segmentButton(title: "Всі", count: nil, index: 0)
                    segmentButton(title: "Корекція", count: store.clientsNeedingCorrection.isEmpty ? nil : store.clientsNeedingCorrection.count, index: 1)
                    segmentButton(title: "Очікування", count: store.waitingClients.isEmpty ? nil : store.waitingClients.count, index: 2)
                }
                .padding(5)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color.appCardSurface))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.cardBorder, lineWidth: 1))
                .padding(.horizontal, 16)

                // Search + Actions card
                VStack(spacing: 10) {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.appTextSecondary)
                        TextField("Пошук за ім'ям, телефоном чи @instagram...", text: $searchText)
                            .foregroundColor(.appTextPrimary)
                            .autocapitalization(.none)
                        if !searchText.isEmpty {
                            Button { searchText = "" } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.appTextSecondary)
                            }
                        }
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.appBackground))

                    HStack(spacing: 8) {
                        Button {
                            showAddClient = true
                        } label: {
                            Label("Клієнт", systemImage: "person.badge.plus")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(Color.appAccentPink))
                        }

                        Button {
                            showContactsPicker = true
                        } label: {
                            Label("З контактів iPhone", systemImage: "person.crop.circle.badge.plus")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appTextPrimary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(Color.appCardSurface))
                                .overlay(Capsule().stroke(Color.cardBorder, lineWidth: 1))
                        }
                    }

                    Text("Контакти підтягують ім'я, телефон, дату народження та Instagram (із профілю, URL або нотаток).")
                        .font(.caption2)
                        .foregroundColor(.appTextSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(14)
                .appCard()
                .padding(.horizontal, 16)

                // Counter + Sort
                HStack {
                    Text("Всього клієнтів: \(filteredClients.count)")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appTextSecondary)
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
                        .foregroundColor(.appTextPrimary)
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
                             : "Натисніть «+ Клієнт» або «З контактів iPhone».")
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
            .padding(.vertical, 14)
        }
        .background(Color.appBackground.ignoresSafeArea())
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

    private func segmentButton(title: String, count: Int?, index: Int) -> some View {
        let active = filterIndex == index
        return Button {
            filterIndex = index
        } label: {
            HStack(spacing: 4) {
                Text(title)
                    .font(.caption.weight(.semibold))
                if let count = count {
                    Text("\(count)")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(active ? .appAccentPink : .white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(Capsule().fill(active ? Color.appCardSurface : Color.appAccentPink))
                }
            }
            .foregroundColor(active ? .white : Color.appTextPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 12).fill(active ? Color.appAccentPink : Color.clear))
        }
    }
}

struct ClientCardRow: View {
    @ObservedObject var store: NaillyStore
    let client: Client
    let avatarColor: Color
    var onTapEdit: () -> Void
    var onTapBook: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                Circle()
                    .fill(avatarColor)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Text(client.initials)
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.appTextPrimary)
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

                VStack(alignment: .trailing, spacing: 3) {
                    Text("\(store.visitCount(for: client.id)) віз.")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appTextPrimary)
                    let spent = store.totalSpent(for: client.id)
                    Text(spent.uahString)
                        .font(.caption.weight(.bold))
                        .foregroundColor(spent > 0 ? .appGreen : .appTextSecondary)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { onTapEdit() }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Button(action: onTapBook) {
                        Label("Записати", systemImage: "calendar.badge.plus")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color.appAccentPink))
                    }

                    if !client.instagram.isEmpty {
                        Button {
                            store.openInstagram(username: client.instagram)
                        } label: {
                            Label("Insta", systemImage: "camera")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appAccentPink)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(Color.appAccentPinkSoft))
                        }
                    }

                    if !client.phone.isEmpty {
                        Button {
                            store.openViber(phone: client.phone)
                        } label: {
                            Label("Viber", systemImage: "bubble.left")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(Color.purple)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(Color.purple.opacity(0.1)))
                        }
                        Button {
                            store.callClient(phone: client.phone)
                        } label: {
                            Image(systemName: "phone")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appGreen)
                                .padding(7)
                                .background(Circle().fill(Color.appGreen.opacity(0.12)))
                        }
                    }

                    Button(action: onTapEdit) {
                        Image(systemName: "pencil")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.appTextSecondary)
                            .padding(7)
                            .background(Circle().fill(Color.appBackground))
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
