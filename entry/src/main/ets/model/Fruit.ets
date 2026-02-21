import { GameConfig } from './GameConfig';

@Observed
export class Fruit {
  id: string;
  level: number;
  x: number;
  y: number;
  vx: number;
  vy: number;
  radius: number;
  color: string;
  score: number;
  weight: number;
  isDropping: boolean;
  isMerging: boolean;

  constructor(id: string, level: number, x: number, y: number) {
    const config = GameConfig.getFruitConfig(level);
    if (!config) {
      throw new Error(`Invalid fruit level: ${level}`);
    }

    this.id = id;
    this.level = level;
    this.x = x;
    this.y = y;
    this.vx = 0;
    this.vy = 0;
    this.radius = config.radius;
    this.color = config.color;
    this.score = config.score;
    this.weight = config.weight;
    this.isDropping = false;
    this.isMerging = false;
  }

  updatePosition(): void {
    this.x += this.vx;
    this.y += this.vy;
  }

  applyGravity(): void {
    this.vy += GameConfig.GRAVITY;
  }

  applyFriction(): void {
    this.vx *= GameConfig.FRICTION;
    this.vy *= GameConfig.FRICTION;
  }

  containsPoint(px: number, py: number): boolean {
    const dx = px - this.x;
    const dy = py - this.y;
    return dx * dx + dy * dy <= this.radius * this.radius;
  }

  distanceTo(other: Fruit): number {
    const dx = this.x - other.x;
    const dy = this.y - other.y;
    return Math.sqrt(dx * dx + dy * dy);
  }

  isCollidingWith(other: Fruit): boolean {
    return this.distanceTo(other) < (this.radius + other.radius);
  }

  clone(): Fruit {
    const cloned = new Fruit(this.id, this.level, this.x, this.y);
    cloned.vx = this.vx;
    cloned.vy = this.vy;
    cloned.isDropping = this.isDropping;
    cloned.isMerging = this.isMerging;
    return cloned;
  }
}