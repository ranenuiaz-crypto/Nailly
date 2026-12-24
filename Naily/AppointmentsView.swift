import SwiftUI

struct AppointmentsView: View {
    @ObservedObject var store: NaillyStore
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Calendar Header
                VStack(spacing: 12) {
                    HStack {
                        Text("< Грудень 2026 р. >").font(.headline).foregroundColor(.appTextPrimary)
                        Spacer()
                        Button("Сьогодні") {
                            // Logic to scroll to today or select today
                        }.foregroundColor(.appAccentGold)
                        Image(systemName: "calendar").foregroundColor(.appAccentPink)
                    }
                    HStack {
                        ForEach(["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Нд"], id: \.self) { day in
                            VStack {
                                Text(day).font(.caption2).foregroundColor(.appTextSecondary)
                                Text("24").padding(8).background(Color.appAccentPink).clipShape(Circle()).foregroundColor(.white)
                            }.frame(maxWidth: .infinity)
                        }
                    }
                }
                .padding().background(Color.white).cornerRadius(22).overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.cardBorder, lineWidth: 1)).padding()

                // Summary
                HStack {
                    VStack(alignment: .leading) {
                        Text("Сьогодні, Чт, 24 Грудня").font(.subheadline).bold().foregroundColor(.appTextPrimary)
                        Text("\(store.appointments.filter { Calendar.current.isDateInToday($0.date) }.count) записи • \(Int(store.appointments.filter { Calendar.current.isDateInToday($0.date) }.reduce(0) { $0 + $1.price })) ₴").font(.caption).foregroundColor(.appTextSecondary)
                    }
                    Spacer()
                    Text("Оплачено").foregroundColor(.appGreen).font(.caption.bold())
                }
                .padding().background(Color.white).cornerRadius(18).overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.appAccentGold, lineWidth: 1)).padding(.horizontal)

                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(store.appointments.filter { Calendar.current.isDateInToday($0.date) }) { appointment in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(store.clients.first(where: { $0.id == appointment.clientId })?.name ?? "Гість")
                                        .font(.headline)
                                    Text(appointment.service)
                                        .font(.caption)
                                        .foregroundColor(.appTextSecondary)
                                }
                                Spacer()
                                Text("\(Int(appointment.price)) ₴")
                                    .foregroundColor(appointment.isPaid ? .appGreen : .appTextPrimary)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Записи")
            .navigationBarHidden(true)
        }
    }
}
