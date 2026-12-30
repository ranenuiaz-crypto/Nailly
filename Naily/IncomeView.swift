import SwiftUI

struct IncomeView: View {
    @ObservedObject var store: NaillyStore
    @State private var period = "Місяць"
    @State private var chartMode = "По днях"
    @State private var newShoppingText = ""
    @State private var showAddExpense = false

    private let periods = ["День", "Тиждень", "Місяць", "Все"]

    private func isInPeriod(_ date: Date) -> Bool {
        let cal = Calendar.current
        let now = Date()
        switch period {
        case "День": return cal.isDate(date, inSameDayAs: now)
        case "Тиждень": return cal.isDate(date, equalTo: now, toGranularity: .weekOfYear)
        case "Місяць": return cal.isDate(date, equalTo: now, toGranularity: .month)
        default: return true
        }
    }

    private var periodAppointments: [Appointment] {
        store.appointments.filter { isInPeriod($0.date) && $0.status != .cancelled }
    }

    private var completedApps: [Appointment] {
        periodAppointments.filter { $0.status == .completed || $0.isPaid }
    }

    private var scheduledApps: [Appointment] {
        periodAppointments.filter { $0.status == .scheduled && !$0.isPaid }
    }

    private var periodExpenses: [Expense] {
        store.expenses.filter { isInPeriod($0.date) }.sorted { $0.date > $1.date }
    }

    private var earnedTotal: Double { completedApps.reduce(0) { $0 + $1.price } }
    private var expectedTotal: Double { scheduledApps.reduce(0) { $0 + $1.price } }
    private var expensesTotal: Double { periodExpenses.reduce(0) { $0 + $1.amount } }
    private var netProfit: Double { earnedTotal - expensesTotal }
    private var averageCheck: Double { completedApps.isEmpty ? 0 : earnedTotal / Double(completedApps.count) }
    private var cardTotal: Double { completedApps.filter { $0.paymentMethod == .card }.reduce(0) { $0 + $1.price } }
    private var cashTotal: Double { completedApps.filter { $0.paymentMethod == .cash }.reduce(0) { $0 + $1.price } }

    private var serviceBreakdown: [(name: String, count: Int, total: Double)] {
        let grouped = Dictionary(grouping: periodAppointments, by: { $0.service })
        return grouped
            .map { key, list in (name: key, count: list.count, total: list.reduce(0) { $0 + $1.price }) }
            .sorted { $0.total > $1.total }
    }

    private var dailyChartData: [(label: String, completed: Double, scheduled: Double)] {
        let cal = Calendar.current
        let df = DateFormatter()
        df.dateFormat = "dd.MM"
        let grouped = Dictionary(grouping: periodAppointments, by: { cal.startOfDay(for: $0.date) })
        let sortedDays = grouped.keys.sorted().suffix(9)
        return sortedDays.map { day in
            let list = grouped[day] ?? []
            let comp = list.filter { $0.status == .completed || $0.isPaid }.reduce(0) { $0 + $1.price }
            let sched = list.filter { $0.status == .scheduled && !$0.isPaid }.reduce(0) { $0 + $1.price }
            return (label: df.string(from: day), completed: comp, scheduled: sched)
        }
    }

