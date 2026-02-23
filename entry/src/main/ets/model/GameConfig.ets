export interface FruitConfig {
  level: number;
  name: string;
  radius: number;
  color: string;
  score: number;
  weight: number;
  emoji: string;
}

export class GameConfig {
  static readonly FRUITS: FruitConfig[] = [
    { level: 0, name: '葡萄', radius: 20, color: '#9B59B6', score: 2, weight: 1, emoji: '🍇' },
    { level: 1, name: '樱桃', radius: 28, color: '#E74C3C', score: 4, weight: 2, emoji: '🍒' },
    { level: 2, name: '橘子', radius: 36, color: '#F39C12', score: 8, weight: 3, emoji: '🍊' },
    { level: 3, name: '柠檬', radius: 44, color: '#F1C40F', score: 16, weight: 4, emoji: '🍋' },
    { level: 4, name: '猕猴桃', radius: 52, color: '#8E44AD', score: 32, weight: 5, emoji: '🥝' },
    { level: 5, name: '番茄', radius: 60, color: '#E67E22', score: 64, weight: 6, emoji: '🍅' },
    { level: 6, name: '桃子', radius: 68, color: '#FF6B6B', score: 128, weight: 7, emoji: '🍑' },
    { level: 7, name: '菠萝', radius: 76, color: '#F39C12', score: 256, weight: 8, emoji: '🍍' },
    { level: 8, name: '椰子', radius: 84, color: '#D35400', score: 512, weight: 9, emoji: '🥥' },
    { level: 9, name: '大西瓜', radius: 92, color: '#2ECC71', score: 1024, weight: 10, emoji: '🍉' }
  ];

  static readonly GAME_WIDTH: number = 400;
  static readonly GAME_HEIGHT: number = 600;
  static readonly GRAVITY: number = 0.5;
  static readonly FRICTION: number = 0.99;
  static readonly BOUNCE: number = 0.3;
  static readonly MAX_FRUIT_LEVEL: number = 9;
  static readonly INITIAL_FRUIT_LEVEL: number = 0;

  static getFruitConfig(level: number): FruitConfig | null {
    if (level < 0 || level >= GameConfig.FRUITS.length) {
      return null;
    }
    return GameConfig.FRUITS[level];
  }

  static getNextFruitConfig(currentLevel: number): FruitConfig | null {
    return GameConfig.getFruitConfig(currentLevel + 1);
  }
}