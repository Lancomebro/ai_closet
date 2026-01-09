//
//  OutfitOccasion.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import Foundation

/// 穿搭场景枚举
enum OutfitOccasion: String, Codable, CaseIterable {
    case work = "工作"
    case date = "约会"
    case casual = "休闲"
    case formal = "正式"
    
    var displayName: String {
        return self.rawValue
    }
}
