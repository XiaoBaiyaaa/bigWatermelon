import { Fruit } from '../model/Fruit';
import { GameStatus, GameState } from '../model/GameStatus';
import { GameConfig } from '../model/GameConfig';

export class GameLogic {
  private gameStatus: GameStatus;
  private mergeCallbacks: Array<(mergedFruit: Fruit, x: number, y: number) => void> = [];

  constructor(gameStatus: GameStatus) {
    this.gameStatus = gameStatus;
  }

  registerMergeCallback(callback: (mergedFruit: Fruit, x: number, y: number) => void): void {
    this.mergeCallbacks.push(callback);
  }

  checkMerge(fruitA: Fruit, fruitB: Fruit): boolean {
    if (fruitA.level !== fruitB.level) {
      return false;
    }

    if (fruitA.level >= GameConfig.MAX_FRUIT_LEVEL) {
      return false;
    }

    const nextLevel = fruitA.level + 1;
    const nextConfig = GameConfig.getFruitConfig(nextLevel);

    if (!nextConfig) {
      return false;
    }

    return true;
  }

  mergeFruits(fruitA: Fruit, fruitB: Fruit): Fruit | null {
    if (!this.checkMerge(fruitA, fruitB)) {
      return null;
    }

    fruitA.isMerging = true;
    fruitB.isMerging = true;

    const nextLevel = fruitA.level + 1;
    const newX = (fruitA.x + fruitB.x) / 2;
    const newY = (fruitA.y + fruitB.y) / 2;
    const newId = `fruit_${Date.now()}_${Math.random()}`;

    const mergedFruit = new Fruit(newId, nextLevel, newX, newY);
    mergedFruit.isDropping = true;

    const nextConfig = GameConfig.getFruitConfig(nextLevel);
    const score = nextConfig ? nextConfig.score : fruitA.score * 2;
    this.gameStatus.addScore(score);

    this.gameStatus.comboCount++;

    this.mergeCallbacks.forEach(callback => {
      callback(mergedFruit, newX, newY);
    });

    return mergedFruit;
  }

  processMerges(): Fruit[] {
    const mergedFruits: Fruit[] = [];
    const toRemove: string[] = [];
    const processed = new Set<string>();

    for (let i = 0; i < this.gameStatus.fruits.length; i++) {
      for (let j = i + 1; j < this.gameStatus.fruits.length; j++) {
        const fruitA = this.gameStatus.fruits[i];
        const fruitB = this.gameStatus.fruits[j];

        if (processed.has(fruitA.id) || processed.has(fruitB.id)) {
          continue;
        }

        if (fruitA.isCollidingWith(fruitB) && this.checkMerge(fruitA, fruitB)) {
          const merged = this.mergeFruits(fruitA, fruitB);
          if (merged) {
            mergedFruits.push(merged);
            toRemove.push(fruitA.id);
            toRemove.push(fruitB.id);
            processed.add(fruitA.id);
            processed.add(fruitB.id);
          }
        }
      }
    }

    toRemove.forEach(id => {
      this.gameStatus.removeFruit(id);
    });

    return mergedFruits;
  }

  checkGameOver(): boolean {
    let hasOverflowingFruit = false;
    let hasStableFruitOnGround = false;
    const currentTime = Date.now();
    const timeSinceLastDrop = currentTime - this.gameStatus.lastDropTime;

    if (timeSinceLastDrop < 500) {
      return false;
    }

    for (const fruit of this.gameStatus.fruits) {
      if (!fruit.isDropping && Math.abs(fruit.vx) < 0.1 && Math.abs(fruit.vy) < 0.1) {
        if (fruit.y + fruit.radius >= GameConfig.GAME_HEIGHT - 2) {
          hasStableFruitOnGround = true;
        }
        if (fruit.y - fruit.radius < 50) {
          hasOverflowingFruit = true;
        }
      }
    }

    if (hasStableFruitOnGround && hasOverflowingFruit) {
      return true;
    }

    return false;
  }

  checkVictory(): boolean {
    for (const fruit of this.gameStatus.fruits) {
      if (fruit.level >= GameConfig.MAX_FRUIT_LEVEL) {
        return true;
      }
    }
    return false;
  }

  updateGameState(): void {
    if (this.gameStatus.state !== GameState.PLAYING) {
      return;
    }

    if (this.checkGameOver()) {
      this.gameStatus.state = GameState.GAME_OVER;
      return;
    }

    if (this.checkVictory()) {
      this.gameStatus.state = GameState.VICTORY;
      return;
    }
  }

  getNextFruitLevel(): number {
    const random = Math.random();
    if (random < 0.8) {
      return 0;
    } else {
      return 1;
    }
  }

  resetCombo(): void {
    this.gameStatus.comboCount = 0;
  }
}
