//
//  ImageSaver.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import UIKit
import SwiftUI

/// 图片存储管理工具类
class ImageSaver {
    static let shared = ImageSaver()
    
    private init() {}
    
    /// 获取 Documents 目录
    private var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    /// 保存图片到 Documents 目录
    /// - Parameter image: 要保存的图片
    /// - Returns: 保存的文件名（相对路径）
    func saveImage(_ image: UIImage) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else {
            return nil
        }
        
        let filename = "\(UUID().uuidString).jpg"
        let fileURL = documentsDirectory.appendingPathComponent(filename)
        
        do {
            try data.write(to: fileURL)
            return filename
        } catch {
            print("保存图片失败: \(error)")
            return nil
        }
    }
    
    /// 从 Documents 目录读取图片
    /// - Parameter filename: 文件名（相对路径）
    /// - Returns: UIImage 对象
    func loadImage(filename: String) -> UIImage? {
        let fileURL = documentsDirectory.appendingPathComponent(filename)
        
        guard let data = try? Data(contentsOf: fileURL) else {
            return nil
        }
        
        return UIImage(data: data)
    }
    
    /// 删除图片
    /// - Parameter filename: 文件名（相对路径）
    func deleteImage(filename: String) {
        let fileURL = documentsDirectory.appendingPathComponent(filename)
        
        try? FileManager.default.removeItem(at: fileURL)
    }
    
    /// 裁剪图片为正方形
    /// - Parameter image: 原始图片
    /// - Returns: 裁剪后的正方形图片
    func cropToSquare(_ image: UIImage) -> UIImage {
        let originalWidth = image.size.width
        let originalHeight = image.size.height
        let size = min(originalWidth, originalHeight)
        
        let x = (originalWidth - size) / 2.0
        let y = (originalHeight - size) / 2.0
        
        let cropRect = CGRect(x: x, y: y, width: size, height: size)
        
        guard let cgImage = image.cgImage?.cropping(to: cropRect) else {
            return image
        }
        
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
}
