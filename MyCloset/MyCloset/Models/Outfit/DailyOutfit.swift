//
//  DailyOutfit.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import Foundation
import SwiftData

/// 每日穿搭模型
@Model
final class DailyOutfit {
    /// 唯一标识
    var id: UUID
    
    /// 日期（仅日期，无时间）
    var date: Date
    
    /// 当天穿搭的衣物列表
    var items: [ClothingItem]?
    
    /// 真人上身照路径
    var photoPath: String?
    
    /// 场景
    var occasion: OutfitOccasion?
    
    /// 心情
    var mood: String?
    
    /// 天气快照
    var weatherInfo: String?
    
    /// 所属用户
    var user: UserProfile?
    
    /// 是否为未来计划（计算属性）
    var isPlanned: Bool {
        return date > Date.now
    }
    
    init(
        id: UUID = UUID(),
        date: Date,
        items: [ClothingItem]? = nil,
        photoPath: String? = nil,
        occasion: OutfitOccasion? = nil,
        mood: String? = nil,
        weatherInfo: String? = nil,
        user: UserProfile? = nil
    ) {
        self.id = id
        self.date = date
        self.items = items
        self.photoPath = photoPath
        self.occasion = occasion
        self.mood = mood
        self.weatherInfo = weatherInfo
        self.user = user
    }
}
