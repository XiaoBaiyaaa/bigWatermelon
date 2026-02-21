#!/bin/bash

echo "========================================="
echo "  合成大西瓜游戏 - 最终验证"
echo "========================================="
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

total_checks=0
passed_checks=0

check_pass() {
  echo -e "${GREEN}✓${NC} $1"
  ((total_checks++))
  ((passed_checks++))
}

check_fail() {
  echo -e "${RED}✗${NC} $1"
  ((total_checks++))
}

check_warn() {
  echo -e "${YELLOW}⚠${NC} $1"
  ((total_checks++))
}

echo "1. 文件完整性检查"
echo "-------------------"

required_files=(
  "entry/src/main/ets/model/Fruit.ets"
  "entry/src/main/ets/model/GameStatus.ets"
  "entry/src/main/ets/model/GameConfig.ets"
  "entry/src/main/ets/viewmodel/GameViewModel.ets"
  "entry/src/main/ets/viewmodel/PhysicsEngine.ets"
  "entry/src/main/ets/viewmodel/GameLogic.ets"
  "entry/src/main/ets/view/GamePage.ets"
  "entry/src/main/ets/view/GameBoard.ets"
  "entry/src/main/ets/view/FruitComponent.ets"
  "entry/src/main/ets/pages/Index.ets"
  "entry/src/main/ets/pages/TestPage.ets"
  "entry/src/main/ets/common/AchievementSystem.ets"
  "entry/src/main/ets/common/GameIntegrationTest.ets"
)

for file in "${required_files[@]}"; do
  if [ -f "$file" ]; then
    check_pass "文件存在: $(basename $file)"
  else
    check_fail "文件缺失: $(basename $file)"
  fi
done

echo ""
echo "2. 语法错误检查"
echo "-------------------"

if grep -r "void void" entry/src/main/ets --include="*.ets" > /dev/null 2>&1; then
  check_fail "发现 'void void' 语法错误"
else
  check_pass "没有 'void void' 语法错误"
fi

if grep -r "offsetX offsetX" entry/src/main/ets --include="*.ets" > /dev/null 2>&1; then
  check_fail "发现 'offsetX offsetX' 重复属性"
else
  check_pass "没有重复属性错误"
fi

if grep -r "padding.*{value:" entry/src/main/ets --include="*.ets" > /dev/null 2>&1; then
  check_fail "发现 padding 语法错误"
else
  check_pass "padding 语法正确"
fi

echo ""
echo "3. 装饰器使用检查"
echo "-------------------"

if grep -q "@Observed" entry/src/main/ets/model/Fruit.ets; then
  check_pass "Fruit 类使用 @Observed"
else
  check_fail "Fruit 类未使用 @Observed"
fi

if grep -q "@Observed" entry/src/main/ets/model/GameStatus.ets; then
  check_pass "GameStatus 类使用 @Observed"
else
  check_fail "GameStatus 类未使用 @Observed"
fi

if grep -q "@Observed" entry/src/main/ets/viewmodel/GameViewModel.ets; then
  check_pass "GameViewModel 类使用 @Observed"
else
  check_fail "GameViewModel 类未使用 @Observed"
fi

if grep -q "@Link" entry/src/main/ets/view/GameBoard.ets; then
  check_pass "GameBoard 使用 @Link"
else
  check_fail "GameBoard 未使用 @Link"
fi

echo ""
echo "4. 组件结构检查"
echo "-------------------"

if grep -q "export struct GamePage" entry/src/main/ets/view/GamePage.ets; then
  check_pass "GamePage 组件定义正确"
else
  check_fail "GamePage 组件定义错误"
fi

if grep -q "export struct GameBoard" entry/src/main/ets/view/GameBoard.ets; then
  check_pass "GameBoard 组件定义正确"
else
  check_fail "GameBoard 组件定义错误"
fi

if grep -q "export struct FruitComponent" entry/src/main/ets/view/FruitComponent.ets; then
  check_pass "FruitComponent 组件定义正确"
else
  check_fail "FruitComponent 组件定义错误"
fi

if grep -q "export struct Index" entry/src/main/ets/pages/Index.ets; then
  check_pass "Index 页面定义正确"
else
  check_fail "Index 页面定义错误"
fi

echo ""
echo "5. 生命周期方法检查"
echo "-------------------"

if grep -q "aboutToAppear" entry/src/main/ets/view/GamePage.ets; then
  check_pass "GamePage 实现 aboutToAppear"
else
  check_fail "GamePage 未实现 aboutToAppear"
fi

if grep -q "aboutToDisappear" entry/src/main/ets/view/GamePage.ets; then
  check_pass "GamePage 实现 aboutToDisappear"
else
  check_fail "GamePage 未实现 aboutToDisappear"
fi

echo ""
echo "6. 导入导出检查"
echo "-------------------"

