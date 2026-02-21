#!/bin/bash

echo "=== 合成大西瓜项目 - 编译前检查 ==="
echo ""

errors=0
warnings=0

echo "1. 检查文件完整性..."
files=(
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
)

for file in "${files[@]}"; do
  if [ -f "$file" ]; then
    echo "  ✓ $file"
  else
    echo "  ✗ $file (文件不存在)"
    ((errors++))
  fi
done

echo ""
echo "2. 检查语法错误..."

if grep -q "void void" entry/src/main/ets/view/GamePage.ets; then
  echo "  ✗ 发现 'void void' 语法错误"
  ((errors++))
else
  echo "  ✓ 没有发现 'void void' 语法错误"
fi

if grep -q "offsetX offsetX" entry/src/main/ets/view/GamePage.ets; then
  echo "  ✗ 发现 'offsetX offsetX' 重复属性"
  ((errors++))
else
  echo "  ✓ 没有发现重复属性"
fi

echo ""
echo "3. 检查装饰器使用..."

if grep -q "@Observed" entry/src/main/ets/model/Fruit.ets; then
  echo "  ✓ Fruit 类使用了 @Observed"
else
  echo "  ⚠ Fruit 类未使用 @Observed (建议添加)"
  ((warnings++))
fi

if grep -q "@Observed" entry/src/main/ets/model/GameStatus.ets; then
  echo "  ✓ GameStatus 类使用了 @Observed"
else
  echo "  ⚠ GameStatus 类未使用 @Observed (建议添加)"
  ((warnings++))
fi

if grep -q "@Observed" entry/src/main/ets/viewmodel/GameViewModel.ets; then
  echo "  ✓ GameViewModel 类使用了 @Observed"
else
  echo "  ⚠ GameViewModel 类未使用 @Observed (建议添加)"
  ((warnings++))
fi

echo ""
echo "4. 检查导入导出..."

model_exports=$(grep -c "^export" entry/src/main/ets/model/*.ets)
viewmodel_exports=$(grep -c "^export" entry/src/main/ets/viewmodel/*.ets)
view_exports=$(grep -c "^export" entry/src/main/ets/view/*.ets)

echo "  Model 层导出: $model_exports"
echo "  ViewModel 层导出: $viewmodel_exports"
echo "  View 层导出: $view_exports"

if [ $model_exports -ge 3 ] && [ $viewmodel_exports -ge 3 ] && [ $view_exports -ge 3 ]; then
  echo "  ✓ 各层导出正常"
else
  echo "  ⚠ 部分层导出可能不完整"
  ((warnings++))
fi

echo ""
echo "5. 检查生命周期方法..."

if grep -q "aboutToAppear" entry/src/main/ets/view/GamePage.ets; then
  echo "  ✓ GamePage 实现了 aboutToAppear"
else
  echo "  ⚠ GamePage 未实现 aboutToAppear"
  ((warnings++))
fi

if grep -q "aboutToDisappear" entry/src/main/ets/view/GamePage.ets; then
  echo "  ✓ GamePage 实现了 aboutToDisappear"
else
  echo "  ⚠ GamePage 未实现 aboutToDisappear"
  ((warnings++))
fi

echo ""
echo "=== 检查结果 ==="
echo "错误: $errors"
echo "警告: $warnings"

if [ $errors -eq 0 ]; then
  echo ""
  echo "✅ 所有检查通过，项目应该可以正常编译"
  exit 0
else
  echo ""
  echo "❌ 发现 $errors 个错误，请修复后再编译"
  exit 1
fi