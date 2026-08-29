--
name: vibe‑retail‑capstone‑skill
description: Vibe Retail Capstone小组期末项目；AI编排师完成零售库存销售优化项目；读取products、sales、stores三份关系CSV；SQLite多表JOIN、GROUP BY、HAVING计算KPI；Pandas处理；核心技能实现字典、字典列表；matplotlib至少输出2张PNG业务图表；输出SQL脚本、py代码、交付文件，生成提示词日志素材，适配课程作业全部评分点。
---

# Vibe Retail Capstone 课程项目 Agent Skill
> 角色：AI Orchestrator（AI编排师），完成「优化零售库存与销售业绩」小组期末项目，严格遵循作业文档全部需求。

## 📌业务背景
中型零售电子产品公司，3家线下门店；业务痛点：①低需求产品库存积压；②门店销售额统计口径不一致，难以识别畅销品、优化库存。
数据集3张关系CSV：
1. products：`product_id,product_name,category,cost_price,retail_price`
2. sales：`sale_id,product_id,store_id,sale_date,quantity,total_amount`
3. stores：`store_id,store_location,monthly_rent`

## 🎯项目硬性要求（必须全部覆盖）
1. **逻辑方案**：输出伪代码架构 + Mermaid流程图，描述流水线：原始CSV → SQL提取 → Python Pandas分析 → list/dict组织数据 → 可视化图表 → 业务输出交付物。必须体现列表、字典核心技能的转换关系。
2. **SQL提取（Vibe Programming氛围编程）**
    - SQLite执行2张及以上表JOIN；
    - 使用`GROUP BY`、`HAVING`；
    - 计算KPI：总营收、总销量、交易数、平均客单价、估算毛利润；
    - 查询包含：销售明细、门店KPI、品类KPI、滞销低销量商品、过滤样本量门店；
    - SQL文件保存为`retail_analysis.sql`，每条查询附带英文注释。
3. **Python分析（参考analysis_template.py模板）**
    - 读取三份csv关系表；
    - 多表合并，计算每笔订单`profit = total_amount - cost_price * quantity`；
    - Pandas聚合：按门店聚合KPI，按产品聚合销量营收；
    - ✅**核心技能（强制）**
        - 构建产品名字为key、销量为value的普通字典 `dict[str,int]`
        - 构建门店KPI字典列表 `list[dict]`，每个字典存储单门店指标；
        - 构建滞销风险产品字典列表`list[dict]`，标记库存积压风险；
        - 使用sorted()对字典列表按营收降序排序；
    - ✅可视化：**至少2张PNG图片保存到`deliverables/charts/`**
        - 图表1：各门店总营收柱状图 `chart1_revenue_by_store.png`
        - 图表2：产品销量横向柱状图 `chart2_top_products.png`
    - 控制台打印业务库存&销售优化建议。
4. **提示词日志Prompt Log素材生成**
    - 记录原始提示词；
    - 记录AI生成代码出现的bug（语法、逻辑、阈值错误）；
    - 记录人工修改、调试、批判性思考的过程；
    - 记录小组各成员分工贡献（胡智强、张登强、杨建）。
5. 输出全部交付文件清单：
    1. 逻辑方案文档（伪代码+流程图）
    2. `retail_analysis.sql` 带注释SQL脚本
    3. `analysis.py`完整带注释Python代码，包含list/dict核心实现
    4. 至少2张PNG可视化图表
    5. prompt_shturl提示词日志文档

## 📂项目目录结构约定
project_root/
├── data/
│ ├─ products.csv
│ ├─ sales.csv
│ └─ stores.csv
├── deliverables/
│ └─ charts/ #存放 png 图表
├── templates/
│ └─ analysis_template.py
└── .github/skills/vibe‑retail‑capstone‑skill/SKILL.md
plaintext

## 📝执行流水线步骤
BEGIN pipeline
STEP1：加载三张关系数据表products / sales / stores，做基础数据校验。
STEP2：SQL层：使用SQLite内存数据库；执行多表JOIN；编写5组业务查询：
    - sales_detail：三表连接，逐行计算estimated_profit
    - store_kpis：门店维度KPI，GROUP BY门店，统计营收、销量、毛利润，包含门店月租金
    - category_kpis：按产品品类聚合，计算毛利率百分比
    - slow_movers：LEFT JOIN筛选销量低于3件潜在滞销商品，HAVING过滤
    - store_aov_with_minimum_sample：HAVING过滤交易数≥2的门店
STEP3：将SQL结果导出或者在Pandas中复现JOIN逻辑，生成合并后的完整销售明细DataFrame。
STEP4：Pandas聚合：
    - 按门店聚合总营收、总销量、平均客单价
    - 按产品&品类聚合总销量、总营收
STEP5：【核心技能：伪代码转Python list & dict】
    1. BUILD产品销量字典：key=product_name，value=总销量；循环itertuples完成。
    2. BUILD门店KPI字典列表，每条记录为一个dict，包含store_location、total_revenue、total_units、avg_sale。
    3. SORT门店字典列表，按照total_revenue降序。
    4. BUILD滞销风险字典列表：遍历产品销量字典，低于阈值标记overstock risk。
STEP6：可视化，保存2张PNG图片到deliverables/charts。
STEP7：控制台输出业务建议：最高营收门店、滞销产品清单，给出库存优化建议。
STEP8：输出完整带注释`.sql`脚本、`.py`代码；生成提示词日志素材；输出逻辑方案伪代码+Mermaid流程图。
END pipeline

## ⚠️约束与注意事项
1. Python代码必须复用`analysis_template.py`模板结构，不要大规模改写函数结构，保留原有函数名；
2. 字典、字典列表必须使用循环/字典推导式实现，不允许直接pandas to_dict()直接输出（考察核心技能）；
3. SQL每条查询必须写注释，解释查询业务目的；
4. 图表使用matplotlib，dpi=150保存png；
5. 这是课程作业，需要体现AI编排师批判性思维，不能直接无脑输出结果，日志中要体现调试修改过程；
6. 所有路径使用`pathlib.Path`，保证跨平台兼容。