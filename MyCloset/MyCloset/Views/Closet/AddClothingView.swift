//
//  AddClothingView.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI
import PhotosUI

struct AddClothingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.currentUser) private var currentUser
    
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
                                    Text("选择照片")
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
            .navigationTitle("添加衣物")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveClothing()
                    }
                    .disabled(name.isEmpty || selectedImage == nil)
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
                        // 自动裁剪为正方形
                        selectedImage = ImageSaver.shared.cropToSquare(image)
                    }
                }
            }
        }
    }
    
    private func saveClothing() {
        guard let image = selectedImage else {
            alertMessage = "请选择照片"
            showingAlert = true
            return
        }
        
        guard !name.isEmpty else {
            alertMessage = "请输入名称"
            showingAlert = true
            return
        }
        
        // 保存图片
        guard let imagePath = ImageSaver.shared.saveImage(image) else {
            alertMessage = "保存图片失败"
            showingAlert = true
            return
        }
        
        // 创建衣物对象
        let priceValue = Double(price) ?? 0.0
        let item = ClothingItem(
            name: name,
            category: category,
            imagePath: imagePath,
            purchaseDate: purchaseDate,
            price: priceValue,
            brand: brand.isEmpty ? nil : brand,
            notes: notes.isEmpty ? nil : notes,
            status: status,
            user: currentUser
        )
        
        modelContext.insert(item)
        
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
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: UserProfile.self, ClothingItem.self, DailyOutfit.self, configurations: config)
    let user = UserProfile(name: "Demo")
    container.mainContext.insert(user)
    
    return AddClothingView()
        .modelContainer(container)
        .environment(\.currentUser, user)
}
