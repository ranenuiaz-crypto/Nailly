import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct SettingsView: View {
    @ObservedObject var store: NaillyStore
    @ObservedObject private var themeManager = ThemeManager.shared
    @ObservedObject private var notificationManager = NotificationManager.shared

    @State private var masterName: String = ""
    @State private var masterAddress: String = ""
    @State private var masterInstagram: String = ""
    @State private var reminderTemplate: String = ""

    @State private var showAddService = false
    @State private var editingService: Service? = nil
    @State private var showFileImporter = false
    @State private var showShareSheet = false
    @State private var shareURL: URL? = nil
    @State private var showResetConfirm = false

    @State private var expandProfile = false
    @State private var expandServices = false
    @State private var expandTemplate = false
    @State private var expandTheme = true

    private var isBurgundy: Bool {
        themeManager.current == .burgundy
    }

    private var templateVariables: [String] {
        ["{ім'я}", "{дата}", "{час}", "{послуга}", "{ціна}", "{адреса}"]
    }

    private var studioInitials: String {
        let name = store.masterName.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty { return "NS" }
        let parts = name.split(whereSeparator: { $0 == " " || $0 == "_" || $0 == "-" }).prefix(2)
        let chars = parts.compactMap { $0.first }.map { String($0).uppercased() }
        return chars.isEmpty ? "N" : chars.joined()
    }

    private func statPill(icon: String, value: String, label: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.caption2.weight(.semibold))
                .foregroundColor(.appAccentGoldText)
            Text("\(value) \(label)")
                .font(.caption2.weight(.semibold))
                .foregroundColor(.appTextPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 7)
        .padding(.horizontal, 6)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.appCardSurface.opacity(0.96)))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.appAccentGold.opacity(isBurgundy ? 0.35 : 0.25), lineWidth: 1))
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundColor(.appTextSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 4)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Personal Account Hero Card
                VStack(spacing: 12) {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(
                                    isBurgundy
                                        ? LinearGradient(
                                            colors: [
                                                Color(red: 214/255, green: 102/255, blue: 134/255),
                                                Color(red: 178/255, green: 72/255, blue: 106/255)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                        : LinearGradient(
                                            colors: [Color.appAccentPink, Color.appAccentGold],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                )
                                .frame(width: 58, height: 58)
                                .overlay(
                                    Circle().stroke(Color.appAccentGold.opacity(0.9), lineWidth: 2)
                                )
                                .shadow(
                                    color: isBurgundy ? Color.appAccentGold.opacity(0.35) : .clear,
                                    radius: 8, x: 0, y: 0
                                )
                            Text(studioInitials)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(store.masterName.isEmpty ? "Nailly Studio" : store.masterName)
                                .font(.headline.weight(.bold))
                                .foregroundColor(.appTextPrimary)
                                .lineLimit(1)
                            if !store.masterInstagram.isEmpty {
                                Button {
                                    store.openInstagram(username: store.masterInstagram)
                                } label: {
                                    Text("@\(store.masterInstagram)")
                                        .font(.caption.weight(.medium))
                                        .foregroundColor(isBurgundy ? .appTextSecondary : .appAccentPink)
                                }
                            }
                            if !store.masterAddress.isEmpty {
                                Text("Майстер нігтьового сервісу • \(store.masterAddress)")
                                    .font(.caption)
                                    .foregroundColor(.appTextSecondary)
                                    .lineLimit(1)
                            }
                        }

                        Spacer()
                    }

                    HStack(spacing: 8) {
                        statPill(icon: "person.2.fill", value: "\(store.clients.count)", label: "клієнтки")
                        statPill(icon: "calendar", value: "\(store.appointments.filter { $0.status != .cancelled }.count)", label: "записів")
                        statPill(icon: "shippingbox.fill", value: "\(store.services.count)", label: "послуг")
                    }
                }
                .padding(14)
                .appCard(isGold: true, cornerRadius: 20)
                .padding(.horizontal, 16)

                // ОСНОВНЕ
                sectionHeader("ОСНОВНЕ")

                VStack(spacing: 0) {
                    // Профіль майстра
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { expandProfile.toggle() }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "storefront")
                                .font(.subheadline)
                                .foregroundColor(.appAccentPink)
                                .frame(width: 24)
                            Text("Профіль майстра")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.appTextPrimary)
                            Spacer()
                            Image(systemName: expandProfile ? "chevron.down" : "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appTextSecondary)
                        }
                        .padding(14)
                    }

                    if expandProfile {
                        VStack(alignment: .leading, spacing: 10) {
                            fieldRow(title: "Ім'я / назва студії", text: $masterName)
                            fieldRow(title: "Адреса / місто (для нагадувань)", text: $masterAddress)
                            fieldRow(title: "Робочий Instagram (без @)", text: $masterInstagram)

                            Button("Зберегти профіль") {
                                store.saveProfile(name: masterName, address: masterAddress, instagram: masterInstagram)
                                masterInstagram = store.masterInstagram
                            }
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(Capsule().fill(Color.appAccentPink))
                        }
                        .padding(.horizontal, 14)
                        .padding(.bottom, 14)
                    }

                    Divider().overlay(Color.cardBorder).padding(.leading, 50)

                    // Прайс-лист послуг
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { expandServices.toggle() }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "list.bullet.rectangle")
                                .font(.subheadline)
                                .foregroundColor(.appAccentPink)
                                .frame(width: 24)
                            Text("Прайс-лист послуг (\(store.services.count))")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.appTextPrimary)
                            Spacer()
                            Image(systemName: expandServices ? "chevron.down" : "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appTextSecondary)
                        }
                        .padding(14)
                    }

                    if expandServices {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Spacer()
                                Button("+ Послуга") {
                                    showAddService = true
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundColor(isBurgundy ? Color(red: 238/255, green: 175/255, blue: 190/255) : .appAccentPink)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Capsule().fill(Color.appAccentPinkSoft))
                            }

                            if store.services.isEmpty {
                                Text("Додайте свої послуги та ціни.")
                                    .font(.caption)
                                    .foregroundColor(.appTextSecondary)
                            } else {
                                ForEach(store.services) { srv in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(srv.name)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundColor(.appTextPrimary)
                                            Text("\(srv.durationMinutes) хв")
                                                .font(.caption2)
                                                .foregroundColor(.appTextSecondary)
                                        }
                                        Spacer()
                                        Text(srv.price.uahString)
                                            .font(.subheadline.weight(.bold))
                                            .foregroundColor(.appAccentPink)
                                    }
                                    .padding(10)
                                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.appBackground))
                                    .contentShape(Rectangle())
                                    .onTapGesture { editingService = srv }
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.bottom, 14)
                    }

                    Divider().overlay(Color.cardBorder).padding(.leading, 50)

                    // Шаблон нагадування
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { expandTemplate.toggle() }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "text.bubble")
                                .font(.subheadline)
                                .foregroundColor(.appAccentPink)
                                .frame(width: 24)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Шаблон нагадування")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundColor(.appTextPrimary)
                                Text(reminderTemplate.replacingOccurrences(of: "\n", with: " "))
                                    .font(.caption2)
                                    .foregroundColor(.appTextSecondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Image(systemName: expandTemplate ? "chevron.down" : "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appTextSecondary)
                        }
                        .padding(14)
                    }

                    if expandTemplate {
                        VStack(alignment: .leading, spacing: 10) {
                            TextEditor(text: $reminderTemplate)
                                .scrollContentBackground(.hidden)
                                .foregroundColor(.appTextPrimary)
                                .frame(height: 100)
                                .padding(6)
                                .background(RoundedRectangle(cornerRadius: 12).fill(Color.appBackground))

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 6) {
                                    ForEach(templateVariables, id: \.self) { variable in
                                        Button {
                                            reminderTemplate += (reminderTemplate.isEmpty || reminderTemplate.hasSuffix(" ") ? "" : " ") + variable
                                        } label: {
                                            Text(variable)
                                                .font(.caption2.weight(.semibold))
                                                .foregroundColor(.appAccentPink)
                                                .padding(.horizontal, 9)
                                                .padding(.vertical, 5)
                                                .background(Capsule().fill(Color.appAccentPinkSoft))
                                        }
                                    }
                                }
                            }

                            HStack(spacing: 10) {
                                Button("Зберегти шаблон") {
                                    store.reminderTemplate = reminderTemplate
                                    store.showToast("Шаблон збережено")
                                }
                                .font(.caption.weight(.bold))
                                .foregroundColor(isBurgundy ? Color(red: 24/255, green: 11/255, blue: 16/255) : .white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(isBurgundy ? Color.appAccentGold : Color.appTextPrimary))

                                Button("Стандартний") {
                                    store.resetReminderTemplate()
                                    reminderTemplate = store.reminderTemplate
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appTextPrimary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(Color.appCardSurface))
                                .overlay(Capsule().stroke(Color.cardBorder, lineWidth: 1))
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.bottom, 14)
                    }
                }
                .appCard()
                .padding(.horizontal, 16)

                // СВІТЛІШЕ / ТЕМА
                sectionHeader("СВІТЛІШЕ / ТЕМА")

                VStack(alignment: .leading, spacing: 10) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { expandTheme.toggle() }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "paintpalette")
                                .font(.subheadline)
                                .foregroundColor(.appAccentPink)
                                .frame(width: 24)
                            Text("Тема оформлення")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.appTextPrimary)
                            Spacer()
                            Text(themeManager.current.title)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(isBurgundy ? Color(red: 238/255, green: 175/255, blue: 190/255) : .appAccentPink)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(Color.appAccentPinkSoft))
                                .overlay(Capsule().stroke(isBurgundy ? Color.appAccentPink.opacity(0.45) : Color.clear, lineWidth: 0.8))
                            Image(systemName: expandTheme ? "chevron.down" : "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appTextSecondary)
                        }
                    }

                    if expandTheme {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(AppTheme.allCases) { theme in
                                    let active = themeManager.current == theme
                                    Button {
                                        withAnimation(.easeInOut(duration: 0.25)) {
                                            themeManager.current = theme
                                        }
                                        store.showToast("Тема: \(theme.title)")
                                    } label: {
                                        VStack(spacing: 6) {
                                            ZStack {
                                                Circle()
                                                    .fill(
                                                        LinearGradient(
                                                            colors: [theme.accent, theme.gold],
                                                            startPoint: .topLeading,
                                                            endPoint: .bottomTrailing
                                                        )
                                                    )
                                                    .frame(width: 38, height: 38)
                                                if active {
                                                    Image(systemName: "checkmark")
                                                        .font(.system(size: 14, weight: .bold))
                                                        .foregroundColor(.white)
                                                }
                                            }
                                            Text(theme.title)
                                                .font(.caption2.weight(active ? .bold : .regular))
                                                .foregroundColor(active ? .appTextPrimary : .appTextSecondary)
                                                .lineLimit(1)
                                        }
                                        .frame(width: 82)
                                        .padding(.vertical, 8)
                                        .padding(.horizontal, 4)
                                        .background(
                                            RoundedRectangle(cornerRadius: 14)
                                                .fill(active ? theme.accentSoft : (isBurgundy ? Color(red: 46/255, green: 20/255, blue: 32/255) : theme.background))
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14)
                                                .stroke(active ? theme.accent : theme.cardBorder, lineWidth: active ? 1.5 : 1)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .padding(14)
                .appCard()
                .padding(.horizontal, 16)

                // СПОВІЩЕННЯ ТА ЗВУКИ
                sectionHeader("СПОВІЩЕННЯ ТА ЗВУКИ")

                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Image(systemName: "bell")
                            .font(.subheadline)
                            .foregroundColor(.appAccentPink)
                            .frame(width: 24)
                        Text("Звукові нагадування")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.appTextPrimary)
                        Spacer()
                        Toggle("", isOn: $store.enableSound)
                            .labelsHidden()
                            .tint(isBurgundy ? .appAccentGold : .appAccentPink)
                    }

                    Divider().overlay(Color.cardBorder).padding(.leading, 36)

                    HStack(spacing: 12) {
                        Image(systemName: "music.note")
                            .font(.subheadline)
                            .foregroundColor(.appAccentPink)
                            .frame(width: 24)
                        Picker("Мелодія", selection: $store.selectedSoundId) {
                            ForEach(NaillyStore.iosSounds, id: \.id) { s in
                                Text("Мелодія: \(s.name)").tag(s.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.appTextPrimary)
                        .onChange(of: store.selectedSoundId) { newId in
                            store.previewSound(newId)
                        }
                        Spacer()
                        Button("Тест") {
                            store.testSound()
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appTextPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color.appBackground))
                        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.cardBorder, lineWidth: 1))
                    }

                    Divider().overlay(Color.cardBorder).padding(.leading, 36)

                    HStack(spacing: 12) {
                        Image(systemName: "clock")
                            .font(.subheadline)
                            .foregroundColor(.appAccentPink)
                            .frame(width: 24)
                        Text("Нагадувати за")
                            .font(.subheadline)
                            .foregroundColor(.appTextSecondary)
                        Spacer()
                        Picker("Нагадувати за", selection: $store.reminderMinutes) {
                            ForEach([15, 30, 60], id: \.self) { m in
                                Text("\(m) хв").tag(m)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.appAccentGoldText)
                    }

                    if notificationManager.authorizationStatus == .denied {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                            Text("Сповіщення вимкнені в iOS.")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                            Spacer()
                            Button("Налаштування") {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.appAccentPink)
                        }
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.appBackground))
                    }
                }
                .padding(14)
                .appCard()
                .padding(.horizontal, 16)

                // БЕЗПЕКА ТА ДАНІ
                sectionHeader("БЕЗПЕКА ТА ДАНІ")

                VStack(spacing: 0) {
                    Button {
                        exportBackup()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark.shield")
                                .font(.subheadline)
                                .foregroundColor(.appAccentPink)
                                .frame(width: 24)
                            Text("Резервна копія (Експорт JSON)")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.appTextPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appTextSecondary)
                        }
                        .padding(14)
                    }

                    Divider().overlay(Color.cardBorder).padding(.leading, 50)

                    Button {
                        showFileImporter = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.down.doc")
                                .font(.subheadline)
                                .foregroundColor(.appAccentPink)
                                .frame(width: 24)
                            Text("Відновити з JSON")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.appTextPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appTextSecondary)
                        }
                        .padding(14)
                    }

                    Divider().overlay(Color.cardBorder).padding(.leading, 50)

                    Button(role: .destructive) {
                        showResetConfirm = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "trash")
                                .font(.subheadline)
                                .foregroundColor(isBurgundy ? Color(red: 255/255, green: 105/255, blue: 105/255) : .red)
                                .frame(width: 24)
                            Text("Скинути до демо-даних")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(isBurgundy ? Color(red: 255/255, green: 105/255, blue: 105/255) : .red)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appTextSecondary)
                        }
                        .padding(14)
                    }
                }
                .appCard()
                .padding(.horizontal, 16)

                Text("Nailly • iOS v1.0")
                    .font(.caption2)
                    .foregroundColor(.appTextSecondary.opacity(0.8))
                    .padding(.top, 4)
            }
            .padding(.vertical, 14)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .onAppear {
            masterName = store.masterName
            masterAddress = store.masterAddress
            masterInstagram = store.masterInstagram
            reminderTemplate = store.reminderTemplate
            notificationManager.refreshAuthorizationStatus()
        }
        .sheet(isPresented: $showAddService) {
            ServiceEditorSheet(store: store, existing: nil)
        }
        .sheet(item: $editingService) { srv in
            ServiceEditorSheet(store: store, existing: srv)
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = shareURL {
                ShareSheet(items: [url])
            }
        }
        .fileImporter(isPresented: $showFileImporter, allowedContentTypes: [.json]) { result in
            switch result {
            case .success(let url):
                guard url.startAccessingSecurityScopedResource() else { return }
                defer { url.stopAccessingSecurityScopedResource() }
                if let data = try? Data(contentsOf: url) {
                    if case .failure = store.importBackupJSON(data) {
                        store.showToast("Помилка формату JSON")
                    }
                }
            case .failure:
                store.showToast("Не вдалося відкрити файл")
            }
        }
        .alert("Скинути до демо-даних?", isPresented: $showResetConfirm) {
            Button("Скасувати", role: .cancel) {}
            Button("Скинути", role: .destructive) { store.resetToDemoData() }
        } message: {
            Text("Поточні записи та клієнтки будуть замінені тестовими даними.")
        }
    }

    private func fieldRow(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.appTextSecondary)
            TextField(title, text: text)
                .foregroundColor(.appTextPrimary)
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.appBackground))
        }
    }

    private func exportBackup() {
        guard let data = store.exportBackupJSON() else { return }
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("nailly_backup.json")
        do {
            try data.write(to: tempURL, options: .atomic)
            shareURL = tempURL
            showShareSheet = true
        } catch {
            store.showToast("Помилка експорту")
        }
    }
}

