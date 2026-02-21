import { Fruit } from '../model/Fruit';
import { GameStatus, GameState } from '../model/GameStatus';
import { GameConfig } from '../model/GameConfig';
import { GameViewModel } from '../viewmodel/GameViewModel';
import { PhysicsEngine } from '../viewmodel/PhysicsEngine';
import { GameLogic } from '../viewmodel/GameLogic';

export class GameIntegrationTest {
  static testBasicCreation(): boolean {
    try {
      const fruit = new Fruit('test', 0, 100, 100);
      return (fruit !== null) && (fruit.level === 0);
    } catch (e) {
      return false;
    }
  }

  static testGameConfig(): boolean {
    try {
      const config = GameConfig.getFruitConfig(0);
      return (config !== null) && (config.name === '葡萄');
    } catch (e) {
      return false;
    }
  }

  static testGameStatus(): boolean {
    try {
      const status = new GameStatus();
      return (status.state === GameState.IDLE) && (status.score === 0);
    } catch (e) {
      return false;
    }
  }

  static testGameViewModel(): boolean {
    try {
      const viewModel = new GameViewModel();
      return (viewModel !== null) && (viewModel.getGameState() === GameState.IDLE);
    } catch (e) {
      return false;
    }
  }

  static testPhysicsEngine(): boolean {
    try {
      const engine = new PhysicsEngine();
      const fruit = new Fruit('test', 0, 100, 100);
      engine.setFruits([fruit]);
      engine.update();
      return true;
    } catch (e) {
      return false;
    }
  }

  static testGameLogic(): boolean {
    try {
      const status = new GameStatus();
      const logic = new GameLogic(status);
      return logic !== null;
    } catch (e) {
      return false;
    }
  }

  static runAllTests(): Map<string, boolean> {
    const results = new Map<string, boolean>();
    results.set('Basic Creation', this.testBasicCreation());
    results.set('Game Config', this.testGameConfig());
    results.set('Game Status', this.testGameStatus());
    results.set('Game ViewModel', this.testGameViewModel());
    results.set('Physics Engine', this.testPhysicsEngine());
    results.set('Game Logic', this.testGameLogic());
    return results;
  }
}