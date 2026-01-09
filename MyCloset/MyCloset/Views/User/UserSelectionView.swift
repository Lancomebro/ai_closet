//
//  UserSelectionView.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI
import SwiftData

struct UserSelectionView: View {
    @Query private var users: [UserProfile]
    @Binding var selectedUser: UserProfile?
    @State private var showAddUser = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Text("MyCloset")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.top, 40)
                
                Text("请选择用户")
                    .font(.title3)
                    .foregroundColor(.secondary)
                
                if users.isEmpty {
                    ContentUnavailableView(
                        "暂无用户",
                        systemImage: "person.2.circle",
                        description: Text("请先创建一个用户档案")
                    )
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 140))], spacing: 20) {
                            ForEach(users) { user in
                                Button {
                                    withAnimation {
                                        selectedUser = user
                                    }
                                } label: {
                                    VStack {
                                        if let path = user.avatarPath,
                                           let image = ImageSaver.shared.loadImage(filename: path) {
                                            Image(uiImage: image)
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
                                        
                                        Text(user.name)
                                            .font(.headline)
                                            .foregroundColor(.primary)
                                            .padding(.top, 8)
                                    }
                                    .padding()
                                    .background(Color(uiColor: .secondarySystemBackground))
                                    .cornerRadius(12)
                                }
                            }
                        }
                        .padding()
                    }
                }
                
                Spacer()
                
                Button {
                    showAddUser = true
                } label: {
                    Label("添加新用户", systemImage: "plus.circle.fill")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal)
                }
                .padding(.bottom, 30)
            }
            .sheet(isPresented: $showAddUser) {
                NavigationStack {
                    UserProfileEditView(onSave: { newUser in
                        selectedUser = newUser
                    })
                }
            }
        }
    }
}

#Preview {
    UserSelectionView(selectedUser: .constant(nil))
        .modelContainer(for: UserProfile.self, inMemory: true)
}
