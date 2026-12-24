import SwiftUI

struct Appointment: Identifiable {
    let id = UUID()
    let time: String
    let client: String
    let service: String
    let price: String
}

struct ContentView: View {
    @State private var appointments = [
        Appointment(time: "10:00", client: "Олена Коваль", service: "Комбі манікюр + гель-лак", price: "650 ₴"),
        Appointment(time: "12:30", client: "Марія Ткачук", service: "Нарощування + френч", price: "950 ₴"),
        Appointment(time: "15:00", client: "Анна Мельник", service: "Корекція + дизайн", price: "750 ₴")
    ]
    
    let accentPink = Color(red: 0.89, green: 0.45, blue: 0.62)
    let softGold = Color(red: 0.83, green: 0.69, blue: 0.35)
    let bgCream = Color(red: 0.99, green: 0.96, blue: 0.97)
    
    var body: some View {
        NavigationView {
            ZStack {
                bgCream.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Сьогодні")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text("\(appointments.count) записи")
                                    .font(.title2.bold())
                                    .foregroundColor(.primary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 6) {
                                Text("Очікуваний дохід")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text("2 350 ₴")
                                    .font(.title2.bold())
                                    .foregroundColor(softGold)
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: accentPink.opacity(0.12), radius: 10, x: 0, y: 4)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Графік на день")
                                .font(.headline)
                                .padding(.horizontal, 4)
                            
                            ForEach(appointments) { item in
                                HStack(spacing: 14) {
                                    Text(item.time)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .frame(width: 64, height: 40)
                                        .background(accentPink)
                                        .cornerRadius(12)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.client)
                                            .font(.headline)
                                        Text(item.service)
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Text(item.price)
                                        .font(.subheadline.bold())
                                        .foregroundColor(softGold)
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(16)
                                .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Nailly ✨")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        appointments.append(
                            Appointment(time: "17:30", client: "Нова клієнтка", service: "Манікюр + покриття", price: "600 ₴")
                        )
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(accentPink)
                    }
                }
            }
        }
    }
}