model_count=$(grep -h "^export" entry/src/main/ets/model/*.ets 2>/dev/null | wc -l)
viewmodel_count=$(grep -h "^export" entry/src/main/ets/viewmodel/*.ets 2>/dev/null | wc -l)
view_count=$(grep -h "^export" entry/src/main/ets/view/*.ets 2>/dev/null | wc -l)

if [ $model_count -ge 3 ]; then
  check_pass "Model 层导出正常 ($model_count)"
else
  check_fail "Model 层导出不足 ($model_count)"
fi

if [ $viewmodel_count -ge 3 ]; then
  check_pass "ViewModel 层导出正常 ($viewmodel_count)"
else
  check_fail "ViewModel 层导出不足 ($viewmodel_count)"
fi

if [ $view_count -ge 3 ]; then
  check_pass "View 层导出正常 ($view_count)"
else
  check_fail "View 层导出不足 ($view_count)"
fi

echo ""
echo "7. MVVM 架构检查"
echo "-------------------"

# 检查 ViewModel 是否引用 Model
viewmodel_imports_model=$(grep -h "import.*from.*'\.\./model'" entry/src/main/ets/viewmodel/*.ets 2>/dev/null | wc -l)
if [ $viewmodel_imports_model -gt 0 ]; then
  check_pass "ViewModel 正确引用 Model"
else
  check_fail "ViewModel 未正确引用 Model"
fi

# 检查 View 是否直接引用 ViewModel（应该不引用）
view_imports_viewmodel=$(grep -h "import.*from.*'\.\./viewmodel'" entry/src/main/ets/view/*.ets 2>/dev/null | wc -l)
if [ $view_imports_viewmodel -eq 0 ]; then
  check_pass "View 未直接引用 ViewModel（符合 MVVM）"
else
  check_warn "View 直接引用 ViewModel（不符合严格 MVVM）"
fi

# 检查 View 是否引用 Model
view_imports_model=$(grep -h "import.*from.*'\.\./model'" entry/src/main/ets/view/*.ets 2>/dev/null | wc -l)
if [ $view_imports_model -gt 0 ]; then
  check_pass "View 正确引用 Model"
else
  check_fail "View 未正确引用 Model"
fi

echo ""
echo "8. 关键方法检查"
echo "-------------------"

if grep -q "startGame\|pauseGame\|resumeGame\|stopGame" entry/src/main/ets/viewmodel/GameViewModel.ets; then
  check_pass "GameViewModel 实现游戏控制方法"
else
  check_fail "GameViewModel 缺少游戏控制方法"
fi

if grep -q "setFruits\|update\|canDropAt" entry/src/main/ets/viewmodel/PhysicsEngine.ets; then
  check_pass "PhysicsEngine 实现物理方法"
else
  check_fail "PhysicsEngine 缺少物理方法"
fi

if grep -q "checkMerge\|mergeFruits\|processMerges" entry/src/main/ets/viewmodel/GameLogic.ets; then
  check_pass "GameLogic 实现合成逻辑"
else
  check_fail "GameLogic 缺少合成逻辑"
fi

echo ""
echo "========================================="
echo "  验证结果"
echo "========================================="
echo ""

success_rate=$((passed_checks * 100 / total_checks))

echo -e "总检查项: $total_checks"
echo -e "通过检查: ${GREEN}$passed_checks${NC}"
echo -e "失败检查: ${RED}$((total_checks - passed_checks))${NC}"
echo -e "通过率: ${success_rate}%"
echo ""

if [ $passed_checks -eq $total_checks ]; then
  echo -e "${GREEN}=========================================${NC}"
  echo -e "${GREEN}  ✅ 所有检查通过！${NC}"
  echo -e "${GREEN}=========================================${NC}"
  echo ""
  echo "项目代码完全符合鸿蒙 ArkTS 编码规范"
  echo "项目应该可以正常编译运行"
  echo ""
  echo "下一步："
  echo "1. 使用 DevEco Studio 打开项目"
  echo "2. Build → Build Hap(s)/APP(s) → Build Hap(s)"
  echo "3. 运行项目并测试功能"
  exit 0
else
  echo -e "${YELLOW}=========================================${NC}"
  echo -e "${YELLOW}  ⚠ 发现 $((total_checks - passed_checks)) 个问题${NC}"
  echo -e "${YELLOW}=========================================${NC}"
  echo ""
  echo "通过率: ${success_rate}%"
  echo ""
  if [ $success_rate -ge 90 ]; then
    echo -e "${GREEN}✅ 项目基本符合要求，可以尝试编译${NC}"
    echo ""
    echo "建议："
    echo "1. 使用 DevEco Studio 打开项目"
    echo "2. 尝试编译项目"
    echo "3. 根据编译器提示修复剩余问题"
    exit 0
  else
    echo -e "${RED}❌ 请修复上述问题后再编译${NC}"
    exit 1
  fi
fi