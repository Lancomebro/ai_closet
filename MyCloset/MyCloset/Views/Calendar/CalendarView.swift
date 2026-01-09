//
//  CalendarView.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.currentUser) private var currentUser
    @Query private var allOutfits: [DailyOutfit]
    
    @State private var selectedDate = Date()
    @State private var currentMonth = Date()
    
    // 过滤当前用户的穿搭记录
    private var outfits: [DailyOutfit] {
        guard let user = currentUser else { return [] }
        return allOutfits.filter { $0.user?.id == user.id }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 月份选择器
                MonthPickerView(currentMonth: $currentMonth)
                    .padding()
                
                // 日历网格
                CalendarGridView(
                    currentMonth: currentMonth,
                    selectedDate: $selectedDate,
                    outfits: outfits
                )
                
                Divider()
                
                // 当日穿搭详情
                DayOutfitView(selectedDate: selectedDate)
            }
            .navigationTitle("穿搭")
        }
    }
}

// MARK: - 月份选择器
struct MonthPickerView: View {
    @Binding var currentMonth: Date
    
    var body: some View {
        HStack {
            Button {
                changeMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3)
            }
            
            Spacer()
            
            Text(currentMonth.formatted(.dateTime.year().month(.wide)))
                .font(.headline)
            
            Spacer()
            
            Button {
                changeMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.title3)
            }
        }
    }
    
    private func changeMonth(by value: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: value, to: currentMonth) {
            currentMonth = newMonth
        }
    }
}

// MARK: - 日历网格
struct CalendarGridView: View {
    let currentMonth: Date
    @Binding var selectedDate: Date
    let outfits: [DailyOutfit]
    
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    private let weekdays = ["日", "一", "二", "三", "四", "五", "六"]
    
    var body: some View {
        VStack(spacing: 8) {
            // 星期标题
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal)
            
            // 日期网格
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(getDaysInMonth(), id: \.self) { date in
                    if let date = date {
                        DayCell(
                            date: date,
                            isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                            hasOutfit: hasOutfit(for: date)
                        )
                        .onTapGesture {
                            selectedDate = date
                        }
                    } else {
                        Color.clear
                            .frame(height: 44)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    private func getDaysInMonth() -> [Date?] {
        var days: [Date?] = []
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        guard let firstDayOfMonth = calendar.date(from: components) else { return [] }
        
        let range = calendar.range(of: .day, in: .month, for: firstDayOfMonth)!
        let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth)
        
        // 添加空白日期
        for _ in 1..<firstWeekday {
            days.append(nil)
        }
        
        // 添加实际日期
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth) {
                days.append(date)
            }
        }
        
        return days
    }
    
    private func hasOutfit(for date: Date) -> Bool {
        outfits.contains { outfit in
            Calendar.current.isDate(outfit.date, inSameDayAs: date)
        }
    }
}

// MARK: - 日期单元格
struct DayCell: View {
    let date: Date
    let isSelected: Bool
    let hasOutfit: Bool
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.subheadline)
                .fontWeight(isSelected ? .bold : .regular)
                .foregroundStyle(isSelected ? .white : (isToday ? .accentColor : .primary))
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(isSelected ? Color.accentColor : (isToday ? Color.accentColor.opacity(0.1) : Color.clear))
                )
            
            // 穿搭标记
            if hasOutfit {
                Circle()
                    .fill(isSelected ? .white : .accentColor)
                    .frame(width: 4, height: 4)
            } else {
                Color.clear
                    .frame(width: 4, height: 4)
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: UserProfile.self, ClothingItem.self, DailyOutfit.self, configurations: config)
    let user = UserProfile(name: "Demo")
    container.mainContext.insert(user)
    
    return CalendarView()
        .modelContainer(container)
        .environment(\.currentUser, user)
}
