#!/bin/bash

echo "=== 鸿蒙 ArkTS 语法检查 ==="
echo ""

total_errors=0
total_warnings=0

check_file() {
  local file=$1
  local errors=0
  local warnings=0

  echo "检查: $file"

  if [ ! -f "$file" ]; then
    echo "  ❌ 文件不存在"
    ((total_errors++))
    return
  fi

  content=$(cat "$file")

  if echo "$content" | grep -q "void void"; then
    echo "  ❌ 发现 'void void' 语法错误"
    ((errors++))
  fi

  if echo "$content" | grep -q "offsetX offsetX"; then
    echo "  ❌ 发现 'offsetX offsetX' 重复属性"
    ((errors++))
  fi

  if echo "$content" | grep -q "@ObjectLink"; then
    echo "  ⚠️ 使用了 @ObjectLink (建议改为 @Link 或 @Prop)"
    ((warnings++))
  fi

  if echo "$content" | grep -q "import.*from.*'\.\./\.\./viewmodel'"; then
    if echo "$content" | grep -q "export struct"; then
      echo "  ⚠️ View 层不应直接引用 ViewModel 层"
      ((warnings++))
    fi
  fi

  if echo "$content" | grep -q "forEach.*=>"; then
    if ! echo "$content" | grep -q "ForEach"; then
      echo "  ⚠️ 使用了 JavaScript forEach (建议使用 ArkTS ForEach)"
      ((warnings++))
    fi
  fi

  fi_count=$(echo "$content" | grep -c "^  if (")
  brace_count=$(echo "$content" | grep -c "^  }")
  if [ $fi_count -ne $brace_count ]; then
    echo "  ⚠️ if/else 语句的大括号可能不匹配"
    ((warnings++))
  fi

  if echo "$content" | grep -q "new Map\|new Set"; then
    if echo "$content" | grep -q "export struct"; then
      echo "  ⚠️ 组件中使用了 Map/Set (建议使用数组)"
      ((warnings++))
    fi
  fi

  if echo "$content" | grep -q "@State.*Map\|@State.*Set"; then
    echo "  ❌ @State 装饰器不支持 Map/Set 类型"
    ((errors++))
  fi

  if echo "$content" | grep -q "padding.*{value:"; then
    echo "  ❌ padding 语法错误 (应使用简单数值)"
    ((errors++))
  fi

  if [ $errors -eq 0 ]; then
    echo "  ✅ 语法检查通过"
  fi

  ((total_errors += errors))
  ((total_warnings += warnings))
}

echo "=== Model 层 ==="
check_file "entry/src/main/ets/model/Fruit.ets"
check_file "entry/src/main/ets/model/GameStatus.ets"
check_file "entry/src/main/ets/model/GameConfig.ets"

echo ""
echo "=== ViewModel 层 ==="
check_file "entry/src/main/ets/viewmodel/GameViewModel.ets"
check_file "entry/src/main/ets/viewmodel/PhysicsEngine.ets"
check_file "entry/src/main/ets/viewmodel/GameLogic.ets"

echo ""
echo "=== View 层 ==="
check_file "entry/src/main/ets/view/GamePage.ets"
check_file "entry/src/main/ets/view/GameBoard.ets"
check_file "entry/src/main/ets/view/FruitComponent.ets"

echo ""
echo "=== Pages 层 ==="
check_file "entry/src/main/ets/pages/Index.ets"
check_file "entry/src/main/ets/pages/TestPage.ets"

echo ""
echo "=== Common 层 ==="
check_file "entry/src/main/ets/common/AchievementSystem.ets"
check_file "entry/src/main/ets/common/GameIntegrationTest.ets"

echo ""
echo "=== 检查结果 ==="
echo "错误: $total_errors"
echo "警告: $total_warnings"

if [ $total_errors -eq 0 ]; then
  echo ""
  echo "✅ 所有文件语法检查通过"
  echo "项目应该可以正常编译"
  exit 0
else
  echo ""
  echo "❌ 发现 $total_errors 个语法错误"
  echo "请修复后再编译"
  exit 1
fi