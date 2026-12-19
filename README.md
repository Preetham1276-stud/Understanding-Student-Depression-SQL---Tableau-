# Understanding Student Depression: A Data-Driven Analysis | Tableau

Open the packaged workbook in Tableau Desktop and reconnect it to the prepared SQL Server database. The repository link assumes the workbook is uploaded alongside this README.

## Problem Statement

Students encounter a variety of academic, financial and personal circumstances. This project explores how recorded depression status is distributed across student age groups and how student counts vary across academic pressure, study satisfaction, financial stress, sleep duration and daily study hours.

The objective is to develop an interactive Tableau dashboard that summarizes the dataset, supports comparison of student groups, and makes patterns easier to explore through dashboard filter actions.

The dashboard addresses the following analytical questions:

- How is recorded depression status distributed across different age groups?
- How many students are represented at each academic pressure rating?
- How are financial stress ratings distributed?
- What are the reported sleep duration patterns?
- How do students' daily study hours vary?
- How is study satisfaction distributed?
- How do these distributions change when selecting age, depression status or other categories in the dashboard?

This is a descriptive educational analytics project. Recorded depression status is a dataset label, not a verified clinical diagnosis. Observed relationships do not establish causes, predict individual outcomes or replace professional mental-health assessment.

## Tools & Technologies Used

- **Microsoft SQL Server:** Relational data storage and preparation.
- **SQL Server Management Studio (SSMS):** SQL queries, data profiling, field transformations and schema changes.
- **Tableau:** Data connection, visual analysis, worksheet design and dashboard development.
- **Tableau filter actions:** Interactive exploration across dashboard worksheets.
- **Tableau aggregations:** COUNT of the student index field.
- **CSV:** Original student dataset.

The project does not use Power BI or DAX. The data preparation is performed using SQL, and the analytical views use Tableau's native aggregation and visualization features.

## Project Architecture

~~~text
Student Depression CSV
          |
          v
SQL Server database: Tableau_Project
          |
          v
Cleaned and transformed dbo.[Depression Student Dataset]
          |
          v
Tableau live SQL Server connection
          |
          v
Six interactive visualizations in Dashboard 1
~~~

The Tableau workbook contains a live SQL Server connection to the Depression Student Dataset table. The source package includes the Tableau workbook definition, but no embedded CSV or Hyper extract. A working connection to the SQL Server database is therefore required to refresh the original workbook.

## Project Files

| File | Purpose |
|---|---|
| Understanding Student Depression.twbx | Original Tableau packaged workbook |
| Student Depression Analysis Data (Cleaned).sql | SQL exploration, cleaning, schema changes and transformations |
| Depression+Student+Dataset.csv | Original dataset used for analysis |

The source CSV and SQL script are included as project inputs. The SQL script assumes the CSV has already been imported into SQL Server.

## Dataset Overview

The supplied CSV contains 502 student records and 11 source columns. SQL adds two fields (Age_Group and Index_Column), giving 13 expected analytical columns after the supplied transformations.

| Attribute | Value |
|---|---:|
| Student records in supplied CSV | 502 |
| Original columns | 11 |
| Additional SQL fields | 2 |
| Recorded age range | 18–34 years |
| Depression = Yes | 252 |
| Depression = No | 250 |
| Missing or empty field values in supplied CSV | 0 |
| Exact duplicate rows in supplied CSV | 0 |

Each row is treated as a student record. The absence of exact duplicate rows does not independently establish that every record represents a unique person.

### Data Dictionary

| Field | Description |
|---|---|
| Gender | Recorded gender category (Male/Female in CSV; M/F after SQL transformation) |
| Age | Recorded age in years |
| Academic Pressure | Academic pressure rating from 1 to 5 |
| Study Satisfaction | Study satisfaction rating from 1 to 5 |
| Sleep Duration | Reported sleep-duration category |
| Dietary Habits | Healthy, Moderate or Unhealthy recorded category |
| Have you ever had suicidal thoughts? | Sensitive recorded response |
| Study Hours | Recorded daily study hours, ranging from 0 to 12 |
| Financial Stress | Financial stress rating from 1 to 5 |
| Family History of Mental Illness | Recorded family-history response |
| Depression | Recorded Yes/No outcome label |
| Age_Group | SQL-created age classification |
| Index_Column | SQL-created sequential identity index used for record counts |

