export interface Achievement {
  id: string;
  name: string;
  description: string;
  icon: string;
  condition: (score: number, comboCount: number) => boolean;
  unlocked: boolean;
}

export class AchievementSystem {
  private achievements: Achievement[] = [];
  private score: number = 0;
  private comboCount: number = 0;

  constructor() {
    this.initAchievements();
  }

  private initAchievements(): void {
    this.achievements = [
      {
        id: 'first_score',
        name: '初出茅庐',
        description: '获得10分',
        icon: '🌱',
        condition: (score: number, comboCount: number) => score >= 10,
        unlocked: false
      },
      {
        id: 'combo_master',
        name: '连击大师',
        description: '达成5连击',
        icon: '🔥',
        condition: (score: number, comboCount: number) => comboCount >= 5,
        unlocked: false
      },
      {
        id: 'score_100',
        name: '小有成就',
        description: '获得100分',
        icon: '⭐',
        condition: (score: number, comboCount: number) => score >= 100,
        unlocked: false
      },
      {
        id: 'score_1000',
        name: '合成高手',
        description: '获得1000分',
        icon: '🏆',
        condition: (score: number, comboCount: number) => score >= 1000,
        unlocked: false
      }
    ];
  }

  updateGameState(score: number, comboCount: number): Achievement[] {
    this.score = score;
    this.comboCount = comboCount;

    const newlyUnlocked: Achievement[] = [];

    for (const achievement of this.achievements) {
      if (!achievement.unlocked && achievement.condition(score, comboCount)) {
        achievement.unlocked = true;
        newlyUnlocked.push(achievement);
      }
    }

    return newlyUnlocked;
  }

  getAchievements(): Achievement[] {
    return this.achievements;
  }

  getUnlockedAchievements(): Achievement[] {
    return this.achievements.filter(a => a.unlocked);
  }

  getLockedAchievements(): Achievement[] {
    return this.achievements.filter(a => !a.unlocked);
  }

  reset(): void {
    this.achievements.forEach(a => a.unlocked = false);
    this.score = 0;
    this.comboCount = 0;
  }

  addCustomAchievement(achievement: Achievement): void {
    this.achievements.push(achievement);
  }
}