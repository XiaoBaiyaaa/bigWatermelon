import { GameViewModel } from '../viewmodel/GameViewModel';
import { GameBoard } from './GameBoard';
import { GameConfig } from '../model/GameConfig';
import { GameState } from '../model/GameStatus';
import { Fruit } from '../model/Fruit';

@Entry
@Component
export struct GamePage {
  private viewModel: GameViewModel = new GameViewModel();
  @State score: number = 0;
  @State highScore: number = 0;
  @State gameState: GameState = GameState.IDLE;
  @State nextFruitLevel: number = 0;
  @State dropPosition: number = 200;
  @State comboCount: number = 0;
  @State fruits: Fruit[] = [];
  private timerId: number = -1;

  build() {
    Column() {
      this.buildHeader()
      this.buildGameArea()
      this.buildControls()
      this.buildOverlay()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFE4B5')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildHeader() {
    Row() {
      Column() {
        Text('分数')
          .fontSize(16)
          .fontColor('#8B4513')
        Text(this.score.toString())
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#D2691E')
      }
      .margin({ right: 20 })

      Column() {
        Text('最高分')
          .fontSize(16)
          .fontColor('#8B4513')
        Text(this.highScore.toString())
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#D2691E')
      }

      Blank()

      if (this.comboCount > 1) {
        Text(`连击 x${this.comboCount}`)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FF6347')
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor('#FFE4E1')
          .borderRadius(15)
      }
    }
    .width(GameConfig.GAME_WIDTH)
    .padding(15)
    .backgroundColor('#FFF8DC')
    .borderRadius(10)
    .margin({ bottom: 10 })
  }

  @Builder
  buildGameArea() {
    Stack() {
      GameBoard({ fruits: $fruits })

      this.buildNextFruitIndicator()
    }
    .width(GameConfig.GAME_WIDTH)
    .height(GameConfig.GAME_HEIGHT)
    .clip(true)
    .onClick((event: ClickEvent) => {
      if (this.gameState === GameState.PLAYING) {
        this.updateDropPosition(event.x);
        this.dropFruit();
      }
    })
  }

  @Builder
  buildNextFruitIndicator() {
    if (this.gameState === GameState.PLAYING && this.nextFruitLevel >= 0 && this.nextFruitLevel < GameConfig.FRUITS.length) {
      Circle()
        .width(GameConfig.FRUITS[this.nextFruitLevel].radius * 2)
        .height(GameConfig.FRUITS[this.nextFruitLevel].radius * 2)
        .fill(GameConfig.FRUITS[this.nextFruitLevel].color)
        .position({
          x: this.dropPosition - GameConfig.FRUITS[this.nextFruitLevel].radius,
          y: 50 - GameConfig.FRUITS[this.nextFruitLevel].radius
        })
        .opacity(0.6)
        .shadow({
          radius: 5,
          color: 'rgba(0, 0, 0, 0.3)',
          offsetX: 2,
          offsetY: 2
        })

      Text(GameConfig.FRUITS[this.nextFruitLevel].name)
        .fontSize(14)
        .fontColor('#8B4513')
        .position({
          x: this.dropPosition - 30,
          y: 10
        })
    }
  }

  @Builder
  buildControls() {
    Row() {
      Button('开始游戏')
        .fontSize(18)
        .backgroundColor('#4CAF50')
        .enabled(this.gameState !== GameState.PLAYING)
        .onClick(() => {
          this.startGame();
        })

      Button('暂停')
        .fontSize(18)
        .backgroundColor('#FF9800')
        .enabled(this.gameState === GameState.PLAYING)
        .margin({ left: 10 })
        .onClick(() => {
          this.pauseGame();
        })

      Button('继续')
        .fontSize(18)
        .backgroundColor('#2196F3')
        .enabled(this.gameState === GameState.PAUSED)
        .margin({ left: 10 })
        .onClick(() => {
          this.resumeGame();
        })

      Button('重新开始')
        .fontSize(18)
        .backgroundColor('#F44336')
        .margin({ left: 10 })
        .onClick(() => {
          this.restartGame();
        })
    }
    .width(GameConfig.GAME_WIDTH)
    .justifyContent(FlexAlign.Center)
    .margin({ top: 15 })
  }

  @Builder
  buildOverlay() {
    if (this.gameState === GameState.GAME_OVER || this.gameState === GameState.VICTORY) {
      Column() {
        Text(this.gameState === GameState.VICTORY ? '🎉 胜利！' : '游戏结束')
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.gameState === GameState.VICTORY ? '#4CAF50' : '#F44336')
          .margin({ bottom: 20 })

        Text(`最终分数: ${this.score}`)
          .fontSize(24)
          .fontColor('#8B4513')
          .margin({ bottom: 30 })

        Button('再玩一次')
          .fontSize(20)
          .backgroundColor('#4CAF50')
          .onClick(() => {
            this.restartGame();
          })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor('rgba(0, 0, 0, 0.7)')
      .position({ x: 0, y: 0 })
      .zIndex(100)
    }
  }

  private startGame(): void {
    this.viewModel.startGame();
    this.updateGameState();
  }

  private pauseGame(): void {
    this.viewModel.pauseGame();
    this.updateGameState();
  }

  private resumeGame(): void {
    this.viewModel.resumeGame();
    this.updateGameState();
  }

  private restartGame(): void {
    this.viewModel.stopGame();
    this.viewModel.startGame();
    this.updateGameState();
  }

  private updateDropPosition(x: number): void {
    this.viewModel.updateDropPosition(x);
    this.dropPosition = this.viewModel.getDropPosition();
  }

  private dropFruit(): void {
    const success = this.viewModel.dropFruit(this.dropPosition);
    if (success) {
      this.nextFruitLevel = this.viewModel.getNextFruitLevel();
    }
  }

  private updateGameState(): void {
    this.score = this.viewModel.getScore();
    this.highScore = this.viewModel.getHighScore();
    this.gameState = this.viewModel.getGameState();
    this.nextFruitLevel = this.viewModel.getNextFruitLevel();
    this.dropPosition = this.viewModel.getDropPosition();
    this.comboCount = this.viewModel.getComboCount();
    this.fruits = this.viewModel.getFruits();
  }

  aboutToAppear(): void {
    this.updateGameState();
    this.timerId = setInterval(() => {
      this.updateGameState();
    }, 100);
  }

  aboutToDisappear(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
    this.viewModel.destroy();
  }
}