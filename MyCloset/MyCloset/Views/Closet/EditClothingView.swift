//
//  EditClothingView.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI
import PhotosUI

struct EditClothingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let item: ClothingItem
    
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var name = ""
    @State private var category: ClothingCategory = .top
    @State private var price = ""
    @State private var purchaseDate = Date()
    @State private var brand = ""
    @State private var notes = ""
    @State private var status: ClothingStatus = .available
    
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationStack {
            Form {
                // 图片选择
                Section("衣物照片") {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        if let image = selectedImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        } else {
                            HStack {
                                Spacer()
                                VStack(spacing: 12) {
                                    Image(systemName: "photo.on.rectangle.angled")
                                        .font(.system(size: 50))
                                        .foregroundStyle(.secondary)
                                    Text("更换照片")
                                        .foregroundStyle(.secondary)
                                }
                                .frame(height: 200)
                                Spacer()
                            }
                        }
                    }
                }
                
                // 基本信息
                Section("基本信息") {
                    TextField("名称（必填）", text: $name)
                    
                    Picker("分类", selection: $category) {
                        ForEach(ClothingCategory.allCases, id: \.self) { category in
                            Text(category.displayName).tag(category)
                        }
                    }
                    
                    Picker("状态", selection: $status) {
                        ForEach(ClothingStatus.allCases, id: \.self) { status in
                            Text(status.displayName).tag(status)
                        }
                    }
                }
                
                // 购买信息
                Section("购买信息") {
                    TextField("品牌", text: $brand)
                    
                    TextField("价格", text: $price)
                        .keyboardType(.decimalPad)
                    
                    DatePicker("购买日期", selection: $purchaseDate, displayedComponents: .date)
                }
                
                // 备注
                Section("备注") {
                    TextField("备注", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("编辑衣物")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveChanges()
                    }
                    .disabled(name.isEmpty)
                }
            }
            .alert("提示", isPresented: $showingAlert) {
                Button("确定", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
            .onChange(of: selectedPhoto) { oldValue, newValue in
                Task {
                    if let data = try? await newValue?.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        selectedImage = ImageSaver.shared.cropToSquare(image)
                    }
                }
            }
            .onAppear {
                loadItemData()
            }
        }
    }
    
    private func loadItemData() {
        name = item.name
        category = item.category
        price = String(format: "%.2f", item.price)
        purchaseDate = item.purchaseDate
        brand = item.brand ?? ""
        notes = item.notes ?? ""
        status = item.status
        selectedImage = ImageSaver.shared.loadImage(filename: item.imagePath)
    }
    
    private func saveChanges() {
        guard !name.isEmpty else {
            alertMessage = "请输入名称"
            showingAlert = true
            return
        }
        
        // 如果选择了新图片，保存并删除旧图片
        if let newImage = selectedImage,
           let oldImage = ImageSaver.shared.loadImage(filename: item.imagePath),
           newImage != oldImage {
            
            if let newPath = ImageSaver.shared.saveImage(newImage) {
                ImageSaver.shared.deleteImage(filename: item.imagePath)
                item.imagePath = newPath
            }
        }
        
        // 更新数据
        item.name = name
        item.category = category
        item.price = Double(price) ?? 0.0
        item.purchaseDate = purchaseDate
        item.brand = brand.isEmpty ? nil : brand
        item.notes = notes.isEmpty ? nil : notes
        item.status = status
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            alertMessage = "保存失败: \(error.localizedDescription)"
            showingAlert = true
        }
    }
}

#Preview {
    EditClothingView(item: ClothingItem(
        name: "白色纯棉 T 恤",
        category: .top,
        imagePath: "test.jpg",
        price: 199.0
    ))
    .modelContainer(for: [ClothingItem.self, DailyOutfit.self])
}
