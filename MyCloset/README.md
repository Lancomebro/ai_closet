# MyCloset - 智能衣橱与每日穿搭管理 App

## 项目简介

MyCloset 是一款 iOS 原生应用，用于数字化管理个人衣橱、记录每日穿搭、回溯历史穿搭并规划未来穿搭。

## 技术栈

- **平台**: iOS 17.0+
- **开发语言**: Swift 6.0
- **UI 框架**: SwiftUI
- **数据持久化**: SwiftData
- **图片选择**: PhotosUI
- **架构模式**: MVVM

## 核心功能

### 0. 用户管理

- ✅ 多用户支持
- ✅ 用户档案创建和编辑
- ✅ 用户头像上传
- ✅ 身体数据管理(年龄、身高、体重、三围)
- ✅ BMI 自动计算
- ✅ 用户切换/登出
- ✅ 数据隔离(每个用户独立的衣物和穿搭)

### 1. 衣橱管理

- ✅ 网格展示所有衣物
- ✅ 按分类筛选（上装/下装/外套/鞋履/配饰）
- ✅ 添加衣物（相机/相册选择，自动裁剪为正方形）
- ✅ 查看衣物详情
- ✅ 编辑衣物信息
- ✅ 删除衣物

### 2. 穿搭日历

- ✅ 月历视图
- ✅ 有穿搭记录的日期显示标记
- ✅ 查看当日穿搭详情
- ✅ 添加/编辑穿搭
- ✅ 衣物多选
- ✅ 场景/心情/天气记录

### 3. 统计与设置

- ✅ 衣物总数统计
- ✅ 总花费金额统计
- ✅ 穿搭记录统计
- ✅ 分类统计
- ✅ 平均单价计算

## 数据模型

### UserProfile（用户档案）

```swift
- id: UUID
- name: String
- avatarPath: String?
- age: Int
- height: Double (cm)
- weight: Double (kg)
- measurements: ThreeMeasurements?
- clothes: [ClothingItem]
- outfits: [DailyOutfit]
```

### ClothingItem（衣物单品）

```swift
- id: UUID
- name: String
- category: ClothingCategory
- imagePath: String
- purchaseDate: Date
- price: Double
- brand: String?
- notes: String?
- status: ClothingStatus
- user: UserProfile?
```

### DailyOutfit（每日穿搭）

```swift
- id: UUID
- date: Date
- items: [ClothingItem]
- photoPath: String?
- occasion: OutfitOccasion?
- mood: String?
- weatherInfo: String?
- user: UserProfile?
```

## 项目结构

```
MyCloset/
├── App/                           # 应用入口层
│   ├── MyClosetApp.swift
│   └── ContentView.swift          # 主 TabView
│
├── Models/                        # 数据模型层
│   ├── User/                      # 用户模型
│   │   └── UserProfile.swift
│   ├── Clothing/                  # 衣物模型
│   │   ├── ClothingItem.swift
│   │   ├── ClothingCategory.swift
│   │   └── ClothingStatus.swift
│   └── Outfit/                    # 穿搭模型
│       ├── DailyOutfit.swift
│       └── OutfitOccasion.swift
│
├── Views/                         # 视图层
│   ├── User/                      # 用户模块
│   │   ├── UserSelectionView.swift
│   │   ├── UserProfileEditView.swift
│   │   └── Components/
│   │
│   ├── Closet/                    # 衣橱模块
│   │   ├── ClosetView.swift
│   │   ├── AddClothingView.swift
│   │   ├── ClothingDetailView.swift
│   │   ├── EditClothingView.swift
│   │   └── Components/            # 可复用组件
│   │
│   ├── Calendar/                  # 日历穿搭模块
│   │   ├── CalendarView.swift
│   │   ├── DayOutfitView.swift
│   │   ├── EditOutfitView.swift
│   │   └── Components/            # 可复用组件
│   │
│   └── Settings/                  # 设置模块
│       ├── SettingsView.swift
│       └── Components/            # 可复用组件
│
├── Utils/                         # 工具类
│   ├── ImageSaver.swift
│   └── CurrentUserKey.swift
│
├── Extensions/                    # 扩展(预留)
│
├── Assets.xcassets/
└── Info.plist
```

### 结构说明

- **App/**: 应用入口和主视图
- **Models/**: 按领域分类的数据模型 (User/Clothing/Outfit)
- **Views/**: 按功能模块组织的视图,每个模块有自己的 Components 子目录
- **Utils/**: 通用工具类
- **Extensions/**: Swift 扩展(预留用于未来扩展)

```
MyCloset/
├── MyCloset/
│   ├── MyClosetApp.swift          # App 入口
│   ├── ContentView.swift          # 主视图（TabView）
│   │
│   ├── Models/                    # 数据模型
│   │   ├── UserProfile.swift
│   │   ├── ClothingItem.swift
│   │   ├── DailyOutfit.swift
│   │   ├── ClothingCategory.swift
│   │   ├── ClothingStatus.swift
│   │   └── OutfitOccasion.swift
│   │
│   ├── Utils/                     # 工具类
│   │   ├── ImageSaver.swift
│   │   └── CurrentUserKey.swift
│   │
│   ├── Views/                     # 视图
│   │   ├── User/
│   │   │   ├── UserSelectionView.swift
│   │   │   └── UserProfileEditView.swift
│   │   │
│   │   ├── Closet/
│   │   │   ├── ClosetView.swift
│   │   │   ├── AddClothingView.swift
│   │   │   ├── ClothingDetailView.swift
│   │   │   └── EditClothingView.swift
│   │   │
│   │   ├── Calendar/
│   │   │   ├── CalendarView.swift
│   │   │   ├── DayOutfitView.swift
│   │   │   └── EditOutfitView.swift
│   │   │
│   │   └── Settings/
│   │       └── SettingsView.swift
│   │
│   ├── Assets.xcassets/
│   └── Info.plist
│
└── MyCloset.xcodeproj/
```

## 如何运行

1. 使用 Xcode 15.0+ 打开 `MyCloset.xcodeproj`
2. 选择目标设备（iOS 17.0+ 模拟器或真机）
3. 点击运行按钮（⌘R）

## 数据存储

- **图片存储**: App 沙盒 Documents 目录
- **数据库**: SwiftData（仅存储图片相对路径）
- **离线支持**: 完全离线运行

## 扩展性设计

### 未来功能

- [ ] 天气 API 集成
- [ ] AI 穿搭推荐
- [ ] 真人上身照记录
- [ ] 数据导出/导入
- [ ] iCloud 同步
- [ ] 穿搭分享

## 开发规范

- 遵循 Swift 6.0 语法
- 使用 SwiftUI 声明式 UI
- MVVM 架构模式
- 图片不直接存入数据库
- 所有日期使用 Date 类型

## 许可证

MIT License

## 作者

MyCloset Team
