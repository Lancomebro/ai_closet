//
//  DayOutfitView.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI
import SwiftData

struct DayOutfitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.currentUser) private var currentUser
    @Query private var allOutfits: [DailyOutfit]
    
    let selectedDate: Date
    
    @State private var showingEditSheet = false
    
    private var outfit: DailyOutfit? {
        allOutfits.first { outfit in
            Calendar.current.isDate(outfit.date, inSameDayAs: selectedDate) &&
            outfit.user?.id == currentUser?.id
        }
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }
    
    private var isFuture: Bool {
        selectedDate > Date.now
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // 日期标题
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(selectedDate.formatted(.dateTime.month().day()))
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text(selectedDate.formatted(.dateTime.weekday(.wide)))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    if isToday {
                        Text("今天")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Color.accentColor))
                    } else if isFuture {
                        Text("计划")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Color.orange))
                    }
                }
                
                if let outfit = outfit {
                    // 已有穿搭
                    OutfitContentView(outfit: outfit)
                    
                    Button {
                        showingEditSheet = true
                    } label: {
                        Label("编辑穿搭", systemImage: "pencil")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                } else {
                    // 无穿搭
                    ContentUnavailableView(
                        "暂无穿搭",
                        systemImage: "tshirt",
                        description: Text("点击下方按钮添加穿搭")
                    )
                    .frame(height: 200)
                    
                    Button {
                        showingEditSheet = true
                    } label: {
                        Label("添加穿搭", systemImage: "plus")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            .padding()
        }
        .sheet(isPresented: $showingEditSheet) {
            EditOutfitView(date: selectedDate, outfit: outfit)
        }
    }
}

// MARK: - 穿搭内容视图
struct OutfitContentView: View {
    let outfit: DailyOutfit
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 衣物列表
            if let items = outfit.items, !items.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("衣物")
                        .font(.headline)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        ForEach(items) { item in
                            VStack(spacing: 6) {
                                if let image = ImageSaver.shared.loadImage(filename: item.imagePath) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 80, height: 80)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                } else {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color(.systemGray5))
                                        .frame(width: 80, height: 80)
                                }
                                
                                Text(item.name)
                                    .font(.caption)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
            }
            
            // 场景
            if let occasion = outfit.occasion {
                InfoRow(label: "场景", value: occasion.displayName, icon: "calendar")
            }
            
            // 心情
            if let mood = outfit.mood, !mood.isEmpty {
                InfoRow(label: "心情", value: mood, icon: "face.smiling")
            }
            
            // 天气
            if let weather = outfit.weatherInfo, !weather.isEmpty {
                InfoRow(label: "天气", value: weather, icon: "cloud.sun")
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - 信息行
struct InfoRow: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 24)
            
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 60, alignment: .leading)
            
            Text(value)
                .font(.body)
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: UserProfile.self, ClothingItem.self, DailyOutfit.self, configurations: config)
    let user = UserProfile(name: "Demo")
    container.mainContext.insert(user)
    
    return DayOutfitView(selectedDate: Date())
        .modelContainer(container)
        .environment(\.currentUser, user)
}
