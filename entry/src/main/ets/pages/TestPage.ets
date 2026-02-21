import { GameIntegrationTest } from '../common/GameIntegrationTest';

class TestResult {
  name: string;
  passed: boolean;

  constructor(name: string, passed: boolean) {
    this.name = name;
    this.passed = passed;
  }
}

@Entry
@Component
export struct TestPage {
  @State testResults: TestResult[] = [];
  @State allPassed: boolean = false;

  build() {
    Column() {
      Text('合成大西瓜 - 集成测试')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 20 })

      if (this.allPassed) {
        Text('✅ 所有测试通过')
          .fontSize(20)
          .fontColor('#4CAF50')
          .margin({ bottom: 20 })
      } else {
        Text('⚠️ 部分测试失败')
          .fontSize(20)
          .fontColor('#F44336')
          .margin({ bottom: 20 })
      }

      ForEach(this.testResults, (result: TestResult, index: number) => {
        Row() {
          Text(result.name)
            .fontSize(16)
            .width(150)

          if (result.passed) {
            Text('✅ 通过')
              .fontSize(16)
              .fontColor('#4CAF50')
          } else {
            Text('❌ 失败')
              .fontSize(16)
              .fontColor('#F44336')
          }
        }
        .width('100%')
        .padding(10)
        .margin({ bottom: 5 })
        .backgroundColor('#F5F5F5')
      }, (result: TestResult, index: number) => index.toString())

      Button('重新测试')
        .fontSize(18)
        .backgroundColor('#2196F3')
        .margin({ top: 20 })
        .onClick(() => {
          this.runTests();
        })
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
  }

  aboutToAppear(): void {
    this.runTests();
  }

  private runTests(): void {
    const resultMap = GameIntegrationTest.runAllTests();
    this.testResults = [];
    resultMap.forEach((value: boolean, key: string) => {
      this.testResults.push(new TestResult(key, value));
    });
    this.allPassed = this.testResults.every(result => result.passed);
  }
}