The original CSV uses spaces in some headers; the SQL script and Tableau data source use underscore-delimited database column names. The import schema must align with the SQL script before executing it.

## Steps Followed

### Step 1: Create the SQL Server Database

The following SQL was used to create and select the project database.

~~~sql
CREATE DATABASE Tableau_Project;
GO

USE Tableau_Project;
GO
~~~

The dashboard datasource references the Depression Student Dataset table in this database. Import the supplied CSV into dbo.[Depression Student Dataset] before running the cleaning script. The import process itself is not included as a CREATE TABLE or bulk-import statement in the supplied SQL file.

### Step 2: Inspect the Imported Records

The dataset was queried to inspect its structure and values.

~~~sql
SELECT *
FROM [Depression Student Dataset];
~~~

Gender counts were reviewed before the transformation.

~~~sql
SELECT Gender, COUNT(*) AS [Count]
FROM [Depression Student Dataset]
GROUP BY Gender;
~~~

The supplied CSV records 267 Male and 235 Female values.

### Step 3: Standardize Gender Values

Gender labels were transformed to a shorter representation.

~~~sql
UPDATE [Depression Student Dataset]
SET Gender = 'F'
WHERE Gender = 'Female';

UPDATE [Depression Student Dataset]
SET Gender = 'M'
WHERE Gender = 'Male';
~~~

The distribution was then checked again.

~~~sql
SELECT Gender, COUNT(*) AS [Count]
FROM [Depression Student Dataset]
GROUP BY Gender;
~~~

| Transformed gender | Expected count from CSV |
|---|---:|
| F | 235 |
| M | 267 |

### Step 4: Inspect Missing or Blank Gender Values

The supplied script checks for NULL and space-only representations in the Gender column.

~~~sql
SELECT *
FROM [Depression Student Dataset]
WHERE Gender IS NULL;

SELECT *
FROM [Depression Student Dataset]
WHERE Gender = ' ';
~~~

A more general optional validation for future datasets is:

~~~sql
SELECT COUNT(*) AS MissingGender
FROM [Depression Student Dataset]
WHERE Gender IS NULL OR LTRIM(RTRIM(Gender)) = '';
~~~

The original CSV contains no empty Gender values. The optional query is an enhancement and is not a statement from the original script.

### Step 5: Profile Age and Create Age Groups

The distribution of ages was inspected.

~~~sql
SELECT Age, COUNT(*) AS [Count]
FROM [Depression Student Dataset]
GROUP BY Age
ORDER BY Age DESC;
~~~

A new SQL column was added.

~~~sql
ALTER TABLE [Depression Student Dataset]
ADD Age_Group VARCHAR(MAX);
~~~

The original classification logic was:

~~~sql
UPDATE [Depression Student Dataset]
SET Age_Group =
    CASE WHEN Age BETWEEN 18 AND 24 THEN 'A1'
         ELSE CASE WHEN Age BETWEEN 24 AND 30 THEN 'A2'
                   ELSE 'A3'
              END
    END;
~~~

Although the original conditions overlap at age 24, SQL evaluates the first matching condition, so age 24 is assigned to A1.

The effective age groups in this dataset are:

| Age group | Effective recorded age range | Student records |
|---|---|---:|
| A1 | 18–24 | 200 |
| A2 | 25–30 | 180 |
| A3 | 31–34 (remaining observed ages) | 122 |
| **Total** | **18–34** | **502** |

A3 is an ELSE category in the original SQL, not a formal 31–34 constraint. For future data, explicitly validate age boundaries so NULL or out-of-range ages are not unintentionally classified as A3.

The distribution was verified with:

~~~sql
SELECT Age_Group, COUNT(*) AS [Count]
FROM [Depression Student Dataset]
GROUP BY Age_Group;
~~~

### Step 6: Inspect the Database Schema

