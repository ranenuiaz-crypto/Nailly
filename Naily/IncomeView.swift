import SwiftUI

struct IncomeView: View {
    @ObservedObject var store: NaillyStore
    @State private var period = "Місяць"
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // 1. Period Picker
                    Picker("Period", selection: $period) {
                        ForEach(["День", "Тиждень", "Місяць", "Все"], id: \.self) { Text($0).tag($0) }
                    }.pickerStyle(.segmented).padding(.horizontal)
                    
                    // 2. 2x2 KPI Grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        KPICard(title: "ЗАРОБЛЕНО", value: "5400 ₴", sub: "12 записів", color: .appGreen)
                        KPICard(title: "ОЧІКУЄТЬСЯ", value: "2200 ₴", sub: "4 записи", color: .appOchre)
                        KPICard(title: "ЧИСТИЙ ПРИБУТОК", value: "4100 ₴", sub: "Витрати: 1300 ₴", color: .appAccentGold, isGold: true)
                        KPICard(title: "СЕРЕДНІЙ ЧЕК", value: "450 ₴", sub: "💳 3200 • 💵 2200", color: .appAccentPink)
                    }.padding(.horizontal)
                    
                    // 3. Dynamics
                    VStack(alignment: .leading) {
                        Text("Динаміка доходу").font(.headline).foregroundColor(.appTextPrimary)
                        HStack { Text("По днях").bold(); Text("По послугах").foregroundColor(.appTextSecondary) }
                        RoundedRectangle(cornerRadius: 12).fill(Color.appBackground).frame(height: 150)
                    }.padding().background(Color.white).cornerRadius(18).padding(.horizontal)
                    
                    // 4. Expenses
                    VStack {
                        HStack { Text("Витрати").font(.headline); Spacer(); Button("+ Витрата") {}.foregroundColor(.appAccentPink) }
                        HStack { Text("Оренда").foregroundColor(.appTextPrimary); Spacer(); Text("1000 ₴") }
                    }.padding().background(Color.white).cornerRadius(18).padding(.horizontal)
                    
                    // 6. Shopping List
                    VStack {
                        HStack { Text("Список покупок").font(.headline); Spacer(); Button("Очистити") {}.font(.caption) }
                        HStack { TextField("База, пилки, рукавички...", text: .constant("")); Button("Додати") {}.foregroundColor(.appAccentPink) }
                        ForEach(["Пилки 180", "База"], id: \.self) { item in
                            HStack { Image(systemName: "checkmark.circle").foregroundColor(.appAccentPink); Text(item).strikethrough(); Spacer(); Image(systemName: "xmark").foregroundColor(.appTextSecondary) }
                        }
                    }.padding().background(Color.white).cornerRadius(18).overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.appAccentGold, lineWidth: 1)).padding(.horizontal)
                }
                .padding(.top)
            }
            .navigationTitle("Дохід")
            .background(Color.appBackground.ignoresSafeArea())
        }
    }
}

struct KPICard: View {
    let title: String, value: String, sub: String, color: Color
    var isGold: Bool = false
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption2).foregroundColor(.appTextSecondary)
            Text(value).font(.title3.bold()).foregroundColor(isGold ? .appTextPrimary : color)
            Text(sub).font(.caption2).foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding().background(Color.white).cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(isGold ? Color.appAccentGold : Color.cardBorder, lineWidth: isGold ? 2 : 1))
    }
}
