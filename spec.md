# game02 規格文件

## 目標

開發一款 iOS 橫向卷軸跑酷遊戲。玩家操控調皮可愛的貓狗主角，在寵物風格場景中奔跑、跳躍、閃避障礙並累積分數。第一版以 SwiftUI 實作，採用 MVVM 架構，先完成可遊玩的核心循環。

## 遊戲定位

- 類型：2D 橫向卷軸跑酷
- 平台：iOS
- 方向：橫向畫面優先
- 美術風格：明亮、可愛、調皮，使用貓狗與寵物用品元素
- 操作方式：單鍵跳躍
- 核心體驗：看準障礙出現時機，按下跳鍵越過障礙，盡量跑更遠、拿更高分

## 遊戲角色

### 主角

主角設定為「貓狗搭檔」或「貓狗混合造型角色」，第一版可用 SwiftUI 圖形與 SF Symbol/Emoji 風格快速呈現。

建議第一版角色：

- 名稱：汪喵小隊
- 外觀：一隻戴著小披風的貓狗角色
- 狀態：
  - `running`：正常奔跑
  - `jumping`：跳躍中
  - `hit`：碰撞後暈眩或驚訝

## 障礙物

障礙物需符合貓狗主題，並從畫面右側往左移動。

第一版障礙物候選：

- 狗罐頭：低矮障礙，需跳過
- 貓跳台：較高障礙，需掌握更早的跳躍時機
- 毛線球堆：中等高度障礙
- 飛盤：可作為後續空中障礙，第一版可先不實作

第一版建議先實作地面障礙，確保碰撞檢測與跳躍手感穩定。

## 操作設計

- 畫面右下或底部放置跳躍按鈕
- 點擊跳躍按鈕時，角色向上跳起
- 角色落地後才能再次跳躍
- 第一版不支援二段跳
- 後續可加入手勢操作，例如點擊任意畫面跳躍

## 遊戲規則

### 開始

- 進入遊戲畫面後顯示待機狀態
- 玩家按下開始或跳躍後開始奔跑

### 奔跑

- 背景與障礙物持續向左移動，營造角色向右奔跑的感覺
- 障礙物依固定間隔或隨機間隔產生
- 遊戲速度可隨分數逐步提高

### 跳躍

- 跳躍使用簡化物理模型：
  - 垂直速度
  - 重力
  - 地面高度
- 每個更新週期計算角色位置
- 角色接觸地面後恢復可跳躍狀態

### 碰撞

- 使用矩形碰撞檢測
- 當主角碰撞框與障礙物碰撞框重疊時，遊戲結束
- 碰撞後角色進入 `hit` 狀態，停止障礙物移動與計分

### 計分

- 分數隨時間或奔跑距離增加
- 成功越過障礙可額外加分
- 遊戲結束時顯示本局分數
- 可保留最高分，第一版若時間允許以 `UserDefaults` 儲存

## 畫面規格

### 主遊戲畫面

包含：

- 分數顯示
- 最高分顯示
- 主角
- 地面
- 障礙物
- 跳躍按鈕
- 遊戲狀態提示

### 遊戲狀態

- `ready`：尚未開始，顯示開始提示
- `playing`：遊戲中，更新角色、障礙與分數
- `gameOver`：碰撞後結束，顯示重新開始按鈕與分數

## MVVM 架構

### Model

負責純資料與遊戲規則資料結構。

建議類型：

- `Player`
  - `position`
  - `size`
  - `velocityY`
  - `state`
  - `isOnGround`
- `Obstacle`
  - `id`
  - `type`
  - `position`
  - `size`
  - `hasScored`
- `ObstacleType`
  - `dogCan`
  - `catTower`
  - `yarnPile`
- `GameState`
  - `ready`
  - `playing`
  - `gameOver`

### ViewModel

負責遊戲狀態管理、時間更新、碰撞檢測與計分。

建議類型：

- `GameViewModel`
  - `@Published var player`
  - `@Published var obstacles`
  - `@Published var score`
  - `@Published var highScore`
  - `@Published var gameState`
  - `startGame()`
  - `restartGame()`
  - `jump()`
  - `update(deltaTime:)`
  - `spawnObstacleIfNeeded()`
  - `checkCollisions()`
  - `updateScore()`

時間更新建議使用 `TimelineView` 或 SwiftUI-friendly timer 驅動畫面刷新，避免把畫面邏輯塞進 View。

### View

負責畫面呈現與使用者輸入，不直接處理遊戲規則。

建議檔案：

- `ContentView.swift`：主要入口，放置 `GameView`
- `GameView.swift`：遊戲主畫面
- `PlayerView.swift`：主角視覺
- `ObstacleView.swift`：障礙物視覺
- `ScoreView.swift`：分數區
- `GameControlView.swift`：跳躍、開始、重新開始按鈕

## 第一版實作範圍

第一版必須完成：

- 橫向卷軸跑酷主畫面
- 貓狗主角顯示
- 跳躍按鈕
- 角色跳躍與落地
- 地面障礙物生成與移動
- 矩形碰撞檢測
- 分數累積
- 遊戲結束
- 重新開始
- MVVM 檔案分層

第一版暫不實作：

- 複雜動畫骨架
- 多關卡
- 音效
- 道具系統
- 線上排行榜
- SpriteKit 物理引擎

## 建議檔案結構

```text
game02/
  game02/
    ContentView.swift
    game02App.swift
    Models/
      GameState.swift
      Player.swift
      Obstacle.swift
    ViewModels/
      GameViewModel.swift
    Views/
      GameView.swift
      PlayerView.swift
      ObstacleView.swift
      ScoreView.swift
      GameControlView.swift
    Assets.xcassets
spec.md
```

## 視覺與文案語氣

整體語氣要可愛、俏皮，但不要影響操作清楚度。

文案例子：

- 開始提示：`汪喵出發！`
- 跳躍按鈕：`跳！`
- 遊戲結束：`哎呀，撞到寵物用品了！`
- 重新開始：`再跑一次`
- 分數：`跑跑分數`
- 最高分：`最會跑紀錄`

## 驗收條件

- 專案可成功 build
- App 開啟後能看到完整遊戲畫面
- 點擊跳躍按鈕時主角會跳起並落回地面
- 障礙物會從右往左移動
- 主角與障礙物碰撞後遊戲進入結束狀態
- 分數會在遊戲中持續增加
- 遊戲結束後可以重新開始
- 主要邏輯集中在 ViewModel，View 不直接承擔碰撞與計分規則

## 待確認事項

1. 主角要採用「一隻貓狗混合角色」，還是「貓與狗雙角色搭檔」？
2. 第一版是否需要強制橫向鎖定，或先以橫向版面設計但不修改 App 方向設定？
3. 美術第一版是否接受 SwiftUI 圖形與 Emoji 風格，之後再替換成正式圖片資產？
4. 最高分是否第一版就要用 `UserDefaults` 保存？
5. 障礙物第一版是否先做三種地面障礙：狗罐頭、貓跳台、毛線球堆？
