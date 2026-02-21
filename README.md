# 合成大西瓜游戏 HarmonyOS 版本

## 项目架构

本项目采用 MVVM (Model-View-ViewModel) 架构，严格分离前后端逻辑，具有良好的扩展性。

### 目录结构

```
entry/src/main/ets/
├── model/              # Model 层 - 数据模型
│   ├── Fruit.ets       # 水果实体类
│   ├── GameStatus.ets  # 游戏状态类
│   └── GameConfig.ets  # 游戏配置类
├── viewmodel/          # ViewModel 层 - 业务逻辑
│   ├── GameViewModel.ets    # 主视图模型
│   ├── PhysicsEngine.ets    # 物理引擎
│   └── GameLogic.ets        # 游戏逻辑
├── view/               # View 层 - UI 组件
│   ├── GamePage.ets    # 主游戏页面
│   ├── GameBoard.ets   # 游戏棋盘组件
│   └── FruitComponent.ets   # 水果渲染组件
└── pages/
    └── Index.ets       # 应用入口
```

## 架构说明

### Model 层

**Fruit.ets** - 水果实体类
- 定义水果的属性：位置、速度、半径、颜色等
- 提供水果的行为方法：移动、重力、碰撞检测等

**GameStatus.ets** - 游戏状态类
- 管理游戏状态：分数、水果列表、游戏阶段等
- 提供状态查询和更新方法

**GameConfig.ets** - 游戏配置类
- 集中管理游戏配置参数
- 提供水果配置查询接口
- 支持扩展新水果类型

### ViewModel 层

**GameViewModel.ets** - 主视图模型
- 协调物理引擎和游戏逻辑
- 管理游戏生命周期
- 提供统一的业务接口

**PhysicsEngine.ets** - 物理引擎
- 实现重力模拟
- 处理碰撞检测和响应
- 边界检测

**GameLogic.ets** - 游戏逻辑
- 处理水果合成逻辑
- 分数计算
- 游戏胜负判定

### View 层

**GamePage.ets** - 主游戏页面
- 整合所有 UI 组件
- 处理用户交互
- 显示游戏状态

**GameBoard.ets** - 游戏棋盘
- 渲染游戏区域
- 管理水果显示

**FruitComponent.ets** - 水果组件
- 单个水果的渲染
- 支持动画效果

## 扩展性设计

### 1. 添加新水果类型

在 `GameConfig.ets` 的 `FRUITS` 数组中添加新配置：

```typescript
{ level: 11, name: '新水果', radius: 130, color: '#FF0000', score: 4096, weight: 12 }
```

### 2. 修改游戏参数

在 `GameConfig.ets` 中修改静态属性：

```typescript
static readonly GRAVITY: number = 0.8;  // 修改重力
static readonly BOUNCE: number = 0.5;  // 修改弹性
```

### 3. 添加新游戏模式

1. 在 `GameStatus.ets` 中添加新的游戏状态枚举
2. 在 `GameLogic.ets` 中实现新模式的逻辑
3. 在 `GamePage.ets` 中添加对应的 UI

### 4. 自定义物理效果

继承或修改 `PhysicsEngine.ets`：

```typescript
export class CustomPhysicsEngine extends PhysicsEngine {
  // 实现自定义物理效果
}
```

### 5. 添加新功能模块

创建新的 ViewModel 类：

```typescript
export class AchievementViewModel {
  // 实现成就系统
}
```

在 `GameViewModel` 中集成：

```typescript
private achievementViewModel: AchievementViewModel;
```

## 核心特性

- **MVVM 架构**：清晰的层次分离，易于维护和测试
- **物理引擎**：真实的重力、碰撞和弹性效果
- **合成机制**：支持多级水果合成和连击系统
- **状态管理**：完善的游戏状态管理
- **扩展性**：配置化的水果系统，易于添加新内容
- **性能优化**：高效的渲染和物理计算

## 游戏规则

1. 点击屏幕放置水果
2. 相同等级的水果碰撞会合成更高级的水果
3. 合成获得分数，连续合成有连击加成
4. 合成出最高级水果获得胜利
5. 水果堆叠到顶部游戏结束

## 开发建议

1. 遵循 MVVM 架构，不要跨层调用
2. 新功能优先在 ViewModel 层实现
3. 配置参数统一放在 GameConfig 中
4. 保持组件的单一职责原则
5. 使用 TypeScript 类型检查保证代码质量