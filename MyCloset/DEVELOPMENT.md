# MyCloset 开发指南

## 项目概述

MyCloset 是一款完全使用 SwiftUI + SwiftData 构建的 iOS 原生应用，遵循 MVVM 架构模式。

## 架构设计

### 数据流

```
View (SwiftUI)
  ↓ 用户交互
Environment(\.currentUser) + Environment(\.modelContext)
  ↓ CRUD 操作
SwiftData ModelContainer
  ↓ 持久化
SQLite 数据库
```

### 用户管理架构

**核心设计原则**: 使用 SwiftUI Environment 传递当前用户

```swift
// 1. 定义 Environment Key
private struct CurrentUserKey: EnvironmentKey {
    static let defaultValue: UserProfile? = nil
}

extension EnvironmentValues {
    var currentUser: UserProfile? {
        get { self[CurrentUserKey.self] }
        set { self[CurrentUserKey.self] = newValue }
    }
}

// 2. 在 App 层设置
ContentView(currentUser: user)
    .environment(\.currentUser, currentUser)

// 3. 在视图中使用
@Environment(\.currentUser) private var currentUser
```

**数据隔离策略**:

```swift
// 方式1: 使用计算属性过滤(推荐)
@Query private var allItems: [ClothingItem]

private var items: [ClothingItem] {
    guard let user = currentUser else { return [] }
    return allItems.filter { $0.user?.id == user.id }
}

// 方式2: 使用 Predicate(性能更好,但在 init 中使用有限制)
// 注意: 当用户从 Environment 获取时,无法在 init 中使用 Predicate
```

### 图片存储策略

**重要原则**: 图片文件与数据库分离

1. **存储位置**: `Documents` 目录
2. **文件命名**: `UUID().uuidString + .jpg`
3. **数据库记录**: 仅存储文件名（相对路径）
4. **读取方式**: 通过 `ImageSaver.shared.loadImage(filename:)`

**为什么不直接存 Data？**

- 避免数据库膨胀
- 提高查询性能
- 便于文件管理和清理

### SwiftData 关系设计

#### 多对多关系（ClothingItem ↔ DailyOutfit）

```swift
// ClothingItem.swift
@Relationship(inverse: \DailyOutfit.items)
var outfits: [DailyOutfit]?

// DailyOutfit.swift
var items: [ClothingItem]?
```

**工作原理**:

- SwiftData 自动维护中间表
- 删除 ClothingItem 时，自动从 DailyOutfit.items 中移除
- 删除 DailyOutfit 时，不影响 ClothingItem

## 核心组件说明

### 1. ImageSaver（图片管理器）

**单例模式**，负责所有图片 I/O 操作：

```swift
// 保存
let filename = ImageSaver.shared.saveImage(image)

// 读取
let image = ImageSaver.shared.loadImage(filename: "xxx.jpg")

// 删除
ImageSaver.shared.deleteImage(filename: "xxx.jpg")

// 裁剪
let square = ImageSaver.shared.cropToSquare(image)
```

### 2. 数据查询模式

#### 使用 @Query

```swift
@Query private var items: [ClothingItem]
```

**自动特性**:

- 自动订阅数据变化
- 数据更新时自动刷新 UI
- 无需手动 fetch

#### 筛选示例

```swift
@Query(filter: #Predicate<ClothingItem> { item in
    item.category == .top
}) private var tops: [ClothingItem]
```

### 3. 日期处理

#### 日期归一化（重要！）

穿搭记录按 **日期** 索引，需要去除时间部分：

```swift
// ❌ 错误：包含时间
let outfit = DailyOutfit(date: Date())

// ✅ 正确：仅日期
let calendar = Calendar.current
let dateOnly = calendar.startOfDay(for: Date())
let outfit = DailyOutfit(date: dateOnly)
```

#### 日期比较

```swift
// 判断是否同一天
Calendar.current.isDate(date1, inSameDayAs: date2)

// 判断是否今天
Calendar.current.isDateInToday(date)
```

## 常见开发任务

### 添加新的衣物分类

1. 修改 `ClothingCategory.swift`：

```swift
enum ClothingCategory: String, Codable, CaseIterable {
    case top = "上装"
    case bottom = "下装"
    case outerwear = "外套"
    case shoes = "鞋履"
    case accessory = "配饰"
    case bag = "包包"  // 新增
}
```

