//
//  ClothingCategory.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import Foundation

/// 衣物分类枚举
enum ClothingCategory: String, Codable, CaseIterable {
    case top = "上装"
    case bottom = "下装"
    case outerwear = "外套"
    case shoes = "鞋履"
    case accessory = "配饰"
    
    var displayName: String {
        return self.rawValue
    }
}
