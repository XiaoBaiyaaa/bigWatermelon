import { Fruit } from '../model/Fruit';
import { GameConfig } from '../model/GameConfig';

export class PhysicsEngine {
  private fruits: Fruit[] = [];
  private gameWidth: number = GameConfig.GAME_WIDTH;
  private gameHeight: number = GameConfig.GAME_HEIGHT;
  private frameCount: number = 0;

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

    this.checkCollisions();

    for (const fruit of this.fruits) {
      this.enforceBoundaries(fruit);
    }

    this.frameCount++;

    if (this.frameCount % 2 === 0) {
      this.checkStability();
    }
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

        if (!fruitA.isDropping && !fruitB.isDropping) {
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

    const bothStatic = !fruitA.isDropping && !fruitB.isDropping;

    if (bothStatic) {
      return;
    }

    const totalWeight = fruitA.weight + fruitB.weight;
    const ratioA = fruitB.weight / totalWeight;
    const ratioB = fruitA.weight / totalWeight;

    fruitA.x -= nx * overlap * ratioA;
    fruitA.y -= ny * overlap * ratioA;
    fruitB.x += nx * overlap * ratioB;
    fruitB.y += ny * overlap * ratioB;

    this.enforceBoundaries(fruitA);
    this.enforceBoundaries(fruitB);

    if (!fruitA.isDropping && fruitB.isDropping) {
      if (Math.abs(fruitB.vy) < 1.0 && Math.abs(fruitB.vx) < 1.0) {
        fruitB.vx = 0;
        fruitB.vy = 0;
        fruitB.isDropping = false;
      }
      return;
    }

    if (!fruitB.isDropping && fruitA.isDropping) {
      if (Math.abs(fruitA.vy) < 1.0 && Math.abs(fruitA.vx) < 1.0) {
        fruitA.vx = 0;
        fruitA.vy = 0;
        fruitA.isDropping = false;
      }
      return;
    }

    fruitA.vx = 0;
    fruitA.vy = 0;
    fruitB.vx = 0;
    fruitB.vy = 0;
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
        const isOnGround = fruit.y + fruit.radius >= this.gameHeight - 1;
        const isSupported = this.hasSupport(fruit);

        if (!isOnGround && !isSupported) {
          fruit.isDropping = true;
          fruit.vy = 0.5;
        }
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

    for (const fruit of this.fruits) {
      if (!fruit.isDropping) {
        fruit.vx = 0;
        fruit.vy = 0;
      }
    }

    if (this.frameCount % 4 === 0) {
      this.ensureNoOverlap();
    }
  }

  private ensureNoOverlap(): void {
    for (let i = 0; i < this.fruits.length; i++) {
      for (let j = i + 1; j < this.fruits.length; j++) {
        const fruitA = this.fruits[i];
        const fruitB = this.fruits[j];

        const dx = fruitB.x - fruitA.x;
        const dy = fruitB.y - fruitA.y;
        const distance = Math.sqrt(dx * dx + dy * dy);
        const minDistance = fruitA.radius + fruitB.radius;

        if (distance < minDistance) {
          const overlap = minDistance - distance;
          const nx = dx / distance;
          const ny = dy / distance;

          if (!fruitA.isDropping && !fruitB.isDropping) {
            const ratioA = 0.5;
            const ratioB = 0.5;
            fruitA.x -= nx * overlap * ratioA;
            fruitA.y -= ny * overlap * ratioA;
            fruitB.x += nx * overlap * ratioB;
            fruitB.y += ny * overlap * ratioB;
          } else if (!fruitA.isDropping && fruitB.isDropping) {
            fruitB.x += nx * overlap;
            fruitB.y += ny * overlap;
          } else if (fruitA.isDropping && !fruitB.isDropping) {
            fruitA.x -= nx * overlap;
            fruitA.y -= ny * overlap;
          } else if (fruitA.isDropping && fruitB.isDropping) {
            const ratioA = 0.5;
            const ratioB = 0.5;
            fruitA.x -= nx * overlap * ratioA;
            fruitA.y -= ny * overlap * ratioA;
            fruitB.x += nx * overlap * ratioB;
            fruitB.y += ny * overlap * ratioB;
          }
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
        const verticalGap = (other.y - other.radius) - (fruit.y + fruit.radius);
        const horizontalOverlap = (fruit.radius + other.radius) - Math.abs(dx);

        if (verticalGap >= -2 && verticalGap <= 5 && horizontalOverlap > 0) {
          return true;
        }
      }
    }
    return false;
  }
}