The SQL script checks the column metadata using INFORMATION_SCHEMA.

~~~sql
SELECT *
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME LIKE 'Depression Student Dataset';
~~~

This supports understanding the data types and structure before connecting Tableau.

### Step 7: Examine Categorical and Numerical Distributions

The script examines the distributions of the remaining analytical fields with individual GROUP BY queries. Examples include:

~~~sql
SELECT Academic_Pressure, COUNT(*) AS StudentCount
FROM [Depression Student Dataset]
GROUP BY Academic_Pressure;

SELECT Study_Satisfaction, COUNT(*) AS StudentCount
FROM [Depression Student Dataset]
GROUP BY Study_Satisfaction;

SELECT Sleep_Duration, COUNT(*) AS StudentCount
FROM [Depression Student Dataset]
GROUP BY Sleep_Duration;

SELECT Dietary_Habits, COUNT(*) AS StudentCount
FROM [Depression Student Dataset]
GROUP BY Dietary_Habits;

SELECT Study_Hours, COUNT(*) AS StudentCount
FROM [Depression Student Dataset]
GROUP BY Study_Hours;

SELECT Financial_Stress, COUNT(*) AS StudentCount
FROM [Depression Student Dataset]
GROUP BY Financial_Stress;
~~~

The source script also profiles depression status and the sensitive family-history and suicidal-thoughts fields separately. The latter two fields are present in the data source, but are not standalone visualizations in the saved dashboard.

### Step 8: Add the Student Index Column

A SQL Server identity column was added.

~~~sql
ALTER TABLE [Depression Student Dataset]
ADD Index_Column INT IDENTITY(1,1);
~~~

This generates a sequential index value for each database row. Tableau uses the count of this field as the student-count measure.

The index identifies database rows and should not be interpreted as an original student identifier.

### Step 9: Standardize Depression Status

The SQL script modifies the Depression column data type and replaces numeric-coded labels if present.

~~~sql
ALTER TABLE [Depression Student Dataset]
ALTER COLUMN Depression VARCHAR(MAX);

UPDATE [Depression Student Dataset]
SET Depression = 'No'
WHERE Depression = '0';

UPDATE [Depression Student Dataset]
SET Depression = 'Yes'
WHERE Depression = '1';
~~~

The supplied CSV already contains Yes/No labels. These updates are therefore relevant to imports that represent the status as 0/1; they would leave existing Yes/No text unchanged.

The distribution is checked with:

~~~sql
SELECT Depression, COUNT(*) AS StudentCount
FROM [Depression Student Dataset]
GROUP BY Depression;
~~~

### Step 10: Connect SQL Server to Tableau

The Tableau data source is configured for Microsoft SQL Server using Windows integrated authentication (SSPI).

- Open Tableau and choose the Microsoft SQL Server connector.
- Connect using the SQL Server instance and authentication available in the local environment.
- Select the Tableau_Project database.
- Use dbo.[Depression Student Dataset] as the source table.
- Review the fields and roles in the Tableau data pane.

The saved connection is live rather than an embedded extract. Server-specific connection settings must be updated on another computer.

### Step 11: Configure Dimensions and Measures

The Tableau data source uses:

- Age Group, Depression and Sleep Duration as categorical dimensions.
- Academic Pressure, Financial Stress and Study Hours as ordinal dimensions.
- Study Satisfaction as a numerical dimension.
- Family History of Mental Illness and the suicidal-thoughts response as boolean dimensions in the saved database metadata.
- Index Column as a quantitative measure, aggregated with COUNT in the worksheets.

The SQL import should use compatible column names and types. The raw CSV uses Yes/No text for the corresponding sensitive fields, so any boolean conversion required by the database should be checked during import rather than assumed.

### Step 12: Create Tableau Worksheets

Six distinct analytical worksheets were created. Each has a second version ending in "(2)" that is used on the interactive dashboard.

