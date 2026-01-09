//
//  ClosetView.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI
import SwiftData

struct ClosetView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.currentUser) private var currentUser
    @Query private var allItems: [ClothingItem]
    
    @State private var selectedCategory: ClothingCategory?
    @State private var showingAddSheet = false
    
    // 过滤当前用户的衣物
    private var items: [ClothingItem] {
        guard let user = currentUser else { return [] }
        return allItems.filter { $0.user?.id == user.id }
    }
    
    private var filteredItems: [ClothingItem] {
        if let category = selectedCategory {
            return items.filter { $0.category == category }
        }
        return items
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 分类筛选器
                CategoryFilterView(selectedCategory: $selectedCategory)
                    .padding(.vertical, 8)
                
                if filteredItems.isEmpty {
                    ContentUnavailableView(
                        "暂无衣物",
                        systemImage: "tshirt",
                        description: Text("点击右上角 + 添加衣物")
                    )
                } else {
                    ScrollView {
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 16),
                            GridItem(.flexible(), spacing: 16)
                        ], spacing: 16) {
                            ForEach(filteredItems) { item in
                                NavigationLink(destination: ClothingDetailView(item: item)) {
                                    ClothingItemCard(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("衣橱")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                NavigationStack {
                    AddClothingView()
                }
            }
        }
    }
}

// MARK: - 分类筛选视图
struct CategoryFilterView: View {
    @Binding var selectedCategory: ClothingCategory?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                FilterChip(
                    title: "全部",
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }
                
                ForEach(ClothingCategory.allCases, id: \.self) { category in
                    FilterChip(
                        title: category.displayName,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - 筛选芯片
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundStyle(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.accentColor : Color(.systemGray6))
                )
        }
    }
}

// MARK: - 衣物卡片
struct ClothingItemCard: View {
    let item: ClothingItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 图片
            if let image = ImageSaver.shared.loadImage(filename: item.imagePath) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray5))
                    .frame(height: 180)
                    .overlay {
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    }
            }
            
            // 名称
            Text(item.name)
                .font(.subheadline)
                .fontWeight(.medium)
                .lineLimit(2)
                .foregroundStyle(.primary)
            
            // 分类
            Text(item.category.displayName)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: UserProfile.self, ClothingItem.self, DailyOutfit.self, configurations: config)
    let user = UserProfile(name: "Demo")
    container.mainContext.insert(user)
    
    return ClosetView()
        .modelContainer(container)
        .environment(\.currentUser, user)
}
