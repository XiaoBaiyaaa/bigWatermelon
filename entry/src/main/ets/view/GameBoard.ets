import { FruitComponent } from './FruitComponent';
import { GameConfig } from '../model/GameConfig';
import { Fruit } from '../model/Fruit';

@Component
export struct GameBoard {
  @Link fruits: Fruit[];

  build() {
    Stack() {
      ForEach(this.fruits, (fruit: Fruit) => {
        FruitComponent({ fruit: fruit })
      }, (fruit: Fruit) => fruit.id)
    }
    .width(GameConfig.GAME_WIDTH)
    .height(GameConfig.GAME_HEIGHT)
    .backgroundColor('#F5F5DC')
    .border({ width: 2, color: '#8B4513' })
    .borderRadius(10)
  }
}