| Original worksheet | Dashboard worksheet | Analysis |
|---|---|---|
| SC vc DEP | SC vc DEP (2) | Depression by Student Age Group |
| SC vs AP | SC vs AP (2) | Students by Academic Pressure |
| SC vs FS | SC vs FS (2) | Students by Financial Stress |
| SC vs SD | SC vs SD (2) | Sleep Duration Patterns |
| SC vs SH | SC vs SH (2) | Student Count by Daily Study Hours |
| SC vs SS | SC vs SS (2) | Students by Study Satisfaction |

The workbook therefore contains 12 worksheets representing six distinct views and one dashboard.

### Step 13: Build and Format the Dashboard

The dashboard is titled **Understanding Student Depression: A Data-Driven Analysis**.

It uses a two-column, three-row arrangement:

| Left | Right |
|---|---|
| Depression by Student Age Group | Sleep Duration Patterns |
| Students under Academic Pressure | Students under Financial Stress |
| Study Satisfaction | Daily Study Hours |

The saved styling uses warm-toned marks, visible data labels and a consistent title hierarchy. Several numerical axes are hidden in favor of direct count labels.

### Step 14: Configure Dashboard Filter Actions

The workbook contains six generated filter actions, one from each dashboard worksheet.

These actions are activated on mark selection, target Dashboard 1 and use the selected view's available fields. The saved action definitions enable automatic clearing of the selection.

The dashboard worksheets ending in "(2)" contain action-generated filters for Age Group/Depression and Sleep Duration. Therefore, selecting a mark can update related views based on that mark's values.

### Step 15: Verify Results

The provided SQL transformation logic and Tableau worksheet specifications were inspected. The source CSV was profiled and its age-group distribution and chart-level totals were independently calculated.

The live SQL Server instance was not accessible during documentation; numerical insights below are verified from the supplied CSV, applying the supplied SQL age-group logic. They are expected to match the dashboard if all 502 records were imported intact, but live database state or prior filters may differ.

## Tableau Measures and Calculations

### Existing Tableau Aggregation: Student Count

All six visualizations use COUNT of the Index Column field.

Equivalent Tableau expression:

~~~tableau
COUNT([Index Column])
~~~

COUNT includes non-null index values. Because SQL assigns an identity value to each imported row, this aggregation represents the number of matching student records within the current view.

For the provided CSV, with all records imported once:

**Expected student count = 502**

The workbook uses Tableau's native aggregate shelf rather than a separately named calculated field.

### Calculation Context

The same aggregation is evaluated at different levels of detail depending on the dimensions used in each worksheet.

| Dimension(s) placed in view | Result of COUNT |
|---|---|
| Age Group and Depression | Student count for each age group and outcome combination |
| Academic Pressure | Student count at each pressure rating |
| Financial Stress | Student count at each financial stress rating |
| Sleep Duration | Student count in each sleep category |
| Study Hours | Student count for each recorded study-hour value |
| Study Satisfaction | Student count at each satisfaction rating |

Selecting marks through filter actions changes the included data and therefore the displayed counts.

### Additional Tableau Calculated Fields for Extension

The inspected workbook does not contain separately defined custom calculated fields for depression rate, conditional counts or average ratings. The following formulas are reproducible suggested extensions, not claims about the original workbook.

#### 1. Student Record Count

~~~tableau
COUNT([Index Column])
~~~

A named calculation may be saved for reuse across sheets, although the original charts already use the equivalent native COUNT aggregation.

#### 2. Distinct Student Record Count

~~~tableau
COUNTD([Index Column])
~~~

This counts distinct SQL-generated record indices. It is useful as a duplication check in views but does not establish unique people.

#### 3. Records with Depression Status = Yes

~~~tableau
COUNT(
    IF [Depression] = "Yes" THEN [Index Column] END
)
~~~

Expected full-dataset result: **252**.

#### 4. Records with Depression Status = No

~~~tableau
COUNT(
    IF [Depression] = "No" THEN [Index Column] END
)
~~~

Expected full-dataset result: **250**.

#### 5. Recorded Depression Share

~~~tableau
IF COUNT(
    IF [Depression] = "Yes" OR [Depression] = "No"
    THEN [Index Column] END
) > 0 THEN
    COUNT(IF [Depression] = "Yes" THEN [Index Column] END)
    /
    COUNT(
        IF [Depression] = "Yes" OR [Depression] = "No"
        THEN [Index Column] END
    )
