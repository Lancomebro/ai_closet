//
//  UserProfile.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import Foundation
import SwiftData

/// 用户三围数据
struct ThreeMeasurements: Codable {
    /// 胸围 (cm)
    var bust: Double
    /// 腰围 (cm)
    var waist: Double
    /// 臀围 (cm)
    var hips: Double
}

/// 用户档案模型
@Model
final class UserProfile {
    /// 唯一标识
    var id: UUID
    
    /// 姓名
    var name: String
    
    /// 头像路径 (Documents 相对路径)
    var avatarPath: String?
    
    /// 年龄
    var age: Int
    
    /// 身高 (cm)
    var height: Double
    
    /// 体重 (kg)
    var weight: Double
    
    /// 三围
    var measurements: ThreeMeasurements?
    
    /// 用户的衣物
    @Relationship(deleteRule: .cascade, inverse: \ClothingItem.user)
    var clothes: [ClothingItem]?
    
    /// 用户的穿搭记录
    @Relationship(deleteRule: .cascade, inverse: \DailyOutfit.user)
    var outfits: [DailyOutfit]?
    
    init(
        id: UUID = UUID(),
        name: String,
        avatarPath: String? = nil,
        age: Int = 18,
        height: Double = 160.0,
        weight: Double = 50.0,
        measurements: ThreeMeasurements? = nil
    ) {
        self.id = id
        self.name = name
        self.avatarPath = avatarPath
        self.age = age
        self.height = height
        self.weight = weight
        self.measurements = measurements
    }
}