2. UI 自动更新（因为使用了 `allCases`）

### 添加新的统计维度

在 `SettingsView.swift` 中添加计算属性：

```swift
private var mostWornItem: ClothingItem? {
    items.max { item1, item2 in
        (item1.outfits?.count ?? 0) < (item2.outfits?.count ?? 0)
    }
}
```

### 实现数据导出

```swift
func exportData() {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .prettyPrinted

    let data = try? encoder.encode(items)
    // 保存到文件或分享
}
```

## 性能优化建议

### 1. 图片加载优化

当前实现是同步加载，大量图片时可能卡顿。

**优化方案**:

```swift
// 使用异步加载 + 缓存
@State private var imageCache: [String: UIImage] = [:]

Task {
    if let image = await loadImageAsync(filename) {
        imageCache[filename] = image
    }
}
```

### 2. 列表性能

已使用 `LazyVGrid` 和 `LazyVStack`，按需加载。

**注意事项**:

- 避免在 `ForEach` 中进行复杂计算
- 使用 `@Query` 而非手动 fetch

### 3. 数据库查询优化

```swift
// ❌ 低效：加载所有数据后筛选
let filtered = items.filter { $0.category == .top }

// ✅ 高效：使用 Predicate 在数据库层筛选
@Query(filter: #Predicate<ClothingItem> { $0.category == .top })
private var tops: [ClothingItem]
```

## 测试建议

### 单元测试

```swift
@Test func testImageSaver() {
    let image = UIImage(systemName: "photo")!
    let filename = ImageSaver.shared.saveImage(image)

    #expect(filename != nil)

    let loaded = ImageSaver.shared.loadImage(filename: filename!)
    #expect(loaded != nil)
}
```

### UI 测试

使用 Xcode Preview 快速迭代：

```swift
#Preview {
    ClosetView()
        .modelContainer(for: [ClothingItem.self, DailyOutfit.self])
}
```

## 常见问题

### Q: 为什么删除衣物后穿搭记录还在？

A: 这是设计行为。`DailyOutfit.items` 是可选数组，删除 `ClothingItem` 后会自动从数组中移除，但 `DailyOutfit` 本身保留。

### Q: 如何实现 iCloud 同步？

A: SwiftData 原生支持 CloudKit：

```swift
let modelConfiguration = ModelConfiguration(
    schema: schema,
    isStoredInMemoryOnly: false,
    cloudKitDatabase: .automatic  // 启用 iCloud
)
```

### Q: 图片太大怎么办？

A: 在 `ImageSaver.saveImage` 中调整压缩质量：

```swift
// 当前是 0.8，可以降低到 0.6
let data = image.jpegData(compressionQuality: 0.6)
```

## 扩展功能实现思路

### 1. AI 穿搭推荐

```swift
func recommendOutfit(for date: Date, weather: String, occasion: OutfitOccasion) -> [ClothingItem] {
    // 1. 获取可用衣物
    let available = items.filter { $0.status == .available }

    // 2. 根据场景筛选
    // 3. 根据天气筛选
    // 4. 避免重复（查询最近穿搭）
    // 5. 返回推荐组合
}
```

### 2. 天气集成

```swift
import WeatherKit

func fetchWeather(for date: Date) async -> String? {
    let weather = try? await WeatherService.shared.weather(for: location)
    return weather?.currentWeather.condition.description
}
```

### 3. 穿搭分享

```swift
func shareOutfit(_ outfit: DailyOutfit) {
    // 1. 生成拼图（多张衣物图片）
    // 2. 添加文字（日期、场景）
    // 3. 使用 ShareLink 分享
}
```

## 代码规范

1. **命名**:

   - 视图: `XxxView`
   - 模型: 名词单数
   - 方法: 动词开头

2. **注释**:

   - 复杂逻辑必须注释
   - 使用 `// MARK: -` 分组

3. **格式化**:
   - 使用 Xcode 默认格式化
   - 缩进 4 空格

## 部署清单

- [ ] 更新版本号
- [ ] 配置 App Icon
- [ ] 配置启动屏幕
- [ ] 添加隐私政策
- [ ] 测试所有功能
- [ ] 真机测试
- [ ] 提交 App Store

---

**最后更新**: 2026-01-09
