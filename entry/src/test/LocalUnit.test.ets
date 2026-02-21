import { describe, beforeAll, beforeEach, afterEach, afterAll, it, expect } from '@ohos/hypium';
import { Fruit } from '../main/ets/model/Fruit';
import { GameStatus, GameState } from '../main/ets/model/GameStatus';
import { GameConfig } from '../main/ets/model/GameConfig';
import { GameLogic } from '../main/ets/viewmodel/GameLogic';

export default function localUnitTest() {
  describe('Fruit Merge Logic Tests', () => {
    let gameStatus: GameStatus;
    let gameLogic: GameLogic;

    beforeEach(() => {
      gameStatus = new GameStatus();
      gameLogic = new GameLogic(gameStatus);
    });

    it('Two level 0 fruits should merge to level 1', 0, () => {
      const fruitA = new Fruit('fruit_1', 0, 200, 300);
      const fruitB = new Fruit('fruit_2', 0, 210, 300);

      expect(gameLogic.checkMerge(fruitA, fruitB)).assertTrue();

      const merged = gameLogic.mergeFruits(fruitA, fruitB);
      expect(merged).assertNotNull();
      expect(merged!.level).assertEqual(1);
      expect(merged!.score).assertEqual(4);
    });

    it('Two level 1 fruits should merge to level 2', 0, () => {
      const fruitA = new Fruit('fruit_1', 1, 200, 300);
      const fruitB = new Fruit('fruit_2', 1, 210, 300);

      expect(gameLogic.checkMerge(fruitA, fruitB)).assertTrue();

      const merged = gameLogic.mergeFruits(fruitA, fruitB);
      expect(merged).assertNotNull();
      expect(merged!.level).assertEqual(2);
      expect(merged!.score).assertEqual(8);
    });

    it('Different level fruits should not merge', 0, () => {
      const fruitA = new Fruit('fruit_1', 0, 200, 300);
      const fruitB = new Fruit('fruit_2', 1, 210, 300);

      expect(gameLogic.checkMerge(fruitA, fruitB)).assertFalse();

      const merged = gameLogic.mergeFruits(fruitA, fruitB);
      expect(merged).assertNull();
    });

    it('Max level fruits should not merge', 0, () => {
      const maxLevel = GameConfig.MAX_FRUIT_LEVEL;
      const fruitA = new Fruit('fruit_1', maxLevel, 200, 300);
      const fruitB = new Fruit('fruit_2', maxLevel, 210, 300);

      expect(gameLogic.checkMerge(fruitA, fruitB)).assertFalse();
    });

    it('Merge score should be correct', 0, () => {
      const initialScore = gameStatus.score;
      const fruitA = new Fruit('fruit_1', 0, 200, 300);
      const fruitB = new Fruit('fruit_2', 0, 210, 300);

      gameLogic.mergeFruits(fruitA, fruitB);

      const level1Config = GameConfig.getFruitConfig(1);
      expect(gameStatus.score).assertEqual(initialScore + (level1Config?.score || 4));
    });

    it('Process merges should remove original fruits', 0, () => {
      const fruitA = new Fruit('fruit_1', 0, 200, 300);
      const fruitB = new Fruit('fruit_2', 0, 210, 300);

      gameStatus.addFruit(fruitA);
      gameStatus.addFruit(fruitB);

      gameLogic.processMerges();

      expect(gameStatus.fruits.length).assertEqual(1);
      expect(gameStatus.fruits[0].level).assertEqual(1);
    });

    it('Sequential merge should work correctly', 0, () => {
      const fruitA = new Fruit('fruit_1', 0, 200, 300);
      const fruitB = new Fruit('fruit_2', 0, 210, 300);

      gameStatus.addFruit(fruitA);
      gameStatus.addFruit(fruitB);

      gameLogic.processMerges();

      const fruitC = new Fruit('fruit_3', 1, 200, 310);
      const fruitD = new Fruit('fruit_4', 1, 210, 310);

      gameStatus.addFruit(fruitC);
      gameStatus.addFruit(fruitD);

      gameLogic.processMerges();

      expect(gameStatus.fruits.length).assertEqual(1);
      expect(gameStatus.fruits[0].level).assertEqual(2);
    });
  });

  describe('Fruit Creation Tests', () => {
    it('Create fruit with valid level', 0, () => {
      const fruit = new Fruit('test', 0, 100, 100);
      expect(fruit.level).assertEqual(0);
      expect(fruit.radius).assertEqual(20);
      expect(fruit.score).assertEqual(2);
    });

    it('Create fruit with level 1', 0, () => {
      const fruit = new Fruit('test', 1, 100, 100);
      expect(fruit.level).assertEqual(1);
      expect(fruit.radius).assertEqual(28);
      expect(fruit.score).assertEqual(4);
    });
  });

  describe('GameConfig Tests', () => {
    it('Should have 10 fruit levels', 0, () => {
      expect(GameConfig.FRUITS.length).assertEqual(10);
      expect(GameConfig.MAX_FRUIT_LEVEL).assertEqual(9);
    });

    it('Fruit levels should be sequential', 0, () => {
      for (let i = 0; i < GameConfig.FRUITS.length; i++) {
        expect(GameConfig.FRUITS[i].level).assertEqual(i);
      }
    });
  });
}
