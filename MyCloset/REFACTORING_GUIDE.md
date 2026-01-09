# MyCloset 项目重构操作指南

## ⚠️ 重要提示

**必须在 Xcode 中操作文件移动!** 不要直接在 Finder 中移动文件,否则会导致项目引用丢失。

## 操作步骤

### 第一步: 在 Xcode 中创建目录结构

1. 打开 `MyCloset.xcodeproj`
2. 在 Project Navigator 中右键点击 `MyCloset` 组
3. 选择 `New Group` 创建以下目录结构:

```
MyCloset/
├── App (新建 Group)
├── Models (已存在,需要添加子 Group)
│   ├── User (新建 Group)
│   ├── Clothing (新建 Group)
│   └── Outfit (新建 Group)
├── Views (已存在,需要重组)
│   ├── User (已存在,添加 Components)
│   │   └── Components (新建 Group)
│   ├── Closet (新建 Group)
│   │   └── Components (新建 Group)
│   ├── Calendar (新建 Group)
│   │   └── Components (新建 Group)
│   └── Settings (新建 Group)
│       └── Components (新建 Group)
├── Utils (已存在)
└── Extensions (新建 Group)
```

### 第二步: 移动现有文件

在 Xcode Project Navigator 中,**拖拽**文件到对应的 Group:

#### App 层

- `MyClosetApp.swift` → `App/`
- `ContentView.swift` → `App/`

#### Models 层

- `Models/UserProfile.swift` → `Models/User/`
- `ClothingItem.swift` → `Models/Clothing/`
- `ClothingCategory.swift` → `Models/Clothing/`
- `ClothingStatus.swift` → `Models/Clothing/`
- `DailyOutfit.swift` → `Models/Outfit/`
- `OutfitOccasion.swift` → `Models/Outfit/`

#### Views/Closet 模块

- `ClosetView.swift` → `Views/Closet/`
- `AddClothingView.swift` → `Views/Closet/`
- `ClothingDetailView.swift` → `Views/Closet/`
- `EditClothingView.swift` → `Views/Closet/`

#### Views/Calendar 模块

- `CalendarView.swift` → `Views/Calendar/`
- `DayOutfitView.swift` → `Views/Calendar/`
- `EditOutfitView.swift` → `Views/Calendar/`

#### Views/Settings 模块

- `SettingsView.swift` → `Views/Settings/`

### 第三步: 验证编译

移动文件后:

1. 按 `⌘B` 编译项目
2. 确保没有编译错误
3. 如有错误,检查文件引用是否正确

### 第四步: 同步文件系统

Xcode 的 Group 只是逻辑分组,需要同步到文件系统:

1. 在 Project Navigator 中选择一个 Group
2. 在 File Inspector (右侧面板) 中点击文件夹图标
3. 选择 `New Folder` 创建对应的物理文件夹
4. 确保 Group 的路径与文件系统一致

**或者使用自动同步**:

- 选中 Group
- 右键 → `Sort by Name`
- Xcode 会提示是否创建对应文件夹,选择 `Create`

## 后续步骤(可选)

完成基础重构后,可以进一步:

1. 提取组件到 Components 目录
2. 创建扩展文件
3. 更新文档

## 遇到问题?

**文件引用丢失**:

- 右键文件 → `Show in Finder`
- 删除引用 → 重新添加文件

**编译错误**:

- Clean Build Folder (`⌘⇧K`)
- 重新编译 (`⌘B`)