END
~~~

Format as a percentage.

Expected overall result: **50.20%**.

This is the share of valid dataset labels marked Yes. It is not an estimate of depression prevalence in a wider student population.

When used to compare age or pressure groups, include the grouping dimension but avoid partitioning the view by Depression unless the intended denominator is adjusted. Filters that exclude one outcome will also affect the denominator.

#### 6. Age Group (Equivalent Tableau Calculated Column)

~~~tableau
IF [Age] >= 18 AND [Age] <= 24 THEN "A1"
ELSEIF [Age] >= 25 AND [Age] <= 30 THEN "A2"
ELSE "A3"
END
~~~

The original workbook obtains Age Group from SQL, not from this Tableau calculation. This equivalent matches the observed ages in the supplied CSV.

#### 7. Average Academic Pressure

~~~tableau
AVG([Academic Pressure])
~~~

Expected dataset mean: **3.00 out of 5**.

#### 8. Average Study Satisfaction

~~~tableau
AVG([Study Satisfaction])
~~~

Expected dataset mean: **3.08 out of 5**.

#### 9. Average Financial Stress

~~~tableau
AVG([Financial Stress])
~~~

Expected dataset mean: **2.93 out of 5**.

#### 10. Average Daily Study Hours

~~~tableau
AVG([Study Hours])
~~~

Expected dataset mean: **6.40 hours**.

These summary averages are additional descriptive metrics, not saved cards or original standalone visualizations.

## Dashboard Visualizations

The following tables show the expected full, unfiltered counts derived from the supplied CSV after applying the SQL age grouping. No live database result is assumed.

### [1] Depression by Student Age Group

**Dashboard worksheet:** SC vc DEP 

**Visual type:** Side-by-side horizontal bar view (Automatic marks).

**Tableau configuration:**

- Rows: Age Group
- Columns: Depression, COUNT of Index Column
- Marks: Automatic
- Label: COUNT of Index Column

| Age group | Depression = No | Depression = Yes | Total records | Yes share within group |
|---|---:|---:|---:|---:|
| A1 (18–24) | 77 | 123 | 200 | 61.50% |
| A2 (25–30) | 95 | 85 | 180 | 47.22% |
| A3 (31–34 observed) | 78 | 44 | 122 | 36.07% |
| **Total** | **250** | **252** | **502** | **50.20%** |

**Purpose:** Compare recorded depression status across age categories.

**Insight:** A1 contains the greatest number of records and the highest observed Yes share within this dataset. A3 has the lowest observed Yes share. The share is an additional calculation, not the count measure plotted in the original view.

**Interactivity:** Selecting an age/outcome bar can filter the remaining charts to that selected combination.

## Snapshot

<img width="1366" height="768" alt="image" src="https://github.com/user-attachments/assets/0ecab66c-6453-4bfd-87a3-9c5a92c7b73c" />

### [2] Number of Students under Academic Pressure

**Dashboard worksheet:** SC vs AP 

**Visual type:** Square-mark chart.

**Tableau configuration:**

- Columns: Academic Pressure
- Rows: COUNT of Index Column
- Mark type: Square
- Label: COUNT of Index Column

| Academic pressure rating | Student count |
|---:|---:|
| 1 | 99 |
| 2 | 88 |
| 3 | 125 |
| 4 | 92 |
| 5 | 98 |
| **Total** | **502** |

**Purpose:** Examine the distribution of academic pressure ratings.

**Insight:** Rating 3 is the most common with 125 records. Rating 2 has the smallest count with 88 records. The chart measures student count, not average pressure or the share of depression labels.

Selecting a square mark enables exploration of the matching pressure-rating subset across the dashboard.

## Snapshot

<img width="1366" height="768" alt="image" src="https://github.com/user-attachments/assets/f2c8468b-28b1-434e-b6a9-9ca610b7bb2e" />

### [3] Number of Students under Financial Stress

**Dashboard worksheet:** SC vs FS 

**Visual type:** Circle-mark chart.

