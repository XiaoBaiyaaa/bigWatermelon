import { Fruit } from '../model/Fruit';
import { GameConfig } from '../model/GameConfig';

@Component
export struct FruitComponent {
  @Prop fruit: Fruit;

  build() {
    Stack() {
      Circle()
        .width(this.fruit.radius * 2)
        .height(this.fruit.radius * 2)
        .fill(this.fruit.color)

      Text(this.getFruitEmoji())
        .fontSize(this.fruit.radius)
        .fontWeight(FontWeight.Bold)
    }
    .width(this.fruit.radius * 2)
    .height(this.fruit.radius * 2)
    .position({
      x: this.fruit.x - this.fruit.radius,
      y: this.fruit.y - this.fruit.radius
    })
  }

  private getFruitEmoji(): string {
    const config = GameConfig.getFruitConfig(this.fruit.level);
    return config ? config.emoji : '🍎';
  }
}