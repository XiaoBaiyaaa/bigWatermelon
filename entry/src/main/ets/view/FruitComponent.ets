import { Fruit } from '../model/Fruit';

@Component
export struct FruitComponent {
  @Prop fruit: Fruit;

  build() {
    Circle()
      .width(this.fruit.radius * 2)
      .height(this.fruit.radius * 2)
      .fill(this.fruit.color)
      .position({
        x: this.fruit.x - this.fruit.radius,
        y: this.fruit.y - this.fruit.radius
      })
  }
}