**Tableau configuration:**

- Columns: Financial Stress
- Rows: COUNT of Index Column
- Mark type: Circle
- Label: COUNT of Index Column

| Financial stress rating | Student count |
|---:|---:|
| 1 | 110 |
| 2 | 102 |
| 3 | 100 |
| 4 | 94 |
| 5 | 96 |
| **Total** | **502** |

**Purpose:** Compare frequencies across the five recorded financial stress ratings.

**Insight:** Rating 1 is the most frequent, while rating 4 is the least frequent. The chart does not measure the monetary amount of financial stress or establish its effect on depression.

## Snapshot

<img width="1366" height="768" alt="image" src="https://github.com/user-attachments/assets/2d4c50de-915c-4ef3-b4ea-1743532d8a2d" />

### [4] Sleep Duration Patterns among Students

**Dashboard worksheet:** SC vs SD 

**Visual type:** Pie chart.

**Tableau configuration:**

- Marks: Pie
- Color: Sleep Duration
- Angle (wedge size): COUNT of Index Column
- Labels: Sleep Duration and COUNT of Index Column

| Sleep duration | Student count | Share |
|---|---:|---:|
| Less than 5 hours | 123 | 24.50% |
| 5–6 hours | 123 | 24.50% |
| 7–8 hours | 128 | 25.50% |
| More than 8 hours | 128 | 25.50% |
| **Total** | **502** | **100.00%** |

**Purpose:** Display the distribution of student records across the four sleep categories.

**Insight:** The sleep-duration categories are almost evenly represented. The 7–8 hours and More than 8 hours categories jointly account for approximately 51.00% of records.

The pie chart shows counts, not a clinical recommendation about sleep. Selecting a slice triggers the Sleep Duration action filter on other charts.

## Snapshot

<img width="1366" height="768" alt="image" src="https://github.com/user-attachments/assets/8f0170c5-3aeb-4f85-81c5-e7d432001c80" />

### [5] Student Count by Daily Study Hours

**Dashboard worksheet:** SC vs SH 

**Visual type:** Line chart with dotted step interpolation.

**Tableau configuration:**

- Columns: Study Hours
- Rows: COUNT of Index Column
- Marks: Line
- Labels: Study Hours and COUNT of Index Column

| Daily study hours | Student count |
|---:|---:|
| 0 | 34 |
| 1 | 29 |
| 2 | 37 |
| 3 | 37 |
| 4 | 38 |
| 5 | 31 |
| 6 | 42 |
| 7 | 36 |
| 8 | 45 |
| 9 | 33 |
| 10 | 53 |
| 11 | 41 |
| 12 | 46 |
| **Total** | **502** |

**Purpose:** Examine the number of student records at each daily study-hour level.

**Insight:** Ten study hours is the most frequently recorded value (53 records). One hour is the least frequent (29 records). The line describes an ordered distribution of study-hour values, not a trend over calendar time and not a recommendation about study duration.

## Snapshot

<img width="1366" height="768" alt="image" src="https://github.com/user-attachments/assets/09d0e9dd-1406-4480-af0d-3e675866e7f5" />

### [6] Student Count by Study Satisfaction Rate

**Dashboard worksheet:** SC vs SS 

**Visual type:** Vertical bar chart.

**Tableau configuration:**

- Columns: Study Satisfaction
- Rows: COUNT of Index Column
- Marks: Bar
- Label: COUNT of Index Column

| Study satisfaction rating | Student count |
|---:|---:|
| 1 | 86 |
| 2 | 100 |
| 3 | 103 |
| 4 | 116 |
| 5 | 97 |
| **Total** | **502** |

**Purpose:** Compare the frequency of the five recorded satisfaction ratings.

**Insight:** Rating 4 is the most frequent, with 116 records. Rating 1 is the least frequent, with 86 records. The visualization shows counts at each rating, rather than a mean satisfaction score or a percentage satisfaction rate.

## Snapshot

<img width="1366" height="768" alt="image" src="https://github.com/user-attachments/assets/33161bf8-4d0e-40d3-b0ce-a58b8bf2ad28" />

