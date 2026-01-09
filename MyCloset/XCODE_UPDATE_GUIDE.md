# Xcode 项目文件引用更新指南

## 文件已移动完成 ✅

所有文件已在文件系统中移动到新的目录结构。现在需要在 Xcode 中更新文件引用。

## 当前目录结构

```
MyCloset/
├── App/                    ✅ 2 个文件
│   ├── MyClosetApp.swift
│   └── ContentView.swift
├── Models/                 ✅ 6 个文件
│   ├── User/
│   │   └── UserProfile.swift
│   ├── Clothing/
│   │   ├── ClothingItem.swift
│   │   ├── ClothingCategory.swift
│   │   └── ClothingStatus.swift
│   └── Outfit/
│       ├── DailyOutfit.swift
│       └── OutfitOccasion.swift
├── Views/                  ✅ 11 个文件
│   ├── User/
│   │   ├── UserSelectionView.swift
│   │   └── UserProfileEditView.swift
│   ├── Closet/
│   │   ├── ClosetView.swift
│   │   ├── AddClothingView.swift
│   │   ├── ClothingDetailView.swift
│   │   └── EditClothingView.swift
│   ├── Calendar/
│   │   ├── CalendarView.swift
│   │   ├── DayOutfitView.swift
│   │   └── EditOutfitView.swift
│   └── Settings/
│       └── SettingsView.swift
└── Utils/                  ✅ 2 个文件
    ├── ImageSaver.swift
    └── CurrentUserKey.swift
```

## 在 Xcode 中更新引用

### 方法 1: 删除并重新添加 (推荐)

这是最简单可靠的方法:

1. **打开项目**

   ```bash
   cd /Users/chenlide/.gemini/antigravity/scratch/MyCloset
   open MyCloset.xcodeproj
   ```

2. **删除所有红色文件引用**

   - 在 Project Navigator 中,所有移动的文件会显示为红色
   - 选中所有红色文件
   - 右键 → `Delete` → 选择 `Remove Reference` (不要选 Move to Trash)

3. **重新添加文件夹**

   - 右键点击 `MyCloset` 组
   - 选择 `Add Files to "MyCloset"...`
   - 导航到 `MyCloset/` 目录
   - 选中以下文件夹:
     - `App`
     - `Models`
     - `Views`
     - `Utils`
   - ✅ 勾选 `Create groups`
   - ✅ 勾选 `Copy items if needed` (取消勾选,因为文件已在项目中)
   - ✅ 确保 Target 选中 `MyCloset`
   - 点击 `Add`

4. **验证**
   - 按 `⌘B` 编译项目
   - 确保没有编译错误

### 方法 2: 手动修复引用 (高级)

如果你想保持 Xcode 的 Group 结构:

1. 选中每个红色文件
2. 在右侧 File Inspector 中点击文件夹图标
3. 重新定位到新位置

## 编译验证

完成后运行:

```bash
cd /Users/chenlide/.gemini/antigravity/scratch/MyCloset
xcodebuild -project MyCloset.xcodeproj -scheme MyCloset -destination 'platform=iOS Simulator,name=iPhone 15' clean build
```

或在 Xcode 中:

- Clean Build Folder: `⌘⇧K`
- Build: `⌘B`

## 可能遇到的问题

### 问题 1: 文件显示为红色

**原因**: Xcode 的文件引用指向旧位置

**解决**: 使用方法 1 删除并重新添加

### 问题 2: 编译错误 "No such module"

**原因**: 文件未正确添加到 Target

**解决**:

1. 选中文件
2. 在 File Inspector 中确保 Target Membership 勾选了 `MyCloset`

### 问题 3: Preview 不工作

**原因**: Preview 缓存问题

**解决**:

```bash
rm -rf ~/Library/Developer/Xcode/DerivedData
```

## 下一步

文件引用更新后,可以考虑:

1. **提取组件** - 将大文件中的组件提取到 Components 目录
2. **创建扩展** - 在 Extensions 目录中添加通用扩展
3. **更新文档** - 确保文档反映新结构

## 总结

✅ 文件已移动到新目录结构  
⏳ 需要在 Xcode 中更新文件引用  
📝 使用方法 1 (删除并重新添加) 最简单可靠