    private var isBurgundy: Bool {
        ThemeManager.shared.current == .burgundy
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                // 1. Period Picker
                HStack(spacing: 6) {
                    ForEach(periods, id: \.self) { p in
                        let active = period == p
                        Button {
                            period = p
                        } label: {
                            Text(p)
                                .font(.caption.weight(active ? .bold : .semibold))
                                .foregroundColor(active ? .white : (isBurgundy ? Color.appTextSecondary : Color.appTextPrimary))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(
                                            active
                                                ? (isBurgundy ? Color(red: 56/255, green: 26/255, blue: 38/255) : Color.appAccentPink)
                                                : Color.clear
                                        )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(
                                            (active && isBurgundy) ? Color.appAccentPink.opacity(0.85) : Color.clear,
                                            lineWidth: 1.2
                                        )
                                )
                                .shadow(
                                    color: (active && isBurgundy) ? Color.appAccentPink.opacity(0.32) : .clear,
                                    radius: 6, x: 0, y: 0
                                )
                        }
                    }
                }
                .padding(4)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.appCardSurface))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.cardBorder, lineWidth: 1))
                .padding(.horizontal, 16)

                // 2. KPI Cards (2 top + full-width Net Profit gold card)
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        KPICard(
                            title: "ЗАРОБЛЕНО (ФАКТ)",
                            value: earnedTotal.uahString,
                            sub: "\(completedApps.count) виконаних візитів",
                            color: .appGreenText
                        )
                        KPICard(
                            title: "ОЧІКУЄТЬСЯ",
                            value: expectedTotal.uahString,
                            sub: "\(scheduledApps.count) запланованих",
                            color: isBurgundy ? .appAccentGold : .appAccentGoldText
                        )
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("ЧИСТИЙ ПРИБУТОК")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.appAccentGoldText)
                        Text(netProfit.uahString)
                            .font(.title2.weight(.bold))
                            .foregroundColor(netProfit >= 0 ? .appGreenText : .appOverlapRed)
                        Text("Витрати: \(expensesTotal.uahString) • Сер. чек: \(averageCheck.uahString)")
                            .font(.caption)
                            .foregroundColor(.appTextSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        if cardTotal > 0 || cashTotal > 0 {
                            Text("💳 \(Int(cardTotal)) ₴ • 💵 \(Int(cashTotal)) ₴")
                                .font(.caption2.weight(.medium))
                                .foregroundColor(.appTextSecondary.opacity(0.9))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .appCard(isGold: true, cornerRadius: 18)
                }
                .padding(.horizontal, 16)

                // 3. Dynamics Chart
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Динаміка доходу")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.appTextPrimary)
                        Spacer()
                        HStack(spacing: 4) {
                            ForEach(["По днях", "По послугах"], id: \.self) { m in
                                let active = chartMode == m
                                Button(m) { chartMode = m }
                                    .font(.caption2.weight(.semibold))
                                    .foregroundColor(
                                        active
                                            ? (isBurgundy ? Color(red: 24/255, green: 11/255, blue: 16/255) : .white)
                                            : Color.appTextSecondary
                                    )
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(
                                        Capsule().fill(
                                            active
                                                ? (isBurgundy ? Color.appAccentGold : Color.appTextPrimary)
                                                : Color.appBackground
                                        )
                                    )
                            }
                        }
                    }

                    if chartMode == "По днях" {
                        if dailyChartData.isEmpty {
                            Text("Немає даних за вибраний період.")
                                .font(.caption)
                                .foregroundColor(.appTextSecondary)
                                .frame(maxWidth: .infinity, minHeight: 110)
                        } else {
                            let maxVal = max(dailyChartData.map { $0.completed + $0.scheduled }.max() ?? 1, 1)
                            HStack(alignment: .bottom, spacing: 8) {
                                ForEach(Array(dailyChartData.enumerated()), id: \.offset) { _, bar in
                                    let total = bar.completed + bar.scheduled
                                    let isCompletedDominant = bar.completed >= bar.scheduled && bar.completed > 0
                                    VStack(spacing: 4) {
                                        Text("\(Int(total.rounded()))")
                                            .font(.system(size: 9, weight: .semibold))
                                            .foregroundColor(.appTextSecondary)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.75)

                                        let h = max(CGFloat(total / maxVal) * 100, 6)
                                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                                            .fill(
                                                isCompletedDominant
                                                    ? LinearGradient(
                                                        colors: [
                                                            isBurgundy ? Color(red: 224/255, green: 108/255, blue: 140/255) : Color.appAccentPink,
                                                            isBurgundy ? Color(red: 168/255, green: 62/255, blue: 94/255) : Color.appAccentPink.opacity(0.8)
                                                        ],
                                                        startPoint: .top,
                                                        endPoint: .bottom
                                                    )
                                                    : LinearGradient(
                                                        colors: [
                                                            isBurgundy ? Color.appAccentGold : Color.appOchre,
                                                            isBurgundy ? Color(red: 175/255, green: 128/255, blue: 56/255) : Color.appOchre.opacity(0.8)
                                                        ],
                                                        startPoint: .top,
                                                        endPoint: .bottom
                                                    )
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                                    .stroke(
                                                        isBurgundy
                                                            ? (isCompletedDominant ? Color(red: 242/255, green: 148/255, blue: 172/255).opacity(0.5) : Color.appAccentGold.opacity(0.6))
                                                            : Color.clear,
                                                        lineWidth: 0.8
                                                    )
                                            )
                                            .frame(height: h)

                                        Text(bar.label)
                                            .font(.system(size: 9, weight: .medium))
                                            .foregroundColor(.appTextSecondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                            .frame(height: 142, alignment: .bottom)

                            HStack(spacing: 14) {
                                HStack(spacing: 4) {
                                    RoundedRectangle(cornerRadius: 3).fill(isBurgundy ? Color(red: 214/255, green: 102/255, blue: 134/255) : Color.appAccentPink).frame(width: 10, height: 10)
                                    Text("Виконано").font(.caption2).foregroundColor(.appTextSecondary)
                                }
                                HStack(spacing: 4) {
                                    RoundedRectangle(cornerRadius: 3).fill(isBurgundy ? Color.appAccentGold : Color.appOchre).frame(width: 10, height: 10)
                                    Text("Заплановано").font(.caption2).foregroundColor(.appTextSecondary)
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        ServiceBreakdownRows(items: serviceBreakdown)
                    }
                }
                .padding(14)
                .appCard()
                .padding(.horizontal, 16)

                // 4. Expenses
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Витрати (матеріали, оренда)")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.appTextPrimary)
                        Spacer()
                        Button {
                            showAddExpense = true
                        } label: {
                            Text("+ Витрата")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(isBurgundy ? Color(red: 238/255, green: 175/255, blue: 190/255) : .appAccentPink)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 5)
                                .background(Capsule().fill(Color.appAccentPinkSoft))
                                .overlay(
                                    Capsule().stroke(
                                        isBurgundy ? Color.appAccentPink.opacity(0.45) : Color.clear,
                                        lineWidth: 1
                                    )
                                )
                        }
                    }

                    if periodExpenses.isEmpty {
                        Text("За цей період витрат немає.")
                            .font(.caption)
                            .foregroundColor(.appTextSecondary)
                    } else {
                        ForEach(periodExpenses) { exp in
                            HStack {
                                Text(exp.title)
                                    .font(.subheadline)
                                    .foregroundColor(.appTextPrimary)
                                Spacer()
                                Text("-\(exp.amount.uahString)")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(isBurgundy ? Color(red: 255/255, green: 118/255, blue: 118/255) : .red)
                                Button {
                                    store.deleteExpense(exp)
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.caption2)
                                        .foregroundColor(.appTextSecondary)
                                        .padding(4)
                                }
                            }
                        }
                    }
                }
                .padding(14)
                .appCard()
                .padding(.horizontal, 16)

                // 5. Income by Service
                if !serviceBreakdown.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Дохід по послугах")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.appTextPrimary)
                        ServiceBreakdownRows(items: serviceBreakdown)
                    }
                    .padding(14)
                    .appCard()
                    .padding(.horizontal, 16)
                }

                // 6. Shopping List (gold card)
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Список покупок (розхідники)", systemImage: "bag")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.appTextPrimary)
                        Spacer()
                        if store.shoppingList.contains(where: { $0.isChecked }) {
                            Button("Очистити куплені") {
                                store.clearCheckedShoppingItems()
                            }
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(.appTextSecondary)
                        }
                    }

                    HStack(spacing: 8) {
                        TextField("База, пилки, рукавички...", text: $newShoppingText)
                            .foregroundColor(.appTextPrimary)
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.appCardSurface))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.cardBorder, lineWidth: 1))

                        Button("Додати") {
                            store.addShoppingItem(title: newShoppingText)
                            newShoppingText = ""
                        }
                        .font(.caption.weight(.bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        .background(Capsule().fill(Color.appAccentPink))
                    }

                    ForEach(store.shoppingList) { item in
                        HStack(spacing: 10) {
                            Button {
                                store.toggleShoppingItem(item)
                            } label: {
                                Image(systemName: item.isChecked ? "checkmark.square.fill" : "square")
                                    .font(.title3)
                                    .foregroundColor(item.isChecked ? .appAccentPink : .appTextSecondary)
                            }
                            Text(item.title)
                                .font(.subheadline)
                                .strikethrough(item.isChecked)
                                .foregroundColor(item.isChecked ? .appTextSecondary : .appTextPrimary)
                            Spacer()
                            Button {
                                store.deleteShoppingItem(item)
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.caption)
                                    .foregroundColor(.appTextSecondary)
                                    .padding(4)
                            }
                        }
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.appCardSurface))
                    }
                }
                .padding(14)
                .appCard(isGold: true, cornerRadius: 20)
                .padding(.horizontal, 16)
            }
            .padding(.vertical, 14)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .sheet(isPresented: $showAddExpense) {
            AddExpenseSheet(store: store)
        }
    }
}

