import { Fruit } from './Fruit';

export enum GameState {
  IDLE = 'idle',
  PLAYING = 'playing',
  PAUSED = 'paused',
  GAME_OVER = 'game_over',
  VICTORY = 'victory'
}

@Observed
export class GameStatus {
  state: GameState;
  score: number;
  highScore: number;
  fruits: Fruit[];
  nextFruitLevel: number;
  dropPosition: number;
  gameTime: number;
  comboCount: number;
  lastDropTime: number;

  constructor() {
    this.state = GameState.IDLE;
    this.score = 0;
    this.highScore = 0;
    this.fruits = [];
    this.nextFruitLevel = 0;
    this.dropPosition = 200;
    this.gameTime = 0;
    this.comboCount = 0;
    this.lastDropTime = 0;
  }

  addScore(points: number): void {
    this.score += points;
    if (this.score > this.highScore) {
      this.highScore = this.score;
    }
  }

  reset(): void {
    this.state = GameState.IDLE;
    this.score = 0;
    this.fruits = [];
    this.nextFruitLevel = 0;
    this.dropPosition = 200;
    this.gameTime = 0;
    this.comboCount = 0;
  }

  addFruit(fruit: Fruit): void {
    this.fruits.push(fruit);
  }

  removeFruit(fruitId: string): void {
    this.fruits = this.fruits.filter(f => f.id !== fruitId);
  }

  getFruitById(id: string): Fruit | undefined {
    return this.fruits.find(f => f.id === id);
  }

  isGameOver(): boolean {
    return this.state === GameState.GAME_OVER;
  }

  isPlaying(): boolean {
    return this.state === GameState.PLAYING;
  }

  isPaused(): boolean {
    return this.state === GameState.PAUSED;
  }
}