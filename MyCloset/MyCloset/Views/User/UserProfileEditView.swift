//
//  UserProfileEditView.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI
import PhotosUI

struct UserProfileEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var age: Int = 18
    @State private var height: Double = 165
    @State private var weight: Double = 50
    
    // Measurements
    @State private var bust: Double = 80
    @State private var waist: Double = 60
    @State private var hips: Double = 85
    
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var imagePath: String?
    
    var userToEdit: UserProfile?
    var onSave: ((UserProfile) -> Void)?
    
    init(user: UserProfile? = nil, onSave: ((UserProfile) -> Void)? = nil) {
        self.userToEdit = user
        self.onSave = onSave
        
        if let user = user {
            _name = State(initialValue: user.name)
            _age = State(initialValue: user.age)
            _height = State(initialValue: user.height)
            _weight = State(initialValue: user.weight)
            
            if let measurements = user.measurements {
                _bust = State(initialValue: measurements.bust)
                _waist = State(initialValue: measurements.waist)
                _hips = State(initialValue: measurements.hips)
            }
            
            if let path = user.avatarPath,
               let image = ImageSaver.shared.loadImage(filename: path) {
                _selectedImage = State(initialValue: image)
                _imagePath = State(initialValue: path)
            }
        }
    }
    
    var body: some View {
        Form {
            Section("基本信息") {
                HStack {
                    Spacer()
                    VStack {
                        if let selectedImage {
                            Image(uiImage: selectedImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.accentColor, lineWidth: 2))
                        } else {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .foregroundColor(.gray)
                                .frame(width: 100, height: 100)
                        }
                        
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            Text("选择头像")
                                .font(.caption)
                        }
                        .padding(.top, 4)
                    }
                    Spacer()
                }
                .listRowBackground(Color.clear)
                
                TextField("姓名", text: $name)
                Stepper("年龄: \(age) 岁", value: $age, in: 1...100)
                
                HStack {
                    Text("身高")
                    Spacer()
                    TextField("cm", value: $height, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                    Text("cm")
                }
                
                HStack {
                    Text("体重")
                    Spacer()
                    TextField("kg", value: $weight, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                    Text("kg")
                }
            }
            
            Section("三围数据 (cm)") {
                HStack {
                    Text("胸围")
                    Spacer()
                    TextField("cm", value: $bust, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                
                HStack {
                    Text("腰围")
                    Spacer()
                    TextField("cm", value: $waist, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                
                HStack {
                    Text("臀围")
                    Spacer()
                    TextField("cm", value: $hips, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        .navigationTitle(userToEdit == nil ? "创建用户" : "编辑资料")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") {
                    saveUser()
                }
                .disabled(name.isEmpty)
            }
            
            if userToEdit == nil {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
        }
        .onChange(of: selectedItem) {
            Task {
                if let data = try? await selectedItem?.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    // Auto crop to square for avatar
                    let squareImage = ImageSaver.shared.cropToSquare(image: uiImage)
                    selectedImage = squareImage
                }
            }
        }
    }
    
    private func saveUser() {
        // Save Image
        var path: String? = imagePath
        if let selectedImage {
            // If image changed or new
            if let oldPath = imagePath {
                // Ideally delete old image, but for now just overwrite logic or new file
                // If it's a new image, usually we generate new name
                let _ = ImageSaver.shared.deleteImage(filename: oldPath)
            }
            path = ImageSaver.shared.saveImage(selectedImage)
        }
        
        let measurements = ThreeMeasurements(bust: bust, waist: waist, hips: hips)
        
        if let user = userToEdit {
            user.name = name
            user.age = age
            user.height = height
            user.weight = weight
            user.measurements = measurements
            user.avatarPath = path
            // ModelContext auto saves on change usually, but explicit save is good
        } else {
            let newUser = UserProfile(
                name: name,
                avatarPath: path,
                age: age,
                height: height,
                weight: weight,
                measurements: measurements
            )
            modelContext.insert(newUser)
            onSave?(newUser)
        }
        
        dismiss()
    }
}

#Preview {
    NavigationStack {
        UserProfileEditView()
            .modelContainer(for: UserProfile.self, inMemory: true)
    }
}
