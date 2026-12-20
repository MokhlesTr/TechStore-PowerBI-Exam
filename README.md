# TechStore – Sales Dashboard (H1 2024) · Power BI

A Power BI project that analyses sales for **TechStore**, a fictional chain of electronics stores, across the first half of 2024. The data is prepared in Power Query, modelled as a star schema and analysed with DAX in an interactive dashboard.

![TechStore dashboard – Vue d'ensemble](docs/images/dashboard.png)

**Highlights:** 15 550 € revenue · 20 sales · 777.50 € average basket · 35 % margin · Paris = 48 % of revenue

**Stack:** Power BI (Service) · Power Query (M) · DAX · star-schema data modelling

---

## Repository structure

```
TechStore-PowerBI-Exam/
├── README.md
├── data/            ← source CSV files (Ventes, Produits, Magasins, Clients)
├── power-query/     ← M code for each query
├── dax/             ← Calendrier table + all DAX measures
├── pbix/            ← TARMIZ_Mokhles_Examen_PowerBI.pbix (open with Power BI Desktop)
└── docs/images/     ← dashboard screenshot
```

---

## 1. Data preparation (Power Query)

| Table | Role | Main transformations |
|---|---|---|
| **Ventes** | Fact table (1 row = 1 sale) | Renamed columns, typed `Date de Vente` as Date, added `Montant TTC = Montant HT × 1.2` |
| **Produits** | Dimension | Trimmed text, added `Marge_Unitaire` and `Taux_Marge` |
| **Magasins** | Dimension | Typed and trimmed text |
| **Clients** | Dimension | Typed and trimmed text |

The full M code for each query is in [`power-query/`](power-query/).

## 2. Data model (star schema)

```
            Produits
                │ 1
                │
Clients ─1───* Ventes *───1─ Magasins
                │ *
                │
                │ 1
           Calendrier
```

- Every relationship is **many-to-one** with **single-direction** filtering.
- **Calendrier** is a DAX calculated table (`CALENDAR` over 2024). It has Year, Month number, French month and day names, and Quarter columns. Month names sort by month number.

## 3. DAX measures

| Measure | Purpose |
|---|---|
| `CA Total` | Revenue: `SUM(Ventes[Montant HT])` |
| `Nombre Ventes` | Number of sales |
| `Panier Moyen` | Average basket, using `DIVIDE` to stay safe when dividing by zero |
| `Marge Totale` | `SUMX` + `RELATED`: quantity × (price − cost) |
| `Taux de Marge` | Margin ÷ revenue |
| `CA Mois Précédent` | Time intelligence: `CALCULATE` + `DATEADD(…, -1, MONTH)` |
| `Évolution CA (%)` | Month-over-month growth, kept blank for months with no sales |
| `Quantite Vendue` | Units sold |
| `Produit A Risque` | Flags products with < 30 % margin **and** < 10 units sold |

The full formulas are in [`dax/`](dax/).

## 4. Dashboard: "Vue d'ensemble"

- **KPI cards:** revenue, number of sales, average basket
- **Stacked column chart:** monthly revenue by product category
- **Pie chart:** revenue share by region
- **Matrix:** products × customer type (revenue and quantity)
- **Slicers:** quarter (buttons) and store (list). Every visual filters the others (cross-filtering).

## Key insights

- **January and June** are the best months (3 150 € each). **April** is the weakest (1 800 €).
- Revenue **fell from February to April**, then recovered strongly in **May (+44 %)** and **June (+21 %)**.
- **Accessories** generate the most revenue (7 750 €), mainly because of high volumes, for example 14 webcams.
- **Ile-de-France (Paris)** is the largest region at 48 % of revenue.
- **Business customers** bring more revenue (8 450 €) than individual customers (7 100 €).
- No product is at risk. The lowest margin is the 27" monitor, at 31.25 %.

## How to open

- **Windows:** open `pbix/TARMIZ_Mokhles_Examen_PowerBI.pbix` in Power BI Desktop.
- **Mac / web:** upload the .pbix to [app.powerbi.com](https://app.powerbi.com) (My workspace → Upload).

---

*Author: Mokhles Tarmiz*
