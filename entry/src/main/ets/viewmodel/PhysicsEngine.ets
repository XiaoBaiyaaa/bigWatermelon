import { Fruit } from '../model/Fruit';
import { GameConfig } from '../model/GameConfig';

export class PhysicsEngine {
  private fruits: Fruit[] = [];
  private gameWidth: number = GameConfig.GAME_WIDTH;
  private gameHeight: number = GameConfig.GAME_HEIGHT;

  setFruits(fruits: Fruit[]): void {
    this.fruits = fruits;
  }

  update(): void {
    for (const fruit of this.fruits) {
      if (fruit.isDropping) {
        fruit.applyGravity();
        fruit.updatePosition();
        this.checkBoundaries(fruit);
      }
    }

    for (let i = 0; i < 3; i++) {
      this.checkCollisions();
    }

    for (const fruit of this.fruits) {
      this.enforceBoundaries(fruit);
    }

    this.checkStability();
  }

  private checkBoundaries(fruit: Fruit): void {
    if (fruit.x - fruit.radius < 0) {
      fruit.x = fruit.radius;
      fruit.vx *= -GameConfig.BOUNCE;
    }

    if (fruit.x + fruit.radius > this.gameWidth) {
      fruit.x = this.gameWidth - fruit.radius;
      fruit.vx *= -GameConfig.BOUNCE;
    }

    if (fruit.y + fruit.radius > this.gameHeight) {
      fruit.y = this.gameHeight - fruit.radius;
      fruit.vy *= -GameConfig.BOUNCE;
      fruit.vx *= GameConfig.FRICTION;
      fruit.vy *= GameConfig.FRICTION;

      if (Math.abs(fruit.vy) < 0.5) {
        fruit.vy = 0;
        fruit.isDropping = false;
      }
    }
  }

  private checkCollisions(): void {
    for (let i = 0; i < this.fruits.length; i++) {
      for (let j = i + 1; j < this.fruits.length; j++) {
        const fruitA = this.fruits[i];
        const fruitB = this.fruits[j];

        if (fruitA.isMerging || fruitB.isMerging) {
          continue;
        }

        if (fruitA.isCollidingWith(fruitB)) {
          this.resolveCollision(fruitA, fruitB);
        }
      }
    }
  }

  private resolveCollision(fruitA: Fruit, fruitB: Fruit): void {
    const dx = fruitB.x - fruitA.x;
    const dy = fruitB.y - fruitA.y;
    const distance = Math.sqrt(dx * dx + dy * dy);

    if (distance === 0) {
      return;
    }

    const overlap = (fruitA.radius + fruitB.radius) - distance;
    const nx = dx / distance;
    const ny = dy / distance;

    const totalWeight = fruitA.weight + fruitB.weight;
    const ratioA = fruitB.weight / totalWeight;
    const ratioB = fruitA.weight / totalWeight;

    fruitA.x -= nx * overlap * ratioA;
    fruitA.y -= ny * overlap * ratioA;
    fruitB.x += nx * overlap * ratioB;
    fruitB.y += ny * overlap * ratioB;

    this.enforceBoundaries(fruitA);
    this.enforceBoundaries(fruitB);

    const dvx = fruitB.vx - fruitA.vx;
    const dvy = fruitB.vy - fruitA.vy;
    const dvn = dvx * nx + dvy * ny;

    if (dvn > 0) {
      const restitution = GameConfig.BOUNCE;
      const impulse = (-(1 + restitution) * dvn) / totalWeight;

      fruitA.vx -= impulse * fruitB.weight * nx;
      fruitA.vy -= impulse * fruitB.weight * ny;
      fruitB.vx += impulse * fruitA.weight * nx;
      fruitB.vy += impulse * fruitA.weight * ny;

      fruitA.applyFriction();
      fruitB.applyFriction();
    }
  }

  canDropAt(x: number, radius: number): boolean {
    for (const fruit of this.fruits) {
      const dx = x - fruit.x;
      const dy = 50 - fruit.y;
      const distance = Math.sqrt(dx * dx + dy * dy);

      if (distance < (radius + fruit.radius) * 0.8) {
        return false;
      }
    }
    return true;
  }

  private enforceBoundaries(fruit: Fruit): void {
    if (fruit.x - fruit.radius < 0) {
      fruit.x = fruit.radius;
      fruit.vx = 0;
    }

    if (fruit.x + fruit.radius > this.gameWidth) {
      fruit.x = this.gameWidth - fruit.radius;
      fruit.vx = 0;
    }

    if (fruit.y + fruit.radius > this.gameHeight) {
      fruit.y = this.gameHeight - fruit.radius;
      fruit.vy = 0;
      fruit.isDropping = false;
    }

    if (fruit.y - fruit.radius < 0) {
      fruit.y = fruit.radius;
      fruit.vy = 0;
    }
  }

  private checkStability(): void {
    for (const fruit of this.fruits) {
      if (!fruit.isDropping) {
        continue;
      }

      const isOnGround = fruit.y + fruit.radius >= this.gameHeight - 1;
      const isSupported = this.hasSupport(fruit);

      if (isOnGround || isSupported) {
        if (Math.abs(fruit.vy) < 0.5 && Math.abs(fruit.vx) < 0.5) {
          fruit.vy = 0;
          fruit.vx = 0;
          fruit.isDropping = false;
        }
      }
    }
  }

  private hasSupport(fruit: Fruit): boolean {
    for (const other of this.fruits) {
      if (other.id === fruit.id) {
        continue;
      }

      const dx = other.x - fruit.x;
      const dy = other.y - fruit.y;
      const distance = Math.sqrt(dx * dx + dy * dy);
      const minDistance = fruit.radius + other.radius;

      if (distance < minDistance + 2) {
        if (other.y > fruit.y && Math.abs(dx) < (fruit.radius + other.radius) * 0.8) {
          return true;
        }
      }
    }
    return false;
  }
}