import SwiftUI

struct ClientsView: View {
    @ObservedObject var store: NaillyStore
    
    var body: some View {
        NavigationView {
            VStack {
                Picker("Filter", selection: .constant(0)) {
                    Text("Всі").tag(0); Text("Корекція").tag(1); Text("Очікування").tag(2)
                }.pickerStyle(.segmented).padding()

                TextField("Пошук за ім'ям, телефоном чи @instagram...", text: .constant("")).padding(10).background(Color.white).cornerRadius(10).padding(.horizontal)

                HStack {
                    Button("+ Клієнт") {
                        let newClient = Client(name: "Новий Клієнт", phone: "", instagram: "", note: "")
                        store.clients.append(newClient)
                    }.padding().background(Color.appAccentPink).foregroundColor(.white).cornerRadius(20)
                    Spacer()
                    Button("↑ .vcf") {}.foregroundColor(.appTextSecondary)
                    Button("↓ .vcf") {}.foregroundColor(.appTextSecondary)
                }.padding()
                
                List {
                    ForEach(store.clients) { client in
                        HStack {
                            Circle().fill(Color.appBackground).frame(width: 40, height: 40).overlay(Text(String(client.name.prefix(2)).uppercased()).font(.caption).foregroundColor(.appTextPrimary))
                            VStack(alignment: .leading) {
                                Text(client.name).font(.headline).foregroundColor(.appTextPrimary)
                                Text("\(client.phone) @\(client.instagram)").font(.caption).foregroundColor(.appTextSecondary)
                            }
                            Spacer()
                            if let lastApp = store.appointments.filter({ $0.clientId == client.id }).last {
                                Text("\(Int(lastApp.price)) ₴").foregroundColor(.appGreen)
                            }
                        }
                    }
                    .onDelete { indexSet in
                        store.clients.remove(atOffsets: indexSet)
                    }
                }.listStyle(.plain)
            }
            .navigationTitle("Клієнти")
        }
    }
}
