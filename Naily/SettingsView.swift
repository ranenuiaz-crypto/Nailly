import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: NaillyStore
    @State private var masterName: String
    @State private var masterAddress: String
    @State private var masterInstagram: String
    @State private var reminderTemplate: String

    init(store: NaillyStore) {
        self.store = store
        _masterName = State(initialValue: store.masterName)
        _masterAddress = State(initialValue: store.masterAddress)
        _masterInstagram = State(initialValue: store.masterInstagram)
        _reminderTemplate = State(initialValue: store.reminderTemplate)
    }

    var body: some View {
        NavigationView {
            Form {
                Section("Профіль майстра") {
                    TextField("Назва", text: $masterName)
                    TextField("Адреса", text: $masterAddress)
                    TextField("Instagram (без @)", text: $masterInstagram)
                    Button("Зберегти профіль") {
                        store.saveProfile(name: masterName, address: masterAddress, instagram: masterInstagram)
                    }.foregroundColor(.appAccentPink)
                }
                
                Section("Шаблон нагадування") {
                    TextEditor(text: $reminderTemplate).frame(height: 100)
                    HStack { 
                        Button("Стандартний") {
                            store.resetReminderTemplate()
                            reminderTemplate = store.reminderTemplate
                        }.font(.caption)
                        Spacer()
                        Button("Зберегти") {
                            store.reminderTemplate = reminderTemplate
                        }.bold() 
                    }.foregroundColor(.appAccentPink)
                }
                
                Section("Прайс-лист") {
                    ForEach(store.services) { service in
                        HStack {
                            Text(service.name)
                            Spacer()
                            Text("\(Int(service.price)) ₴")
                        }
                    }
                    Button("+ Послуга") {
                        store.addService(name: "Нова послуга", price: 500)
                    }.foregroundColor(.appAccentPink)
                }
                
                Section {
                    Toggle("Звукове нагадування", isOn: $store.enableSound)
                    Picker("Час нагадування", selection: $store.reminderMinutes) {
                        ForEach([15, 30, 60], id: \.self) { Text("\($0) хв").tag($0) }
                    }
                    HStack { 
                        Button("Перевірити") {
                            store.testSound()
                        }.font(.caption)
                        Spacer()
                        Button("Тест") {
                            store.testSound()
                        }.font(.caption) 
                    }.foregroundColor(.appAccentGold)
                } header: { Text("Налаштування").foregroundColor(.appAccentGold) }

                Section("Дані") {
                    Button("Скачати копію (JSON)") {
                        // TODO: Implement export
                    }.foregroundColor(.appAccentPink)
                    Button("Відновити з JSON") {
                        // TODO: Implement import
                    }.foregroundColor(.appAccentPink)
                    Button("Скинути до демо-даних", role: .destructive) {
                        store.resetToDemoData()
                    }.foregroundColor(.red)
                }
            }
            .navigationTitle("Налаштування")
        }
    }
}
