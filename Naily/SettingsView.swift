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

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                // Theme selector
                VStack(alignment: .leading, spacing: 10) {
                    Label("Тема оформлення", systemImage: "paintpalette")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.appTextPrimary)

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
                                            .fill(active ? theme.accentSoft : theme.background)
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
                .padding(14)
                .appCard()
                .padding(.horizontal, 16)

                // Profile
                VStack(alignment: .leading, spacing: 10) {
                    Label("Профіль майстра", systemImage: "storefront")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.appTextPrimary)

                    fieldRow(title: "Ім'я / назва студії", text: $masterName)
                    fieldRow(title: "Адреса (підставляється в нагадування)", text: $masterAddress)
                    fieldRow(title: "Робочий Instagram (без @)", text: $masterInstagram)

                    Button("Зберегти профіль") {
                        store.saveProfile(name: masterName, address: masterAddress, instagram: masterInstagram)
                        masterInstagram = store.masterInstagram
                    }
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Color.appAccentPink))
                }
                .padding(14)
                .appCard()
                .padding(.horizontal, 16)

                // Reminder template
                VStack(alignment: .leading, spacing: 10) {
                    Label("Шаблон нагадування", systemImage: "text.bubble")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.appTextPrimary)

                    TextEditor(text: $reminderTemplate)
                        .frame(height: 100)
                        .padding(6)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.appBackground))
                        .foregroundColor(.appTextPrimary)

                    Text("Змінні: {ім'я}, {дата}, {час}, {послуга}, {ціна}, {адреса}")
                        .font(.caption2)
                        .foregroundColor(.appTextSecondary)

                    HStack(spacing: 10) {
                        Button("Зберегти шаблон") {
                            store.reminderTemplate = reminderTemplate
                            store.showToast("Шаблон збережено")
                        }
                        .font(.caption.weight(.bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color.appTextPrimary))

                        Button("Стандартний") {
                            store.resetReminderTemplate()
                            reminderTemplate = store.reminderTemplate
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appTextPrimary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color.white))
                        .overlay(Capsule().stroke(Color.cardBorder, lineWidth: 1))
                    }
                }
                .padding(14)
                .appCard()
                .padding(.horizontal, 16)

                // Price list
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Прайс-лист послуг", systemImage: "checklist")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.appTextPrimary)
                        Spacer()
                        Button("+ Послуга") {
                            showAddService = true
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appAccentPink)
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
                .padding(14)
                .appCard()
                .padding(.horizontal, 16)

                // Sound reminder card
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Звукове нагадування", systemImage: "bell.and.waves.left.and.right")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.appTextPrimary)
                        Spacer()
                        Toggle("", isOn: $store.enableSound)
                            .labelsHidden()
                            .tint(.appAccentPink)
                    }

                    HStack {
                        Text("Мелодія iOS")
                            .font(.caption)
                            .foregroundColor(.appTextSecondary)
                        Spacer()
                        Picker("Мелодія", selection: $store.selectedSoundId) {
                            ForEach(NaillyStore.iosSounds, id: \.id) { s in
                                Text(s.name).tag(s.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.appAccentPink)
                        .onChange(of: store.selectedSoundId) { newId in
                            store.previewSound(newId)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.cardBorder, lineWidth: 1))

                    HStack(spacing: 10) {
                        Picker("Нагадувати за", selection: $store.reminderMinutes) {
                            ForEach([15, 30, 60], id: \.self) { m in
                                Text("\(m) хв").tag(m)
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.cardBorder, lineWidth: 1))

                        Spacer()

                        Button {
                            store.testSound()
                        } label: {
                            Label("Тест сповіщення", systemImage: "bell.badge")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.appAccentGold)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(Color.white))
                                .overlay(Capsule().stroke(Color.appAccentGold.opacity(0.6), lineWidth: 1))
                        }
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
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
                    } else {
                        Text("Системні нагадування надходять зі стандартним звуком iOS. Переконайтеся, що на iPhone вимкнено беззвучний режим.")
                            .font(.caption2)
                            .foregroundColor(.appTextSecondary)
                    }
                }
                .padding(14)
                .appCard(isGold: true, cornerRadius: 20)
                .padding(.horizontal, 16)

                // Backup (optional)
                VStack(alignment: .leading, spacing: 10) {
                    Label("Резервна копія даних", systemImage: "shield.checkmark")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.appTextPrimary)

                    Text("Усі дані автоматично зберігаються в пам'яті телефону. Копія JSON потрібна лише для перенесення на інший телефон.")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)

                    HStack(spacing: 10) {
                        Button("Скачати копію") {
                            exportBackup()
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appTextPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color.white))
                        .overlay(Capsule().stroke(Color.cardBorder, lineWidth: 1))

                        Button("Відновити JSON") {
                            showFileImporter = true
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appTextPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color.white))
                        .overlay(Capsule().stroke(Color.cardBorder, lineWidth: 1))
                    }

                    Button("Скинути до демо-даних", role: .destructive) {
                        showResetConfirm = true
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
                }
                .padding(14)
                .appCard()
                .padding(.horizontal, 16)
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
            .navigationTitle(existing == nil ? "Нова послуга" : "Редагувати послугу")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") {
                        let price = Double(priceText.replacingOccurrences(of: ",", with: ".")) ?? 0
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
        .preferredColorScheme(.light)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
