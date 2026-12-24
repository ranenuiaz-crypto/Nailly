import SwiftUI

struct ContentView: View {
    @StateObject private var store = NaillyStore()
    
    var body: some View {
        TabView {
            AppointmentsView(store: store)
                .tabItem {
                    Label("Записи", systemImage: "calendar")
                }
            
            ClientsView(store: store)
                .tabItem {
                    Label("Клієнти", systemImage: "person.2")
                }
            
            IncomeView(store: store)
                .tabItem {
                    Label("Дохід", systemImage: "chart.bar")
                }
            
            SettingsView(store: store)
                .tabItem {
                    Label("Ще", systemImage: "ellipsis")
                }
        }
        .accentColor(.appAccentPink)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
