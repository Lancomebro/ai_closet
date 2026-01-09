#!/bin/bash

# Xcode 项目文件路径更新脚本

cd "$(dirname "$0")/MyCloset.xcodeproj"

echo "🔧 开始更新 Xcode 项目文件路径..."

# 备份原文件
cp project.pbxproj project.pbxproj.backup
echo "✅ 已备份原文件为 project.pbxproj.backup"

# 更新文件路径
sed -i '' 's|path = MyClosetApp\.swift;|path = App/MyClosetApp.swift;|g' project.pbxproj
sed -i '' 's|path = ContentView\.swift;|path = App/ContentView.swift;|g' project.pbxproj

sed -i '' 's|path = UserProfile\.swift;|path = Models/User/UserProfile.swift;|g' project.pbxproj
sed -i '' 's|path = ClothingItem\.swift;|path = Models/Clothing/ClothingItem.swift;|g' project.pbxproj
sed -i '' 's|path = ClothingCategory\.swift;|path = Models/Clothing/ClothingCategory.swift;|g' project.pbxproj
sed -i '' 's|path = ClothingStatus\.swift;|path = Models/Clothing/ClothingStatus.swift;|g' project.pbxproj
sed -i '' 's|path = DailyOutfit\.swift;|path = Models/Outfit/DailyOutfit.swift;|g' project.pbxproj
sed -i '' 's|path = OutfitOccasion\.swift;|path = Models/Outfit/OutfitOccasion.swift;|g' project.pbxproj

sed -i '' 's|path = ClosetView\.swift;|path = Views/Closet/ClosetView.swift;|g' project.pbxproj
sed -i '' 's|path = AddClothingView\.swift;|path = Views/Closet/AddClothingView.swift;|g' project.pbxproj
sed -i '' 's|path = ClothingDetailView\.swift;|path = Views/Closet/ClothingDetailView.swift;|g' project.pbxproj
sed -i '' 's|path = EditClothingView\.swift;|path = Views/Closet/EditClothingView.swift;|g' project.pbxproj

sed -i '' 's|path = CalendarView\.swift;|path = Views/Calendar/CalendarView.swift;|g' project.pbxproj
sed -i '' 's|path = DayOutfitView\.swift;|path = Views/Calendar/DayOutfitView.swift;|g' project.pbxproj
sed -i '' 's|path = EditOutfitView\.swift;|path = Views/Calendar/EditOutfitView.swift;|g' project.pbxproj

sed -i '' 's|path = SettingsView\.swift;|path = Views/Settings/SettingsView.swift;|g' project.pbxproj

sed -i '' 's|path = ImageSaver\.swift;|path = Utils/ImageSaver.swift;|g' project.pbxproj

echo "✅ Xcode 项目文件路径已更新"
echo ""
echo "📋 验证更新:"
grep -c "Models/" project.pbxproj && echo "  - Models 路径已更新"
grep -c "Views/" project.pbxproj && echo "  - Views 路径已更新"
grep -c "App/" project.pbxproj && echo "  - App 路径已更新"
echo ""
echo "🎉 完成!现在可以直接在 Xcode 中打开项目了"