struct ServiceBreakdownRows: View {
    let items: [(name: String, count: Int, total: Double)]

    var body: some View {
        let maxVal = max(items.map { $0.total }.max() ?? 1, 1)
        VStack(spacing: 10) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("\(item.name) ")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.appTextPrimary)
                        + Text("(\(item.count))")
                            .font(.caption)
                            .foregroundColor(.appTextSecondary)
                        Spacer()
                        Text(item.total.uahString)
                            .font(.caption.weight(.bold))
                            .foregroundColor(.appTextPrimary)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.appAccentPinkSoft).frame(height: 6)
                            Capsule()
                                .fill(Color.appAccentPink)
                                .frame(width: max(geo.size.width * CGFloat(item.total / maxVal), 8), height: 6)
                        }
                    }
                    .frame(height: 6)
                }
            }
        }
    }
}

struct KPICard: View {
    let title: String
    let value: String
    let sub: String
    let color: Color
    var isGold: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundColor(isGold ? .appAccentGoldText : .appTextSecondary)
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundColor(color)
            Text(sub)
                .font(.caption2)
                .foregroundColor(.appTextSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .appCard(isGold: isGold, cornerRadius: 18)
    }
}

struct AddExpenseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: NaillyStore
    @State private var title = ""
    @State private var amountText = ""
    @State private var date = Date()

    var body: some View {
        NavigationView {
            Form {
                TextField("Назва (напр. База, Оренда)", text: $title)
                TextField("Сума (₴)", text: $amountText)
                    .keyboardType(.decimalPad)
                DatePicker("Дата", selection: $date, displayedComponents: .date).environment(\.locale, Locale(identifier: "uk_UA")).tint(ThemeManager.shared.current.accent)
            }
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
            .navigationTitle("Нова витрата")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Додати") {
                        let amount = Double(
                            amountText
                                .replacingOccurrences(of: " ", with: "")
                                .replacingOccurrences(of: ",", with: ".")
                        ) ?? 0
                        store.addExpense(title: title, amount: amount, date: date)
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
