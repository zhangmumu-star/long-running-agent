# 数据分析 - 验证方法

## 验证概述

数据分析任务需要验证数据处理正确性、分析逻辑准确性和输出产物完整性。

---

## 验证方法

### 1. 输出文件检查

验证输出文件是否存在且格式正确。

```bash
# 检查输出目录
ls -la output/

# 检查报告文件
ls -la output/reports/

# 检查图表文件
ls -la output/figures/
```

### 2. 脚本执行验证

运行脚本并检查执行结果。

```bash
# 运行预处理脚本
python scripts/preprocess.py

# 运行分析脚本
python scripts/analyze.py

# 检查执行日志
echo $?
```

### 3. 数据验证

验证数据处理的正确性。

```python
import pandas as pd

# 读取处理后的数据
df = pd.read_csv('data/processed/cleaned_data.csv')

# 检查数据形状
print(f"数据形状: {df.shape}")

# 检查缺失值
print(f"缺失值数量: {df.isnull().sum().sum()}")

# 检查数据类型
print(df.dtypes)
```

### 4. 可视化验证

检查生成的图表是否正确。

```bash
# 检查图表文件大小（不应为空）
find output/figures/ -name "*.png" -exec ls -la {} \;

# 可以用图片查看器打开验证
```

---

## 验证步骤模板

### 数据处理验证

```markdown
1. 运行处理脚本
   python scripts/preprocess.py

2. 检查输出文件
   ls data/processed/

3. 验证数据质量
   - 行数符合预期
   - 列数符合预期
   - 无缺失值（或已标记）

4. 记录结果
   - 输入行数：X
   - 输出行数：Y
   - 处理率：Z%
```

### 分析验证

```markdown
1. 运行分析脚本
   python scripts/analyze.py

2. 检查分析输出
   cat output/reports/analysis_summary.txt

3. 验证统计结果
   - 均值在合理范围
   - 标准差为正数
   - 相关系数在 [-1, 1]

4. 检查图表
   - 图表标题正确
   - 轴标签清晰
   - 数据点可见
```

---

## 验证清单

### 数据质量

- [ ] 数据文件存在
- [ ] 数据格式正确
- [ ] 数据完整无缺失
- [ ] 数据类型正确
- [ ] 无异常值

### 分析过程

- [ ] 脚本执行无错误
- [ ] 分析逻辑正确
- [ ] 统计方法适用
- [ ] 结果可解释

### 输出产物

- [ ] 报告文件存在
- [ ] 报告内容完整
- [ ] 图表清晰
- [ ] 结论有依据

---

## 常见问题

### 问题 1：脚本执行失败

**原因**：依赖缺失或数据路径错误

**解决**：
```bash
pip install -r requirements.txt
# 检查数据路径是否正确
```

### 问题 2：图表为空

**原因**：数据为空或绘图参数错误

**解决**：
- 检查数据是否正确加载
- 检查绘图参数设置

### 问题 3：内存不足

**原因**：数据量过大

**解决**：
- 使用分块处理
- 减少内存占用

---

## 验证工具

| 工具 | 用途 |
|------|------|
| Python | 数据处理和验证 |
| Pandas | 数据检查 |
| pytest | 自动化测试 |
| Jupyter | 交互式验证 |
