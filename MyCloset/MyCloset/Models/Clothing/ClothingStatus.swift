//
//  ClothingStatus.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import Foundation

/// 衣物状态枚举
enum ClothingStatus: String, Codable, CaseIterable {
    case available = "可用"
    case washing = "洗涤中"
    case discarded = "已丢弃"
    
    var displayName: String {
        return self.rawValue
    }
}