struct ServiceEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: NaillyStore
    @ObservedObject private var themeManager = ThemeManager.shared
    let existing: Service?

    @State private var name = ""
    @State private var priceText = ""
    @State private var durationMinutes = 90

    init(store: NaillyStore, existing: Service?) {
        self.store = store
        self.existing = existing
        _name = State(initialValue: existing?.name ?? "")
        _priceText = State(initialValue: existing != nil ? String(Int(existing!.price)) : "800")
        _durationMinutes = State(initialValue: existing?.durationMinutes ?? 90)
    }

    var body: some View {
        NavigationView {
            Form {
                TextField("Назва послуги", text: $name)
                TextField("Ціна (₴)", text: $priceText)
                    .keyboardType(.decimalPad)
                Stepper("Тривалість: \(durationMinutes) хв", value: $durationMinutes, in: 15...360, step: 15)

                if let existing = existing {
                    Section {
                        Button("Видалити послугу", role: .destructive) {
                            store.deleteService(existing)
                            dismiss()
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .navigationTitle(existing == nil ? "Нова послуга" : "Редагувати послугу")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") {
                        let price = Double(
                            priceText
                                .replacingOccurrences(of: " ", with: "")
                                .replacingOccurrences(of: ",", with: ".")
                        ) ?? 0
                        if let existing = existing {
                            store.updateService(Service(id: existing.id, name: name, price: price, durationMinutes: durationMinutes))
                        } else {
                            store.addService(name: name, price: price, durationMinutes: durationMinutes)
                        }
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

struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
