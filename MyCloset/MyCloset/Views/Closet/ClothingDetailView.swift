//
//  ClothingDetailView.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI
import SwiftData

struct ClothingDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let item: ClothingItem
    
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 大图展示
                if let image = ImageSaver.shared.loadImage(filename: item.imagePath) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(radius: 5)
                } else {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.systemGray5))
                        .frame(height: 300)
                        .overlay {
                            Image(systemName: "photo")
                                .font(.system(size: 60))
                                .foregroundStyle(.secondary)
                        }
                }
                
                // 基本信息
                VStack(alignment: .leading, spacing: 16) {
                    DetailRow(label: "名称", value: item.name)
                    DetailRow(label: "分类", value: item.category.displayName)
                    DetailRow(label: "状态", value: item.status.displayName)
                    
                    if let brand = item.brand {
                        DetailRow(label: "品牌", value: brand)
                    }
                    
                    DetailRow(label: "价格", value: "¥\(String(format: "%.2f", item.price))")
                    DetailRow(label: "购买日期", value: item.purchaseDate.formatted(date: .long, time: .omitted))
                    
                    if let notes = item.notes {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("备注")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(notes)
                                .font(.body)
                        }
                    }
                    
                    // 穿搭记录
                    if let outfits = item.outfits, !outfits.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("穿搭记录")
                                .font(.headline)
                            Text("共穿过 \(outfits.count) 次")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
                // 操作按钮
                VStack(spacing: 12) {
                    Button {
                        showingEditSheet = true
                    } label: {
                        Label("编辑", systemImage: "pencil")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    Button(role: .destructive) {
                        showingDeleteAlert = true
                    } label: {
                        Label("删除", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.systemGray6))
                            .foregroundStyle(.red)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.horizontal)
            }
            .padding()
        }
        .navigationTitle("衣物详情")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingEditSheet) {
            EditClothingView(item: item)
        }
        .alert("确认删除", isPresented: $showingDeleteAlert) {
            Button("取消", role: .cancel) { }
            Button("删除", role: .destructive) {
                deleteItem()
            }
        } message: {
            Text("确定要删除这件衣物吗？此操作无法撤销。")
        }
    }
    
    private func deleteItem() {
        // 删除图片文件
        ImageSaver.shared.deleteImage(filename: item.imagePath)
        
        // 删除数据库记录
        modelContext.delete(item)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("删除失败: \(error)")
        }
    }
}

// MARK: - 详情行
struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 80, alignment: .leading)
            Text(value)
                .font(.body)
        }
    }
}

#Preview {
    NavigationStack {
        ClothingDetailView(item: ClothingItem(
            name: "白色纯棉 T 恤",
            category: .top,
            imagePath: "test.jpg",
            price: 199.0
        ))
    }
    .modelContainer(for: [ClothingItem.self, DailyOutfit.self])
}