## Dashboard Actions & Interactivity

All six saved dashboard actions are generated selection-based filter actions.

| Action | Source view | Meaning of selected marks |
|---|---|---|
| Filter 1 | SC vc DEP (2) | Age Group and Depression status |
| Filter 2 | SC vs FS (2) | Financial Stress |
| Filter 3 | SC vs AP (2) | Academic Pressure |
| Filter 4 | SC vs SS (2) | Study Satisfaction |
| Filter 5 | SC vs SH (2) | Study Hours |
| Filter 6 | SC vs SD (2) | Sleep Duration |

The configuration targets Dashboard 1 and uses available source fields. The saved worksheet definitions visibly retain generated action filters for Age Group/Depression and Sleep Duration. The remaining four selection-based actions are defined in the workbook, but their live response has not been tested in Tableau.

Example use:

1. Select A1 and Depression = Yes on the age-group view.
2. Review the matching distribution of academic pressure, financial stress, sleep duration, study hours and study satisfaction.
3. Select a sleep-duration slice to further explore that category.
4. Clear selections to restore the broader analysis.

This supports interactive visual filtering without claiming predictive or causal analysis.

## Dashboard Snapshot

<img width="1097" height="593" alt="image" src="https://github.com/user-attachments/assets/fc40614f-99af-4515-92e2-17f2ade3b9fb" />

## Insights

### [1] Overall Recorded Depression Status

| Recorded status | Count | Share |
|---|---:|---:|
| Yes | 252 | 50.20% |
| No | 250 | 49.80% |
| **Total** | **502** | **100.00%** |

The dataset is approximately evenly divided between its two recorded depression labels. This does not represent the prevalence of depression among all students.

### [2] Academic Pressure and Recorded Depression Status (Additional Cross-Tab)

| Pressure rating | Total records | Depression = Yes | Yes share within rating |
|---:|---:|---:|---:|
| 1 | 99 | 17 | 17.17% |
| 2 | 88 | 27 | 30.68% |
| 3 | 125 | 63 | 50.40% |
| 4 | 92 | 62 | 67.39% |
| 5 | 98 | 83 | 84.69% |

The observed share of Yes labels is higher at higher pressure ratings in this sample. This is a descriptive association and not proof that academic pressure causes depression.

### [3] Financial Stress and Recorded Depression Status (Additional Cross-Tab)

| Financial stress rating | Total records | Depression = Yes | Yes share within rating |
|---:|---:|---:|---:|
| 1 | 110 | 34 | 30.91% |
| 2 | 102 | 39 | 38.24% |
| 3 | 100 | 52 | 52.00% |
| 4 | 94 | 59 | 62.77% |
| 5 | 96 | 68 | 70.83% |

Higher financial stress ratings coincide with higher Yes-label shares in the provided records. Other unmeasured or interacting factors may be involved.

### [4] Study Satisfaction and Recorded Depression Status (Additional Cross-Tab)

| Satisfaction rating | Total records | Depression = Yes | Yes share within rating |
|---:|---:|---:|---:|
| 1 | 86 | 63 | 73.26% |
| 2 | 100 | 62 | 62.00% |
| 3 | 103 | 51 | 49.51% |
| 4 | 116 | 46 | 39.66% |
| 5 | 97 | 30 | 30.93% |

Lower satisfaction ratings coincide with higher observed Yes-label shares in this sample. The dashboard enables exploration of this pattern through selection-based filtering, without establishing direction or causality.

### [5] Student Demographics

| Gender as recorded in CSV | Count | Share |
|---|---:|---:|
| Male | 267 | 53.19% |
| Female | 235 | 46.81% |

| Age group | Count | Share |
|---|---:|---:|
| A1 | 200 | 39.84% |
| A2 | 180 | 35.86% |
| A3 | 122 | 24.30% |

The age-group boundaries follow the original SQL logic. Gender is prepared in SQL but is not used in a standalone chart in the submitted dashboard.

### [6] Summary Statistics (Additional Calculations)

