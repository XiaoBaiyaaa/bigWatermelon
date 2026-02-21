import { GamePage } from '../view/GamePage';

@Entry
@Component
export struct Index {
  build() {
    Column() {
      GamePage()
    }
    .width('100%')
    .height('100%')
  }
}