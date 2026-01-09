//
//  EditOutfitView.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI
import SwiftData

struct EditOutfitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.currentUser) private var currentUser
    
    @Query private var allItems: [ClothingItem]
    
    let date: Date
    let outfit: DailyOutfit?
    
    // 过滤当前用户的衣物
    private var userItems: [ClothingItem] {
        guard let user = currentUser else { return [] }
        return allItems.filter { $0.user?.id == user.id }
    }
    
    @State private var selectedItems: Set<ClothingItem> = []
    @State private var occasion: OutfitOccasion?
    @State private var mood = ""
    @State private var weatherInfo = ""
    
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationStack {
            Form {
                // 日期信息
                Section {
                    HStack {
                        Text("日期")
                        Spacer()
                        Text(date.formatted(.dateTime.year().month().day()))
                            .foregroundStyle(.secondary)
                    }
                }
                
                // 衣物选择
                Section("选择衣物") {
                    if userItems.isEmpty {
                        ContentUnavailableView(
                            "暂无衣物",
                            systemImage: "tshirt",
                            description: Text("请先在衣橱中添加衣物")
                        )
                    } else {
                        ForEach(userItems) { item in
                            ClothingSelectionRow(
                                item: item,
                                isSelected: selectedItems.contains(item)
                            )
                            .contentShape(Rectangle())
                            .onTapGesture {
                                toggleSelection(item)
                            }
                        }
                    }
                }
                
                // 场景选择
                Section("场景") {
                    Picker("场景", selection: $occasion) {
                        Text("未选择").tag(nil as OutfitOccasion?)
                        ForEach(OutfitOccasion.allCases, id: \.self) { occasion in
                            Text(occasion.displayName).tag(occasion as OutfitOccasion?)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                // 心情
                Section("心情") {
                    TextField("心情", text: $mood)
                }
                
                // 天气
                Section("天气") {
                    TextField("天气", text: $weatherInfo)
                }
            }
            .navigationTitle(outfit == nil ? "添加穿搭" : "编辑穿搭")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveOutfit()
                    }
                    .disabled(selectedItems.isEmpty)
                }
                
                if outfit != nil {
                    ToolbarItem(placement: .destructiveAction) {
                        Button("删除", role: .destructive) {
                            deleteOutfit()
                        }
                    }
                }
            }
            .alert("提示", isPresented: $showingAlert) {
                Button("确定", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
            .onAppear {
                loadOutfitData()
            }
        }
    }
    
    private func toggleSelection(_ item: ClothingItem) {
        if selectedItems.contains(item) {
            selectedItems.remove(item)
        } else {
            selectedItems.insert(item)
        }
    }
    
    private func loadOutfitData() {
        if let outfit = outfit {
            selectedItems = Set(outfit.items ?? [])
            occasion = outfit.occasion
            mood = outfit.mood ?? ""
            weatherInfo = outfit.weatherInfo ?? ""
        }
    }
    
    private func saveOutfit() {
        guard !selectedItems.isEmpty else {
            alertMessage = "请至少选择一件衣物"
            showingAlert = true
            return
        }
        
        if let existingOutfit = outfit {
            // 更新现有穿搭
            existingOutfit.items = Array(selectedItems)
            existingOutfit.occasion = occasion
            existingOutfit.mood = mood.isEmpty ? nil : mood
            existingOutfit.weatherInfo = weatherInfo.isEmpty ? nil : weatherInfo
        } else {
            // 创建新穿搭
            let newOutfit = DailyOutfit(
                date: date,
                items: Array(selectedItems),
                occasion: occasion,
                mood: mood.isEmpty ? nil : mood,
                weatherInfo: weatherInfo.isEmpty ? nil : weatherInfo,
                user: currentUser
            )
            modelContext.insert(newOutfit)
        }
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            alertMessage = "保存失败: \(error.localizedDescription)"
            showingAlert = true
        }
    }
    
    private func deleteOutfit() {
        guard let outfit = outfit else { return }
        
        modelContext.delete(outfit)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            alertMessage = "删除失败: \(error.localizedDescription)"
            showingAlert = true
        }
    }
}

// MARK: - 衣物选择行
struct ClothingSelectionRow: View {
    let item: ClothingItem
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // 缩略图
            if let image = ImageSaver.shared.loadImage(filename: item.imagePath) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 50, height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.systemGray5))
                    .frame(width: 50, height: 50)
            }
            
            // 信息
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.body)
                
                Text(item.category.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // 选中标记
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.accentColor)
                    .font(.title3)
            } else {
                Image(systemName: "circle")
                    .foregroundStyle(.secondary)
                    .font(.title3)
            }
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: UserProfile.self, ClothingItem.self, DailyOutfit.self, configurations: config)
    let user = UserProfile(name: "Demo")
    container.mainContext.insert(user)
    
    return EditOutfitView(date: Date(), outfit: nil)
        .modelContainer(container)
        .environment(\.currentUser, user)
}
