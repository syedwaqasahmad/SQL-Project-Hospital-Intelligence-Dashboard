# SQL Project: Hospital Intelligence Dashboard

"SQL project for a Junior Healthcare Data Analyst role creating a **Hospital Intelligence Dashboard**. Focuses on data-driven insights from patient records: analyzing **encounter trends** (duration, class), **financials** (costs, payer coverage), and **patient behavior** (readmissions). Goal: improve service efficiency, optimize costs, and enhance patient care."

---

## 🎯 Key Objectives

This project addresses core business questions from hospital management across four key domains:

1.  **Encounter Trends:** Analyzing volume and classification (Inpatient, Emergency, etc.) over time.
2.  **Financial & Coverage Insights:** Identifying procedure costs, top procedures, and insurance coverage gaps.
3.  **Patient Behavior & Risk:** Calculating readmission rates within 30 days and analyzing lifetime patient journeys.
4.  **Advanced Logic:** Utilizing CTEs and CASE statements to perform complex pivoting and find most recent records.

---

## 🛠️ Technologies Used

* **Database:** SQL (Dialect can be [e.g., PostgreSQL / MySQL / SQL Server])
* **Query Language:** Advanced SQL (utilizing CTEs, Window Functions, and Aggregate Functions).
* **Data Source:** Simulated Hospital Data Schema (provided in `Hospital+Patient+Records.zip`).
* **Reporting:** Analysis and results submitted in a PDF report.

---

## 📊 Project Highlights & Key Findings

The full results and visualizations are available in the **SQL Revised.pdf** report. Notable insights include:

* **Readmission Rate:** Calculation of the critical 30-day patient readmission rate to identify high-risk areas.
* **Zero-Coverage Risk:** Quantification of the percentage of encounters that occurred with no payer coverage, highlighting financial exposure.
* **Procedure Cost Analysis:** Identification of the top 10 costliest procedures by average base cost for potential cost optimization review.
* **Patient Journey Mapping:** Analysis of the time difference between each patient's first and latest encounter to understand engagement duration.

---

## 📂 Repository Contents

| File Name | Description |
| :--- | :--- |
| `SQL_PROJECT.sql` | The final, documented SQL script containing the solution to all 14 project questions. |
| `SQL Revised.pdf` | The final PDF report submitted to stakeholders, including queries, explanations, and result screenshots. **(Contains all results)** |
| `Hospital+Patient+Records.zip` | The original dataset files (CSV) and schema. |
