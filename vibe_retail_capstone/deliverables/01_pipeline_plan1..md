# 流水线方案 — 第 08 组

项目： 优化零售库存 & 销售表现
成员：

| 姓名   | 角色 / 贡献                                                                                                         |
| :------- | :-------------------------------------------------------------------------------------------------------------------- |
| 胡智强 |  负责。   |
| 张登强 | 负责。 |
| 杨建   | 负责。   
| 刘小二 | 负责输出逻辑方案，核对检查点。                    |

# 交付成果汇总表

表格

| 序号 | 交付内容               | 文件格式                 |
| :----: | ------------------------ | -------------------------- |
|  1  | 逻辑方案 / 流程图      | 01_pipeline_plan.pdf          |
|  2  | SQL 查询脚本           | 02_queries.sql           |
|  3  | Python 分析代码        | 03_analysis.py          |
|  4  | 可视化图表             | deliverables/charts/|
|  5  | AI 提示词日志          | 04_prompt_log.pdf         |
|  6  | 代码附件 | https://github.com/canvas0607/dsci5900-final |

## 1. 业务问题

1. 哪些产品的销量最高 / 最低？
2. 哪家门店创造的营收、毛利润最高，门店经营表现如何？
3. 哪些产品存在库存积压风险（低销量 + 高库存）？
4. 基于历史销售，识别未来短期可能库存紧张的商品，给出备货建议。

## 2. 数据流水线流程图

```mermaid
flowchart LR
    A["原始 CSV 数据表<br/>产品表 · 销售表 · 门店表"]
    B["数据验证<br/>字段类型 · 主键 · 外键 · 销售金额"]
    C["SQLite 数据库<br/>建立关系表并导入数据"]
    D["SQL 数据提取<br/>JOIN · GROUP BY · HAVING"]
    E["Python / Pandas 分析<br/>筛选 · 排序 · 分组 · 聚合"]
    F["列表与字典<br/>产品销量 · 门店指标 · 风险标记"]
    G["最终输出<br/>CSV · 图表 · 分析报告 · 业务建议"]

    A --> B --> C --> D --> E --> F --> G

    classDef source fill:#E3F2FD,stroke:#455A64,color:#172033,stroke-width:1.5px;
    classDef validate fill:#E8F5E9,stroke:#455A64,color:#172033,stroke-width:1.5px;
    classDef sql fill:#FFF3E0,stroke:#455A64,color:#172033,stroke-width:1.5px;
    classDef python fill:#F3E5F5,stroke:#455A64,color:#172033,stroke-width:1.5px;
    classDef structure fill:#E0F2F1,stroke:#455A64,color:#172033,stroke-width:1.5px;
    classDef output fill:#FFFDE7,stroke:#455A64,color:#172033,stroke-width:1.5px;

    class A source;
    class B validate;
    class C,D sql;
    class E python;
    class F structure;
    class G output;
```

## 3. 伪代码架构方案（必填）

plaintext

```
BEGIN retail_inventory_sales_pipeline

STEP 1: 原始数据加载与数据校验
- 读取4份csv文件：products.csv、sales.csv、stores.csv、inventory.csv
- 校验主键唯一性、外键关联完整性
- 校验销售quantity>0、total_amount金额核对、库存数量非负
- 过滤无效脏数据

STEP 2: SQLite数据库与SQL数据提取
- 将清洗后csv数据导入SQLite数据库
- JOIN sales、products、stores多表，生成完整销售明细
- GROUP BY门店，计算：总销量、总营收、交易笔数、估算毛利润、平均单笔消费
- GROUP BY产品分类，计算销量、营收、毛利润、毛利率
- HAVING过滤：筛选总销量低于3件的产品；过滤样本过少门店
- SQL导出查询结果，供Pandas读取

STEP 3: Python Pandas基础分析
- 读取SQL导出结果DataFrame
- 按门店销售额降序排序
- 按产品维度聚合销量、销售额
- 设置销量阈值筛选潜在滞销产品

STEP4: 使用列表、字典结构化业务指标
- 构建字典 product_sales_dict：key=产品名称，value=总销量
- 构建字典列表 store_kpi_list：列表中每一个字典存储一家门店全部KPI指标
- 对store_kpi_list按照总营收降序排序
- 构建滞销风险标记列表 bad_inventory_list，存放高风险产品字典

STEP5: 库存风险计算
- 读取inventory库存快照数据
- 计算同期库销比 = 当前库存 ÷ 同期产品销量
- 根据库销比阈值标记：积压警告 / 库存偏高 / 暂未预警

STEP6: 基线销售预测（教学型7天预测）
- 构造完整日期×产品网格，补齐零销售日期
- 计算全期日均销量、最近3日日均销量，加权得到单日预测销量
- 回测校验预测模型误差
- 生成未来7天产品预测销量、预测销售额

STEP7: 备货预警
- 对比7天预测销量和当前实际库存
- 计算预计剩余库存、最低备货量
- 标记库存紧张商品

STEP8: 可视化与业务输出
- Chart1：柱状图：各门店营收&毛利润对比
- Chart2：柱状图：产品销量与库存积压预警图
- Chart3：可选：未来7天预测销量与备货预警图
- 打印全部分析结论、库存优化、补货业务建议

END retail_inventory_sales_pipeline
```

## 4. 伪代码 → Python 映射表

表格

| 伪代码步骤                   | Python 结构（list /dict/ Pandas）                                        |
| ------------------------------ | -------------------------------------------------------------------------- |
| BUILD 产品名称→总销量字典   | `product_sales_dict: dict[str, int] = {}`                            |
| BUILD 门店 KPI 字典列表      | `store_kpi_list: list[dict] = []`                                    |
| 对门店指标列表按营收降序排序 | `store_kpi_list.sort(key=lambda x:x["total_revenue"], reverse=True)` |
| BUILD 库存风险产品字典列表   | `bad_inventory_list: list[dict] = []`                                |
| 读取 SQL 导出数据            | `pd.read_csv("sql_export/sales_kpi.csv") → DataFrame`               |
| 筛选销量小于阈值的产品       | DataFrame 布尔条件筛选，结果存入列表                                     |

## 5. 预期产出

表格

| 产出                               | 格式                  | 受众         |
| ------------------------------------ | ----------------------- | -------------- |
| 门店业绩汇总表                     | 控制台打印 / CSV 文件 | 运营经理     |
| 产品销量 & 滞销风险清单            | 字典列表导出 CSV      | 库存管理团队 |
| 图表 1：门店营收毛利润柱状图       | PNG 图片              | 业务汇报     |
| 图表 2：产品销量 + 库存积压预警图  | PNG 图片              | 业务汇报     |
| 可选图表 3：7 天销售预测备货预警图 | PNG 图片              | 业务汇报     |
| 业务优化建议文档                   | Markdown / 报告       | 零售商管理层 |
