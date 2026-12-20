# TechStore Power BI Project – Sales Dashboard (S1 2024)

Power BI project: data preparation in Power Query, a star-schema model, DAX measures and an interactive dashboard analysing TechStore sales for the first half of 2024.

![TechStore dashboard – Vue d'ensemble](docs/images/dashboard.png)

**Highlights:** 15 550 € revenue · 20 sales · 777.50 € average basket · 35 % margin · Paris = 48 % of revenue

**Stack:** Power BI · Power Query (M) · DAX · star-schema data modelling

**Student:** Mokhles TARMIZ
**Deadline:** Tuesday 22 December 2026, 18:00
**Files to hand in:**
1. `TARMIZ_Mokhles_Examen_PowerBI.pbix`: the Power BI file (model + dashboard)
2. `TARMIZ_Mokhles_Reponses_Examen.pdf`: the guide with all answers filled in
3. Oral exam: use the "What to tell the prof" sections below

**Where the project lives online:** app.powerbi.com → My workspace
- Semantic model: `TARMIZ_Mokhles_Examen_PowerBI`
- Report: `TARMIZ_Mokhles_Examen_PowerBI` (page "Vue d'ensemble")

> Why the browser? Power BI Desktop only runs on Windows and I'm on a Mac. Power BI Service (web) can now build the model, write DAX and create reports, and you can download the result as a .pbix.

---

## Repository structure

```
TechStore-PowerBI-Exam/
├── README.md              ← this file
├── data/                  ← the 4 source CSV files (Ventes, Produits, Magasins, Clients)
├── power-query/           ← M code of each query (Power Query steps)
├── dax/                   ← Calendrier table + all DAX measures
├── pbix/                  ← TARMIZ_Mokhles_Examen_PowerBI.pbix
└── docs/                  ← answers PDF + dashboard screenshots (images/dashboard.png)
```

---

## Big picture (read this first)

A Power BI project always has the same 4 layers:

| Layer | Tool | What it does in our project |
|---|---|---|
| 1. Get & clean data | **Power Query** (M language) | Load the 4 CSVs, rename columns, set types, add calculated columns |
| 2. Model | **Model view** | Connect tables with relationships (star schema) + Calendrier table |
| 3. Calculations | **DAX measures** | CA Total, Nombre Ventes, Panier Moyen, Marge, Time Intelligence… |
| 4. Visualise | **Report** | KPI cards, charts, matrix, slicers |

---

## STEP 1 – Power Query: load and prepare the data (Partie 1)

We created 4 queries: **Ventes, Produits, Magasins, Clients**.

### Ventes (fact table: one row = one sale)
Applied steps:
1. **Source**: read the CSV data
2. **Promoted Headers**: first row becomes column names
3. **Renamed Columns**: `ID_Vente → Identifiant Vente`, `Date_Vente → Date de Vente`, `Montant_HT → Montant HT`
4. **Changed Type**: `Date de Vente` = **Date**, IDs = whole number, amounts = decimal
5. **Added Montant TTC** = `[Montant HT] * 1.2` (VAT 20%)

### Produits
- Types: IDs whole number, prices decimal
- **Trimmed Text** (Transformation → Rogner) on text columns: removes extra spaces
- **Marge_Unitaire** = `[Prix_Unitaire] - [Cout_Unitaire]`
- **Taux_Marge** = `([Marge_Unitaire] / [Prix_Unitaire]) * 100` → Laptop Pro = **33.33 %**
- Duplicate check on ID_Produit: **0 duplicates** (Accueil → Conserver les lignes → Conserver les doublons)

### Magasins, Clients
- Promoted headers, correct types, trimmed text.

**What to tell the prof:**
> « J'ai importé les 4 fichiers dans Power Query. J'ai renommé les colonnes, mis la colonne Date de Vente en type Date, et ajouté une colonne personnalisée Montant TTC = Montant HT × 1,2. Dans Produits, j'ai calculé la marge unitaire et le taux de marge. J'ai utilisé "Rogner" pour supprimer les espaces inutiles, et il n'y a aucun doublon sur ID_Produit. Chaque transformation apparaît dans les "Étapes appliquées", donc c'est traçable et reproductible. »

---

## STEP 2 – Data model (Partie 2)

### Relationships (star schema)
| From (fact) | To (dimension) | Cardinality | Filter direction |
|---|---|---|---|
| Ventes[ID_Produit] | Produits[ID_Produit] | Many to one (*:1) | Single |
| Ventes[ID_Magasin] | Magasins[ID_Magasin] | Many to one | Single |
| Ventes[ID_Client] | Clients[ID_Client] | Many to one | Single |
| Ventes[Date de Vente] | Calendrier[Date] | Many to one | Single |

⚠️ For the date relationship, Power BI suggested *one to one / both*, because every sale in our small dataset happens on a different day. I changed it to **many to one / single**, because in reality several sales can happen on the same day.

- Schema: **Star schema** (schéma en étoile)
- Fact table: **Ventes**. Dimensions: **Produits, Clients, Magasins** (+ **Calendrier** = 4)
- Why single direction? **D**: better performance AND no filter ambiguity.

### Calendrier table (DAX calculated table)
```DAX
Calendrier = CALENDAR(DATE(2024, 1, 1), DATE(2024, 12, 31))
Année        = YEAR(Calendrier[Date])
Numéro Mois  = MONTH(Calendrier[Date])
Nom du Mois  = FORMAT(Calendrier[Date], "MMMM", "fr-FR")   -- janvier, février…
Trimestre    = "T" & QUARTER(Calendrier[Date])
Jour Semaine = FORMAT(Calendrier[Date], "dddd", "fr-FR")   -- lundi, mardi…
```
- **Nom du Mois** is sorted by **Numéro Mois** (Sort by column). Otherwise months appear alphabetically (avril, février, janvier…).
- Alternative: `CALENDARAUTO()`.
- I added `"fr-FR"` so the names come out in French even though the service runs in English.

**What to tell the prof:**
> « Mon modèle est un schéma en étoile : Ventes est la table de faits au centre, et Produits, Clients, Magasins et Calendrier sont les dimensions. Toutes les relations sont de plusieurs vers un, avec un filtrage unique : c'est plus performant et ça évite l'ambiguïté. J'ai créé une table Calendrier en DAX avec CALENDAR pour 2024, puis je l'ai reliée à Ventes. Sans cette relation, l'axe des mois et la Time Intelligence ne fonctionneraient pas. »

---

## STEP 3 – DAX measures (in a "Mesures" table)

`Mesures = { 1 }` is an empty helper table that keeps all measures in one place.

```DAX
CA Total        = SUM(Ventes[Montant HT])                        -- 15 550 €
Nombre Ventes   = COUNT(Ventes[Identifiant Vente])               -- 20
Panier Moyen    = DIVIDE([CA Total], [Nombre Ventes], 0)         -- 777.50 €
Marge Totale    = SUMX(Ventes, Ventes[Quantite] *
                    (RELATED(Produits[Prix_Unitaire]) - RELATED(Produits[Cout_Unitaire])))   -- 5 450 €
Taux de Marge   = DIVIDE([Marge Totale], [CA Total], 0)          -- 35.05 %
CA Mois Précédent = CALCULATE([CA Total], DATEADD(Calendrier[Date], -1, MONTH))
Évolution CA (%) =
    VAR MoisActuel    = [CA Total]
    VAR MoisPrecedent = [CA Mois Précédent]
    RETURN IF(ISBLANK(MoisPrecedent) || ISBLANK(MoisActuel), BLANK(),
              DIVIDE(MoisActuel - MoisPrecedent, MoisPrecedent, 0) * 100)
Quantite Vendue  = SUM(Ventes[Quantite])                         -- 39
Produit A Risque = IF(AND([Taux de Marge] < 0.3, [Quantite Vendue] < 10), "A Risque", "OK")
```

Key ideas to explain:
- **DIVIDE vs /**: DIVIDE handles division by zero (answer **B**).
- **SUMX + RELATED**: SUMX goes row by row through Ventes. RELATED fetches the price and cost from Produits (the "1" side of the relationship).
- **CALCULATE + DATEADD**: changes the filter context to the previous month. **January is empty** because there is no data for December 2023.
- **VAR**: stores an intermediate result. The code is easier to read and the value is computed only once.
- **My improvement to Évolution CA:** the guide's formula shows **−100 % for July**, because the calendar goes to December but sales stop in June. I added `|| ISBLANK(MoisActuel)` so empty months stay blank.
- **Measures vs calculated columns:** a measure is calculated on the fly with the current filters (slicers, visuals). It takes no storage space in the model. A calculated column is stored for every row.

I checked all measures with a DAX query in the "DAX query view". The results match the expected answers.

**What to tell the prof:**
> « J'ai regroupé toutes les mesures dans une table Mesures. CA Total est une simple SUM, et Panier Moyen utilise DIVIDE pour éviter la division par zéro. Pour la marge, j'utilise SUMX qui parcourt chaque vente, et RELATED pour aller chercher le prix et le coût dans Produits. Pour le mois précédent, CALCULATE avec DATEADD décale le contexte de filtre d'un mois. J'ai aussi amélioré la formule d'évolution pour qu'elle reste vide après juin, au lieu d'afficher −100 %. »

---

## STEP 4 – Dashboard "Vue d'ensemble" (Partie 3)

| Visual | Fields | Result |
|---|---|---|
| **Card** (3 KPIs in one modern card) | CA Total, Nombre Ventes, Panier Moyen | 15.55K / 20 / 777.50 |
| **Stacked column chart** | X = Nom du Mois, Y = CA Total, Legend = Categorie | janv–juin by category |
| **Pie chart** | Legend = Region, Values = CA Total | IDF 48.23 % / ARA 29.58 % / PACA 22.19 % |
| **Matrix** | Rows = Nom_Produit, Columns = Type_Client, Values = CA Total + Quantite Vendue | see table below |
| **Slicer (buttons)** | Calendrier[Trimestre] | T1 T2 T3 T4 |
| **Slicer (list)** | Magasins[Nom_Magasin] | Lyon, Marseille, Paris |

Matrix (CA / Qté):
| Produit | Particulier | Professionnel | Total |
|---|---|---|---|
| Clavier Mécanique | 600 / 2 | 2 100 / 7 | 2 700 / 9 |
| Ecran 27" | 3 200 / 4 | 1 600 / 2 | 4 800 / 6 |
| Laptop Pro | 600 / 1 | 2 400 / 4 | 3 000 / 5 |
| Souris Sans Fil | 900 / 2 | 1 350 / 3 | 2 250 / 5 |
| Webcam HD | 1 800 / 9 | 1 000 / 5 | 2 800 / 14 |
| **Total** | **7 100 / 18** | **8 450 / 21** | **15 550 / 39** |

**Interactivity test (checked live):** selecting T1 changes the KPIs to **8 000 € / 10 sales / 800 €**.
Clicking a slice of the pie (or any visual) **filters the other visuals** (cross-filtering, answer **B**).

**What to tell the prof:**
> « La page Vue d'ensemble montre d'abord les 3 KPI, puis l'évolution mensuelle du CA par catégorie, la répartition par région, et une matrice produit × type de client. Les segments Trimestre et Magasin filtrent toute la page. Par exemple, avec T1 on obtient 8 000 € pour 10 ventes. Le segment affiche T1 à T4 parce que la table Calendrier couvre toute l'année, mais il n'y a des données que pour T1 et T2. »

---

## Key business insights (say these, profs love conclusions)

- **Total revenue:** 15 550 € for 20 sales. Average basket 777.50 €. Global margin **35.05 %** (5 450 €).
- **Best months:** janvier and juin (3 150 € each). **Worst:** avril (1 800 €).
- **Trend:** CA fell Feb→Apr (−9.5 %, −29.8 %, −10 %), then recovered in May (+44.4 %) and June (+21.2 %).
- **Best category:** Accessoires (7 750 €), but it's mostly low-price items in high quantity (Webcam ×14).
- **Region:** Ile-de-France (Paris) = 48.23 %, **under 50 %**, but it is the biggest store.
- **Clients:** Professionnels bring more CA (8 450 €) than Particuliers (7 100 €).
- **Risk analysis:** no product is "à risque". The lowest margin is the Ecran 27" at 31.25 %, which is still above 30 %.

---

## Bonus / best practices (Partie 5)
- Top 3 practices: **C** (filter rows in Power Query), **D** (right data types), **F** (avoid bidirectional relationships)
- Risk visual: **A**, a table with conditional formatting. It shows each product with its margin and quantity, and highlights the risky ones in red.

---

## Possible oral questions – quick answers

| Question | Answer |
|---|---|
| What's a fact table vs a dimension? | Fact = events/numbers (sales). Dimension = descriptions (who, what, where, when). |
| Why a Calendrier table? | Time intelligence (DATEADD…) needs a continuous date table, and it lets you group by month/quarter. |
| SUM vs SUMX? | SUM adds up one column. SUMX evaluates an expression row by row, then sums the results. |
| What does CALCULATE do? | It evaluates a measure in a modified filter context. |
| COUNT vs COUNTROWS? | COUNT counts the values in a column. COUNTROWS counts the rows of a table. |
| Why not Power BI Desktop? | Desktop is Windows-only and I'm on Mac, so I used Power BI Service (web) and downloaded the .pbix. |
| How do you format in €? | Format the measure (Measure tools → currency) or the visual's data labels. |

---

## Still to do before Tuesday
- [ ] Save the `.pbix` file (Power BI → report → File → Download this file → *A copy of your report and data*)
- [ ] Fill in the guide PDF with the answers (all values are in this README) + screenshots of the dashboard
- [ ] Rename it `TARMIZ_Mokhles_Reponses_Examen.pdf`
- [ ] Re-read the "What to tell the prof" blocks out loud once
- [ ] (Bonus) DataCamp certificate / another dashboard
