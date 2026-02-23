import { GameStatus, GameState } from '../model/GameStatus';
import { Fruit } from '../model/Fruit';
import { GameConfig } from '../model/GameConfig';
import { PhysicsEngine } from './PhysicsEngine';
import { GameLogic } from './GameLogic';

@Observed
export class GameViewModel {
  private gameStatus: GameStatus;
  private physicsEngine: PhysicsEngine;
  private gameLogic: GameLogic;
  private gameLoopId: number = -1;
  private updateInterval: number = 16;

  constructor() {
    this.gameStatus = new GameStatus();
    this.physicsEngine = new PhysicsEngine();
    this.gameLogic = new GameLogic(this.gameStatus);

    this.setupMergeCallback();
  }

  private setupMergeCallback(): void {
    this.gameLogic.registerMergeCallback((mergedFruit: Fruit, x: number, y: number) => {
      this.gameStatus.addFruit(mergedFruit);
    });
  }

  startGame(): void {
    this.gameStatus.reset();
    this.gameStatus.state = GameState.PLAYING;
    this.gameStatus.nextFruitLevel = this.gameLogic.getNextFruitLevel();
    this.startGameLoop();
  }

  pauseGame(): void {
    if (this.gameStatus.state === GameState.PLAYING) {
      this.gameStatus.state = GameState.PAUSED;
      this.stopGameLoop();
    }
  }

  resumeGame(): void {
    if (this.gameStatus.state === GameState.PAUSED) {
      this.gameStatus.state = GameState.PLAYING;
      this.startGameLoop();
    }
  }

  stopGame(): void {
    this.gameStatus.state = GameState.IDLE;
    this.stopGameLoop();
  }

  private startGameLoop(): void {
    if (this.gameLoopId !== -1) {
      return;
    }

    this.gameLoopId = setInterval(() => {
      this.update();
    }, this.updateInterval);
  }

  private stopGameLoop(): void {
    if (this.gameLoopId !== -1) {
      clearInterval(this.gameLoopId);
      this.gameLoopId = -1;
    }
  }

  private update(): void {
    if (this.gameStatus.state !== GameState.PLAYING) {
      return;
    }

    this.physicsEngine.setFruits(this.gameStatus.fruits);
    this.physicsEngine.update();

    this.gameLogic.processMerges();

    this.gameLogic.updateGameState();
  }

  dropFruit(x: number): boolean {
    if (this.gameStatus.state !== GameState.PLAYING) {
      return false;
    }

    const config = GameConfig.getFruitConfig(this.gameStatus.nextFruitLevel);
    if (!config) {
      return false;
    }

    const fruitId = `fruit_${Date.now()}_${Math.random()}`;
    const fruit = new Fruit(fruitId, this.gameStatus.nextFruitLevel, x, 50);
    fruit.isDropping = true;

    this.gameStatus.addFruit(fruit);
    this.gameStatus.nextFruitLevel = this.gameLogic.getNextFruitLevel();
    this.gameStatus.lastDropTime = Date.now();

    return true;
  }

  updateDropPosition(x: number): void {
    if (this.gameStatus.state === GameState.PLAYING) {
      this.gameStatus.dropPosition = Math.max(50, Math.min(GameConfig.GAME_WIDTH - 50, x));
    }
  }

  getGameStatus(): GameStatus {
    return this.gameStatus;
  }

  getGameConfig(): GameConfig {
    return GameConfig;
  }

  isPlaying(): boolean {
    return this.gameStatus.state === GameState.PLAYING;
  }

  isPaused(): boolean {
    return this.gameStatus.state === GameState.PAUSED;
  }

  isGameOver(): boolean {
    return this.gameStatus.state === GameState.GAME_OVER;
  }

  isVictory(): boolean {
    return this.gameStatus.state === GameState.VICTORY;
  }

  getScore(): number {
    return this.gameStatus.score;
  }

  getHighScore(): number {
    return this.gameStatus.highScore;
  }

  getFruits(): Fruit[] {
    return this.gameStatus.fruits;
  }

  getNextFruitLevel(): number {
    return this.gameStatus.nextFruitLevel;
  }

  getDropPosition(): number {
    return this.gameStatus.dropPosition;
  }

  getComboCount(): number {
    return this.gameStatus.comboCount;
  }

  getGameState(): GameState {
    return this.gameStatus.state;
  }

  destroy(): void {
    this.stopGameLoop();
  }
}