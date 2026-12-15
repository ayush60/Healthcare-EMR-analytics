# Healthcare EMR Analytics

*End-to-end analysis of a hospital EMR dataset: patients, visits, treatments, billing and insurance claims.**
SQL (MySQL) · Excel · Tableau · Power BI

![Tableau Dashboard](Tableau.png)

---

## Table of Contents
1. [Project Overview](#1-project-overview)
2. [Executive Summary](#2-executive-summary)
3. [Dataset and Data Model](#3-dataset-and-data-model)
4. [Data Preparation](#4-data-preparation)
5. [KPI Framework](#5-kpi-framework)
6. [Analysis and Insights](#6-analysis-and-insights)
7. [Recommendations](#7-recommendations)
8. [Dashboards](#8-dashboards)
9. [Limitations and Data Notes](#9-limitations-and-data-notes)
10. [Repository Structure and How to Reproduce](#10-repository-structure-and-how-to-reproduce)

---

## 1. Project Overview

**Objective:** give hospital management one view of patient demographics, clinical activity, revenue and insurance performance, and identify where money and efficiency are being lost.

**Business questions**
1. Who are the patients, and how fast is the patient base growing?
2. How many visits happen, of what type, and how many are completed or cancelled?
3. How much is billed, how much is settled, and how much is still outstanding?
4. How are insurance claims performing: approvals, denials, and processing time?
5. Which departments, doctors, diagnoses and lab tests drive the most activity?

**Approach:** cleaned and queried the data in MySQL, built KPI pivots and a 4-page dashboard in Excel, then recreated the analysis in Tableau and Power BI to cross-check results across tools.

---

## 2. Executive Summary

| KPI | Result |
|---|---|
| Total patients                           | 10,000 |
| Total visits                             | 10,000 (March 2023 to March 2025) |
| Visits completed / cancelled / scheduled | 84% / 10% / 6% |
| Average visit duration                   | 56.6 minutes |
| Total amount billed                      | $25.41M |
| Outstanding balance                      | $7.06M (27.8% of billed) |
| Claims fully approved / denied           | 60.8% / 9.2% |
| Average claim processing time            | 11.6 days    |
| Treatment success rate                   | 33.01%       |

**Headline findings**
- **Unpaid bills are the largest financial risk.** $7.06M of $25.41M billed is outstanding, and 91% of it ($6.41M) sits in bills that are still fully pending.
- **Claims are a second leak.** Only 60.8% of claims are fully approved. 17.9% are partially approved, 12.1% are still pending and 9.2% are denied.
- **Denials have no single cause.** They are spread across 8 reasons, none above 15% of denials. Denial rates differ by insurer, from 7.1% to 11.9%.
- **Activity is evenly spread** across visit types, departments and diagnoses, so no department or diagnosis dominates demand.

---

## 3. Dataset and Data Model

10 linked tables. The data is event-level, with one row per visit, bill, claim and so on.

| Table | Contents | Size |
|---|---|---|
| Patient | Demographics, state, chronic condition, allergies, patient status, registration date | 10,000 |
| Doctor | Specialty, years of experience, department, active status | 1,000 |
| Department | Department reference data | 5 |
| Visit | Visit type, status, diagnosis, duration, follow-up flag | 10,000 |
| Treatment | Treatment type and name, outcome, direct and total episode cost | 10,000 |
| Lab Test | Test name, result, numeric value, reference range | 10,000 |
| Billing | Amount billed, insurance covered, patient paid, outstanding, payment status | 10,000 |
| Insurance Provider | Provider reference data | 15 |
| Insurance Policy | Plan type, coverage tier, premium, deductible, policy status | 10,000 |
| Insurance Claims | Claim status, denial reason, processing days, network status | 10,000 |

**Relationships:** Visit connects Patient, Doctor and Department. Treatment, Lab Test and Billing connect to Visit. Claims connect to Billing and Insurance Policy. Policies connect Patients to Insurance Providers.

---

## 4. Data Preparation

Done in MySQL (`healthcare_sql.sql`):

- **Fixed corrupted column headers.** CSV import left a hidden BOM prefix on the first column of each table (for example `ï»¿Claim_ID`), so these were renamed in every table.
- **Cleaned lab results.** Blank numeric results were handled, the column was converted to `DECIMAL(10,2)`, and placeholder zeros were set to `NULL` so they don't distort averages.
- **Converted text dates** to real dates with `STR_TO_DATE` for registration and visit dates, enabling monthly trends.
- **Validated every KPI** across SQL, Excel, Tableau and Power BI. Totals match: 10,000 patients, $25.41M billed, $7.06M outstanding.
  
---

## 5. KPI Framework

| KPI | Definition |
|---|---|
| Total patients          | Distinct patient IDs |
| Chronic patient rate    | Patients with status "Chronic" / all patients |
| Visit completion rate   | Visits with status "Completed" / all visits |
| Treatment success rate  | Treatments with outcome "Successful" / all treatments |
| Total billed            | Sum of amount billed |
| Outstanding balance     | Sum of the outstanding field in Billing |
| Claim approval rate     | Claims with status "Approved" / all claims |
| Claim denial rate       | Claims with status "Denied" / all claims |
| Average processing days | Mean processing days across claims |

---

## 6. Analysis and Insights

### 6.1 Patients
- **10,000 patients**, average age **48.9**. Gender split is nearly even: Female 33.1%, Male 32.8%, Other 34.0%.
- **80.4% have "Chronic" status** (8,035 patients). The main conditions are Hypertension (2,054), Diabetes (2,030) and Asthma (1,990).
- The patient base is spread evenly across five states (about 2,000 each; Texas is highest at 2,011).
- New registrations run at about **400 a month** (excluding the partial first and last months). The 26–35 age group is the largest (1,456).

### 6.2 Visits and clinical operations
- **8,400 visits completed**, 1,000 cancelled and 600 still scheduled.
- Visit types are balanced: Specialist Consultation 2,559, Follow-up 2,521, Routine Checkup 2,482, Emergency 2,438.
- **General Medicine is the busiest department (2,170)**, followed by Pediatrics (2,092), Cardiology (2,068), Orthopedics (1,846) and Neurology (1,824).
- Top diagnosis is **Migraine (2,039)**, but all five diagnoses sit within about 4% of each other.
- 1,000 doctors with an average of 21 years of experience. Lab tests are spread across CT Scan (2,077), X-Ray (2,014), MRI (1,993), Urine (1,987) and Blood (1,929).

### 6.3 Billing and revenue
| Payment status | Bills         | Billed amount |
|--------------- |  ----------   |  -----------  |
| Paid           | 5,958 (59.6%) |    $15.15M    |
| Partially paid | 1,518 (15.2%) |    $3.85M     |
| Pending        | 2,524 (25.2%) |    $6.41M     |

- Insurance covers **57.0%** of the billed amount; the patient share is 43.0%.
- **Outstanding balance of $7.06M = $6.41M (pending bills) + $0.65M (partially paid bills).** Getting the pending bills settled is where almost all of the recoverable value is.
- Revenue is split evenly across the four visit types (about 25% each).

### 6.4 Insurance claims
- 10,000 claims: **Approved 6,075 (60.8%)**, Partially approved 1,790 (17.9%), Pending 1,211 (12.1%), **Denied 924 (9.2%)**.
- **83% of claims are in-network.** Average processing time is **11.6 days**.
- **Denial reasons are fragmented:** Experimental Procedure 134, Not Medically Necessary 125, Prior Authorization Required 120, Out-of-Network 119, Eligibility Issue 113, Duplicate Claim 109, Exceeded Benefit Limit 102, Coding Error 102.
- **Denial rate by insurer ranges from 7.1% (BCBS Florida) to 11.9% (Aetna).** Molina Healthcare (11.8%) and Kaiser Permanente (11.5%) are also high.
- 93.4% of policies are active (9,342); 382 are lapsed and 276 terminated.

### 6.5 Treatments
- Treatment mix: Vaccination 2,567, Medication 2,504, Surgery 2,502, Physical Therapy 2,427.
- Outcomes are almost equally split: Successful 33.0%, Ongoing 33.5%, Failed 33.5%.

---

## 7. Recommendations

These come from this dataset and should be validated with real operational data.

1. **Prioritise collections on pending bills.** They hold $6.41M, about 91% of the outstanding balance. A follow-up workflow for bills still fully pending would recover far more than chasing partial payments ($0.65M).
2. **Clear the claims backlog and target weak insurers.** 1,211 claims are pending. Review the contracts and submission quality for the highest-denial insurers (Aetna, Molina, Kaiser) before looking at individual denial reasons.
3. **Tighten claim submission checks.** Duplicate claims (109) and coding errors (102) are preventable denials and are fixed in-house.
4. **Reduce cancellations.** 1,000 visits (10%) were cancelled. Reminders and quick rebooking would recover clinic capacity.

---

## 8. Dashboards

**Tableau:** a one-page dashboard with filters for gender, department, age group and provider. It shows total patients, outstanding balance, total claims, approved claims, total billed and total visits, plus age distribution, visits by department, patients by insurer, gender split, chronic conditions and monthly visit trends.

**Excel:** a 4-page dashboard with slicers.

| Patients | Clinical Operations |
| ![Patients](Hospital%20Operation%20overview%20excel.png)
| ![Clinical Operations](Clinical%20Operation%20Analysis%20excel.png) |

| Doctor and Lab Tests | Financial and Billing |
| ![Doctor and Lab Tests](Doctor%20%26%20lab%20test%20analysis%20excel.png) | 
| ![Financial and Billing](Financial%20%26%20billing%20analysis%20excel.png) |

**Power BI:** an interactive version of the same analysis (`Health care project Excelr.pbix`).

---

## 9. Limitations and Data Notes

- **Synthetic-looking data.** Diagnoses, visit types, departments and treatment outcomes split almost evenly (for example each diagnosis is about 20% of visits, and each treatment outcome about one-third). The findings describe this dataset, not a real hospital.
- **Payment fields need care.** For pending bills, the "insurance covered" and "patient paid" fields still add up to the billed amount, so the patient-paid share of billed (42.98% in the SQL output) shows how the bill is split, not cash received. **Use the outstanding balance to judge cash risk.**
- The first and last months (March 2023 and March 2025) are partial, so they are excluded from monthly averages.
- Analysis is descriptive. It shows what happened, not why.

---
## Certification
**Data Analyst Capstone Program: AXON Healthcare Analytics Capstone Project**, Certificate of Completion, issued 12 December 2026 (Mentor: Mahendra Singh). 
Certificate ID: DA-AXON-A033CE2. [Verify](https://emr-site-nine.vercel.app/#verify=DA-AXON-A033CE2)
![Certification](AXON_Certificate_Ayush_Kumar.jpg) |
![Certification](AXON_Certificate_Ayush_Kumar.pdf) |
---


## 10. Repository Structure and How to Reproduce
```
├── README.md
├── healthcare_sql.sql               Cleaning steps and KPI queries
├── HealthCare dashboard.xlsx        Excel workbook with the 4-page dashboard
├── Health care dashboard.twbx       Tableau packaged workbook
├── Health care project Excelr.pbix  Power BI report
└── *.png                            Dashboard screenshots
```

**To reproduce the SQL analysis**
1. Create a MySQL database called `healthcare`.
2. Import the 10 tables as CSV (table names: `patient`, `doctor`, `department`, `visit`, `treatment`, `lab_test`, `billing`, `insurance_provider`, `insurance_policy`, `insurance_claims`).
3. Run `healthcare_sql.sql` from the top. The cleaning steps come first, then the KPI queries.

---

## Skills Demonstrated
SQL (cleaning, aggregation, date handling) · KPI design · Data modelling · Excel dashboards · Tableau · Power BI · Business storytelling

## Author
**Ayush Kumar** · [LinkedIn](https://linkedin.com/in/ak-ayushkumar)
