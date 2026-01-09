#!/bin/bash

# MyCloset 项目结构重构脚本
# 此脚本仅创建目录结构,文件移动必须在 Xcode 中完成

echo "🚀 开始创建 MyCloset 项目目录结构..."

cd "$(dirname "$0")/MyCloset"

# 创建 App 目录
mkdir -p App

# 创建 Models 子目录
mkdir -p Models/User
mkdir -p Models/Clothing
mkdir -p Models/Outfit

# 创建 Views 子目录
mkdir -p Views/User/Components
mkdir -p Views/Closet/Components
mkdir -p Views/Calendar/Components
mkdir -p Views/Settings/Components

# 创建 Extensions 目录
mkdir -p Extensions

echo "✅ 目录结构创建完成!"
echo ""
echo "📋 下一步操作:"
echo "1. 在 Xcode 中打开 MyCloset.xcodeproj"
echo "2. 参考 REFACTORING_GUIDE.md 移动文件"
echo "3. 确保在 Xcode 中操作,保持引用正确"
echo ""
echo "⚠️  重要: 不要直接在 Finder 中移动 .swift 文件!"