| Metric | Value |
|---|---:|
| Average age | 26.24 years |
| Average academic pressure rating | 3.00/5 |
| Average study satisfaction rating | 3.08/5 |
| Average financial stress rating | 2.93/5 |
| Average daily study hours | 6.40 |

These are derived descriptive metrics, not separately displayed KPI cards in the saved dashboard.

## How to Reproduce the Project

1. Install or access Microsoft SQL Server, SSMS and a compatible version of Tableau Desktop.
2. Create the Tableau_Project database.
3. Import the CSV into dbo.[Depression Student Dataset] and align the imported field names with the supplied SQL script.
4. Run the SQL transformations in the intended order against a fresh, authorized project database. The script adds columns and is not designed to be rerun unchanged after those columns exist.
5. Verify the record count, age group and depression distributions.
6. Open the Tableau workbook and update the connection to the local SQL Server instance.
7. Verify that Tableau can read the cleaned source and that the six visualizations display the expected aggregate values.
8. Open Dashboard 1 and use the chart selections to test filter actions.
9. For a portable public portfolio copy, consider creating a suitably authorized, privacy-reviewed extract or sharing aggregate screenshots instead of publishing the live database connection.

The workbook is packaged but does not embed source data. Opening and refreshing the original live workbook on another machine requires the SQL Server connection to be reconfigured.

## Privacy and Responsible Interpretation

The source data contains sensitive information, including recorded mental-health responses. Before publishing a GitHub repository or Tableau Public workbook, confirm that the dataset is authorized for public sharing and that any real personal or potentially identifying records are adequately protected.

- Share aggregate summaries and appropriately reviewed screenshots where possible.
- Avoid publishing connection credentials, private server details or row-level sensitive information.
- Avoid drawing conclusions about individual students or treating age, gender or other categories as a basis for individual risk classification.
- Distinguish a recorded Yes/No label from a clinical diagnosis.
- Interpret results as patterns in the supplied sample, without making diagnostic, causal or population-wide claims.

This project is intended for learning and descriptive analytics.

## Skills Demonstrated

- Microsoft SQL Server database preparation
- SQL SELECT, GROUP BY, COUNT and ORDER BY
- UPDATE and conditional value standardization
- ALTER TABLE and data type management
- SQL CASE expressions and derived age categories
- Identity-column creation
- Live database connection in Tableau
- Tableau dimensions and measures
- COUNT aggregation and level-of-detail grouping
- Horizontal bar, square-mark, circle-mark, pie, line and bar visualizations
- Dashboard layout and formatting
- Tableau filter actions and interactive analysis
- Data reconciliation and descriptive interpretation

## Future Enhancements

- Add a clearly labeled overall record-count and recorded-depression-share KPI calculation.
- Add percentage-based comparison alongside raw counts.
- Include a gender filter only when appropriate to the analytical purpose and privacy requirements.
- Use clear categorical labels and explicit age-group boundaries.
- Add tooltips explaining rating scales.
- Consider a portable, appropriately authorized aggregate data extract.
- Validate the live database counts and all six filter actions in Tableau.
- Use appropriately governed additional data if more rigorous analysis is required.

These are possible enhancements, not features claimed to exist in the current workbook.

## Repository Structure

~~~text
Understanding-Student-Depression/
├── README.md
├── Understanding Student Depression.twbx
├── Student Depression Analysis Data (Cleaned).sql
├── Depression+Student+Dataset.csv   (only if authorized for public sharing)
└── Screenshots/
    └── Understanding_Student_Depression.png 
~~~
## Conclusion

The Understanding Student Depression project demonstrates an end-to-end analytics workflow in which student data is prepared using Microsoft SQL Server and analyzed using Tableau.

Through SQL transformations, a live relational database connection, six distinct Tableau visualizations and selection-based dashboard actions, the project supports interactive exploration of recorded depression status and academic, financial and behavioral characteristics.

The analysis provides descriptive insights into the supplied student records while recognizing the limitations of the dataset and the importance of responsible interpretation.

---

**Author:** Preetham Chinthakindi

**Tools:** Tableau | Microsoft SQL Server | SSMS | SQL | Data Visualization | Interactive Dashboards
