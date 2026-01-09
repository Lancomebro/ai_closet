
//
//  ClothingItem.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import Foundation
import SwiftData

/// 衣物单品模型
@Model
final class ClothingItem {
    /// 唯一标识
    var id: UUID
    
    /// 名称（如「白色纯棉 T 恤」）
    var name: String
    
    /// 分类
    var category: ClothingCategory
    
    /// 图片文件路径（Documents 相对路径）
    var imagePath: String
    
    /// 购买日期
    var purchaseDate: Date
    
    /// 价格
    var price: Double
    
    /// 品牌
    var brand: String?
    
    /// 备注/样子描述
    var notes: String?
    
    /// 状态
    var status: ClothingStatus
    
    /// 所属用户
    var user: UserProfile?

    /// 与 DailyOutfit 的多对多关系
    @Relationship(inverse: \DailyOutfit.items)
    var outfits: [DailyOutfit]?
    
    init(
        id: UUID = UUID(),
        name: String,
        category: ClothingCategory,
        imagePath: String,
        purchaseDate: Date = Date(),
        price: Double = 0.0,
        brand: String? = nil,
        notes: String? = nil,
        status: ClothingStatus = .available,
        user: UserProfile? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.imagePath = imagePath
        self.purchaseDate = purchaseDate
        self.price = price
        self.brand = brand
        self.notes = notes
        self.status = status
        self.user = user
    }
}
