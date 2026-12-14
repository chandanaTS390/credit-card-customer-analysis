# Credit Card Customer Churn Analysis

**SQL + Excel project** | Banking / Credit Cards | Which customers are leaving, and who should the bank act on first?

---

## 1. Problem Statement

A bank's credit card business is losing customers. This project finds which customer groups (by activity, spending, income, age, card type and product holding) are most likely to leave, and recommends where the bank should focus its retention effort.

## 2. Dataset Used

- **Source:** Kaggle, "Credit Card Customers" (`BankChurners.csv`)
- **Size:** 10,127 customers, 21 columns after cleaning
- **Key columns:** `Attrition_Flag` (left or stayed), `Customer_Age`, `Income_Category`, `Card_Category`, `Credit_Limit`, `Months_Inactive_12_mon`, `Total_Trans_Ct`, `Total_Trans_Amt`, `Total_Relationship_Count`, `Contacts_Count_12_mon`, `Avg_Utilization_Ratio`

## 3. Tools and Technologies

| Tool | Used for |
|---|---|
| **SQL (SQLite)** | 6 business queries: aggregations, CASE, CTE, window function |
| **Microsoft Excel** | Excel table, Pivot Tables, XLOOKUP and VLOOKUP, COUNTIF / AVERAGEIFS summary, IF-based risk tiers, charts |
| **Python (pandas)** | Only for cleaning the CSV and loading it into SQLite |
| **VS Code, Git, GitHub** | Project folder, version control, publishing |

## 4. Methodology

1. **Cleaning (Python):** dropped 2 unrelated Naive Bayes columns, checked for missing values (none) and duplicate customers (none). Kept "Unknown" values in Education, Marital Status and Income as their own category instead of deleting those rows.
2. **New columns:** `Churn` (1 = left, 0 = stayed), `Age_Group`, `Utilization_Band`.
3. **SQL analysis:** 6 queries in `sql/business_queries.sql` covering overall KPIs, churn by card type, by months inactive, churned vs existing behaviour, a rule-based risk tier (CTE) and income ranking (window function).
4. **Excel analysis (`excel/churn_analysis.xlsx`):**
   - `Data`: cleaned data as an Excel table, plus a `Risk_Tier` column built with an `IF` formula
   - `Pivot` sheets: churn by months inactive and by risk tier
   - `Lookup`: XLOOKUP and VLOOKUP customer lookup by customer ID
   - `Summary`: KPIs using `COUNTIF` and `AVERAGEIFS`
5. **Cross-check:** the pivot tables in Excel give the same numbers as the SQL queries.

## 5. Key Findings

- **Overall churn:** 1,627 of 10,127 customers left (**16.1%**).
- **Inactivity is the strongest warning sign.** Churn rises from 4.5% (1 month inactive) to 15.4% (2), 21.5% (3) and 29.9% (4 months).
- **Churned customers spend less.** They average 44.9 transactions against 68.7 for existing customers (about 35% fewer), and spend about 3,095 against 4,655 (about 34% less).
- **They are less tied to the bank.** They hold fewer products (3.3 vs 3.9) and contact the bank more often (3.0 vs 2.4 times).
- **Low card usage matters.** Customers using up to 30% of their credit limit churn at 20.4%, against 8.1% for medium and 10.0% for high usage.
- **Rule-based risk tier:** customers inactive for 3+ months **and** with fewer than 50 transactions are the **High** tier. They are 1,463 customers (14% of the base) with a **47.9% churn rate**, and they account for **43% of all churn**. The Low tier churns at only 4.2%.
- **Not strong drivers:** age (13.7% to 16.5% across groups), income (13.5% to 17.3%) and card type. Platinum shows 25% but has only 20 customers, so it is not reliable.

### Excel and dashboard views

![Churn rate by months inactive](images/churn_by_inactivity_excel.png)

![Churn rate by risk tier](images/risk_tier_excel.png)

![Summary sheet](images/summary_sheet.png)

![Customer lookup sheet](images/lookup_sheet.png)

## 6. Business Impact and Recommendations

- **Focus retention on the High-risk tier.** About 1,460 customers hold 43% of the churn, so offers can be targeted instead of sent to all 10,000 customers.
- **Act at the 2 to 3 month inactivity mark,** before churn reaches its peak at 4 months.
- **Watch transaction counts and spend.** A fall in activity is an early warning sign that can be tracked monthly.
- **Look into customers who contact the bank more often.** They churn more, which may point to unresolved service issues.
- **Do not target by age, income or card type alone.** They show little difference in churn.

## 7. Limitations

- The risk tier is a simple rule built from the patterns above, not a predictive model.
- Small groups (0 months inactive with 29 customers, Platinum with 20 customers) should not be over-read.
- The data is a single public snapshot, so results show patterns, not proven causes.

## 8. Project Structure

```
credit-card-customer-analysis/
├── data/
│   ├── BankChurners.csv
│   └── bank_churners_clean.csv
├── sql/
│   └── business_queries.sql
├── excel/
│   └── churn_analysis.xlsx
├── images/
│   ├── churn_by_inactivity_excel.png
│   ├── risk_tier_excel.png
│   ├── summary_sheet.png
│   └── lookup_sheet.png
├── analysis.ipynb
├── .gitignore
└── README.md
```

## 9. How to Run

1. Open `analysis.ipynb` to see the cleaning and the SQLite load.
2. Run the queries in `sql/business_queries.sql` against the `customers` table.
3. Open `excel/churn_analysis.xlsx` to see the pivots, lookup, summary and charts.