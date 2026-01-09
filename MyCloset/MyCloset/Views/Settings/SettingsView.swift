//
//  SettingsView.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.currentUser) private var currentUser
    
    @Query private var allItems: [ClothingItem]
    @Query private var allOutfits: [DailyOutfit]
    
    var onLogout: (() -> Void)?
    @State private var showingEditProfile = false
    
    // Filtered items
    private var items: [ClothingItem] {
        guard let userId = currentUser?.id else { return [] }
        return allItems.filter { $0.user?.id == userId }
    }
    
    private var outfits: [DailyOutfit] {
        guard let userId = currentUser?.id else { return [] }
        return allOutfits.filter { $0.user?.id == userId }
    }
    
    private var totalItems: Int {
        items.count
    }
    
    private var totalSpent: Double {
        items.reduce(0) { $0 + $1.price }
    }
    
    private var totalOutfits: Int {
        outfits.count
    }
    
    private var itemsByCategory: [(ClothingCategory, Int)] {
        var counts: [ClothingCategory: Int] = [:]
        for item in items {
            counts[item.category, default: 0] += 1
        }
        return counts.sorted { $0.value > $1.value }
    }
    
    var body: some View {
        NavigationStack {
            List {
                // 用户信息
                if let user = currentUser {
                    Section {
                        HStack(spacing: 16) {
                            if let path = user.avatarPath,
                               let image = ImageSaver.shared.loadImage(filename: path) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.circle.fill")
                                    .resizable()
                                    .foregroundStyle(.gray)
                                    .frame(width: 60, height: 60)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.name)
                                    .font(.headline)
                                HStack(spacing: 8) {
                                    Text("\(user.age)岁")
                                    Text("•")
                                    Text("\(String(format: "%.0f", user.height))cm")
                                    Text("•")
                                    Text("\(String(format: "%.1f", user.weight))kg")
                                }
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                
                                // BMI 计算
                                let bmi = user.weight / pow(user.height / 100, 2)
                                let bmiStatus = getBMIStatus(bmi)
                                HStack(spacing: 4) {
                                    Text("BMI: \(String(format: "%.1f", bmi))")
                                    Text("(\(bmiStatus))")
                                }
                                .font(.caption)
                                .foregroundStyle(getBMIColor(bmi))
                            }
                        }
                        .padding(.vertical, 8)
                        
                        Button {
                            showingEditProfile = true
                        } label: {
                            Text("编辑个人资料")
                        }
                    } header: {
                        Text("当前用户")
                    }
                }
                
                // 统计概览
                Section("统计概览") {
                    StatRow(
                        icon: "tshirt.fill",
                        label: "衣物总数",
                        value: "\(totalItems) 件",
                        color: .blue
                    )
                    
                    StatRow(
                        icon: "yensign.circle.fill",
                        label: "总花费",
                        value: "¥\(String(format: "%.2f", totalSpent))",
                        color: .green
                    )
                    
                    StatRow(
                        icon: "calendar.circle.fill",
                        label: "穿搭记录",
                        value: "\(totalOutfits) 天",
                        color: .orange
                    )
                    
                    if totalItems > 0 {
                        StatRow(
                            icon: "chart.bar.fill",
                            label: "平均单价",
                            value: "¥\(String(format: "%.2f", totalSpent / Double(totalItems)))",
                            color: .purple
                        )
                    }
                }
                
                // 分类统计
                if !itemsByCategory.isEmpty {
                    Section("分类统计") {
                        ForEach(itemsByCategory, id: \.0) { category, count in
                            HStack {
                                Text(category.displayName)
                                    .font(.body)
                                
                                Spacer()
                                
                                Text("\(count) 件")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                
                                // 百分比
                                Text("(\(Int(Double(count) / Double(totalItems) * 100))%)")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                }
                
                // 关于
                Section("关于") {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        Text("开发者")
                        Spacer()
                        Text("MyCloset Team")
                            .foregroundStyle(.secondary)
                    }
                }
                
                // 数据管理
                Section("账户操作") {
                    Button(role: .destructive) {
                        onLogout?()
                    } label: {
                        Label("切换用户 / 登出", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle("设置")
            .sheet(isPresented: $showingEditProfile) {
                if let user = currentUser {
                    NavigationStack {
                        UserProfileEditView(user: user)
                    }
                }
            }
        }
    }
    
    // MARK: - BMI 辅助函数
    private func getBMIStatus(_ bmi: Double) -> String {
        switch bmi {
        case ..<18.5:
            return "偏瘦"
        case 18.5..<24:
            return "正常"
        case 24..<28:
            return "偏胖"
        default:
            return "肥胖"
        }
    }
    
    private func getBMIColor(_ bmi: Double) -> Color {
        switch bmi {
        case ..<18.5:
            return .blue
        case 18.5..<24:
            return .green
        case 24..<28:
            return .orange
        default:
            return .red
        }
    }
}

// MARK: - 统计行
struct StatRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Text(value)
                    .font(.title3)
                    .fontWeight(.semibold)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: UserProfile.self, ClothingItem.self, DailyOutfit.self, configurations: config)
    let user = UserProfile(name: "Demo", age: 25, height: 170, weight: 60)
    container.mainContext.insert(user)
    
    return SettingsView()
        .modelContainer(container)
        .environment(\.currentUser, user)
}
