# TechWiz 7 — Project Documentation & Specification Report
## Campus Coin: Smart Spending Student Style
**Theme:** NextGen BudgetBee  
**Category:** End-to-End Web Solutions  
**Version:** 1.0 (Final Tournament Submission)  
**Organized By:** Aptech Limited  

---

## 1. Problem Definition & Necessity
College and university students routinely receive funds from irregular, multiple sources including monthly family allowances, part-time jobs, work-study programs, scholarships, and occasional gifts. Unlike salaried professionals with fixed pay cycles and complex financial commitments, students face unique spending patterns (campus mess, canteens, hostel rent, textbooks, course stationery, public transit passes, shared digital subscriptions, and social outings).

Conventional personal finance applications are typically:
1. **Adult-Centric & Overly Complex:** Burdened with tax planning, investment portfolios, and mortgage tracking.
2. **Dependent on Bank Linkages:** Require third-party financial aggregators (e.g., Plaid), which are often unavailable to international or younger students.
3. **Subscription-Gated:** Imposing monthly fees that students cannot justify.

**Campus Coin (NextGen BudgetBee)** closes this critical gap by delivering a lightweight, responsive, student-first platform. It offers rapid transaction entry, real-time budget consumption alerts, automated AI categorization, a personalized saving tips engine, and visual 6-month trends without requiring linked bank accounts or financial expertise.

---

## 2. Design Specifications & System Architecture

### 2.1 Three-Tier System Architecture
Campus Coin is engineered following standard three-tier architecture:

```
+-------------------------------------------------------------------------------+
|                           PRESENTATION LAYER                                  |
|  - HTML5, CSS3 Custom Tokens (NextGen BudgetBee Honey/Charcoal Palette)      |
|  - Bootstrap 5.3.3 + FontAwesome 6 + Plus Jakarta Sans & Outfit Typography    |
|  - Chart.js 4.4 Data Visualizations (6-Month Trends & Category Doughnut)     |
|  - Accessibility Module: WCAG Dark/Light Mode + Scalable Font Resizer (A-/A+) |
|  - Interactive Sitemap & Real-Time Alert Banners                             |
+---------------------------------------+---------------------------------------+
                                        | (DOM Events & Reactive UI)
                                        v
+-------------------------------------------------------------------------------+
|                         APPLICATION / API LAYER                               |
|  - Session & Role Guard: Role-based differentiation ('Student' vs 'Admin')    |
|  - AI Categorization Engine: Sub-string & n-gram matcher with confidence score |
|  - Machine Learning Feedback Loop: Learns from student manual overrides       |
|  - Budget Meter & Anomaly Detection: Flags >2.5x outliers & duplicate records |
|  - Forecasting Module: Linear burn-rate + fixed recurring costs projection    |
|  - Report & PDF Engine: html2pdf / print generator for official statements    |
+---------------------------------------+---------------------------------------+
                                        | (Data Persistence)
                                        v
+-------------------------------------------------------------------------------+
|                             DATA LAYER                                        |
|  - Production Script: CampusCoin_Database.sql (MySQL 8.0+ / MariaDB)          |
|  - Client-Side Engine: HTML5 LocalStorage for zero-dependency live execution  |
|  - Relational Schema: users, categories, transactions, budgets, insights,     |
|    announcements, ai_learned_rules                                            |
+-------------------------------------------------------------------------------+
```

---

## 3. Diagrams & Process Workflows

### 3.1 Data Flow Diagram (DFD Level 0 — Context Diagram)
```
     +------------------+
     |                  | ---- 1. Login / Register / Profile Setup -----> +-----------------------+
     |  Student User    | <--- 2. Dashboard, Budget Alerts, AI Insights - |                       |
     |                  | ---- 3. Log Transactions / Import CSV --------> |      CAMPUS COIN      |
     +------------------+                                                 |    WEB APPLICATION    |
                                                                          |   (NextGen BudgetBee) |
     +------------------+                                                 |                       |
     |  System          | ---- 4. Admin Auth & Manage Default Cats -----> |                       |
     |  Administrator   | ---- 5. Broadcast Announcements --------------> |                       |
     |                  | <--- 6. Global Volume & User Account Stats ---- +-----------------------+
     +------------------+
```

### 3.2 Data Flow Diagram (DFD Level 1 — Detailed Subsystems)
```
 Student Request
       |
       v
 [1.0 Auth & Profile Engine] ---> (Store: Users)
       |
       +---> [2.0 Transaction Logging & AI Classifier] 
                   |---> AI Matcher / Learned Rules Dict
                   |---> Outlier & Anomaly Detection
                   v
             (Store: Transactions)
                   |
                   v
 [3.0 Budget & Consumption Evaluator] ---> (Store: Budgets)
       |
       |---> Alert Trigger (<80% Normal, 80-99% Warning, >=100% Critical)
       v
 [4.0 Reporting & Forecasting Engine]
       |---> 6-Month Income vs. Expense Trend Chart
       |---> Donut Category Distribution
       |---> Weekly Velocity Breakdown & Linear Projection
       v
 [5.0 AI Insights & Savings Coach] ---> (Store: Insights & Pinned Tips)
```

### 3.3 Activity Flowchart: Transaction Logging with AI Self-Learning
```
[Start: Student Types Description]
               |
               v
   [Is Keyword in Learned Rules?]
     /                      \
   (Yes)                    (No)
    /                         \
[Load Learned Category]    [Check Base AI Keyword Dictionary]
    \                         /
     v                       v
    [Display AI Suggestion Badge & Confidence %]
               |
               v
   [Student Accepts or Overrides Category?]
     /                      \
 (Accepts)              (Overrides)
    /                         \
[Keep Category]         [Save New Rule: Keyword -> Category into Learned Dict]
    \                         /
     +-----------+-----------+
                 |
                 v
   [Is Amount > 2.5x Mean Average?]
     /                      \
   (Yes)                    (No)
    /                         \
[Attach Anomaly Flag]    [Normal Status]
    \                         /
     v                       v
     [Save Transaction to Database]
                 |
                 v
[Recalculate Budget Progress & Refresh UI]
```

---

## 4. Database Design & Entity-Relationship Schema

The database is structured in 3rd Normal Form (3NF) to ensure integrity, fast query response times, and clean cascading deletions.

### 4.1 Data Dictionary
| Table Name | Primary Key | Foreign Keys | Purpose |
| :--- | :--- | :--- | :--- |
| `users` | `user_id` | None | Stores student credentials, academic year, allowance baseline, and savings goal. |
| `categories` | `category_id` | `user_id` (NULL for system defaults) | Stores default and custom income/expense categories with budget allocations. |
| `transactions` | `transaction_id` | `user_id`, `category_id` | Individual income/expense records, recurring flags, and anomaly tags. |
| `budgets` | `budget_id` | `user_id`, `category_id` | Monthly cap allocations per category per student. |
| `insights` | `insight_id` | `user_id` | AI-generated month summaries, trend observations, and saving tips. |
| `announcements`| `announcement_id`| `admin_id` (`users.user_id`) | Global university alerts and tips broadcast by administrators. |
| `ai_learned_rules`| `rule_id`| `user_id`, `category_id` | Custom classification dictionary learned from student overrides. |

---

## 5. Test Data Used in the Project

The application comes pre-loaded with realistic university student records for testing:

### 5.1 Student Profile
* **Student Name:** Alex Chen
* **Email:** `student@campuscoin.edu`
* **Academic Year:** Sophomore (2nd Year)
* **Monthly Allowance Baseline:** $450.00
* **Monthly Savings Goal:** $90.00
* **Overall Monthly Budget Cap:** $380.00

### 5.2 Transactions Dataset (September 2026 Sample)
1. `2026-09-01`: Monthly Parents Allowance — **+$450.00** (Allowance / Income, Monthly Recurring)
2. `2026-09-02`: Hostel Room Rent Share — **-$150.00** (Hostel/Rent, Monthly Recurring)
3. `2026-09-03`: Campus Canteen Lunch — **-$12.50** (Food, Discretionary)
4. `2026-09-04`: City Metro Pass Monthly — **-$45.00** (Transport, Monthly Recurring)
5. `2026-09-06`: Data Structures Textbook — **-$58.00** (Academics, One-time)
6. `2026-09-09`: Late Night Food Delivery — **-$28.50** (Food, AI Flagged Outlier)
7. `2026-09-10`: Spotify Student Plan — **-$5.99** (Subscriptions, Monthly Recurring)
8. `2026-09-12`: Weekend Cinema Movie — **-$16.00** (Entertainment)
9. `2026-09-15`: Library Work Study Gig — **+$135.00** (Part-time Job / Income)
10. `2026-09-18`: Campus Bistro Pizza Party — **-$32.00** (Food)
11. `2026-09-20`: Streaming Video Subscription — **-$9.99** (Subscriptions, Monthly Recurring)

---

## 6. Project Installation Instructions (MANDATORY)

Campus Coin is engineered for immediate, frictionless demonstration as an End-to-End Web Solution.

### Option A: Zero-Install Instant Browser Launch (Recommended for Judges)
1. Unzip the project submission folder.
2. Locate `index.html` in the root folder.
3. Double-click `index.html` or right-click and choose **Open With > Google Chrome / Microsoft Edge / Mozilla Firefox**.
4. The application initializes immediately with the entire test suite, Chart.js visualizations, dark mode, and pre-seeded student dataset in LocalStorage.

### Option B: Local Web Server (VS Code / Python / Node)
1. Open the project directory in your terminal or IDE.
2. If using Python:
   ```bash
   python -m http.server 8000
   ```
3. If using Node / npx:
   ```bash
   npx serve .
   ```
4. Open your browser and navigate to `http://localhost:8000`.

### Option C: Database Backend Deployment (SQL Execution)
1. Open MySQL Workbench, phpMyAdmin, or your terminal.
2. Execute the provided script:
   ```bash
   mysql -u root -p < CampusCoin_Database.sql
   ```
3. The database `campus_coin_db` with all tables, constraints, foreign keys, views, and seed data will be created.

---

## 7. User Credentials for all Types of Users (MANDATORY)

| User Role | Username / Email | Password | Access Privileges |
| :--- | :--- | :--- | :--- |
| **Student** | `student@campuscoin.edu` | `Student@123` | Dashboard, Quick Logging, CSV Import, AI Coach, Smart Budget, Category Manager, Reports & PDF Export. |
| **Secondary Student**| `sara.k@campuscoin.edu` | `Student@123` | Independent junior-year student account for multi-user testing. |
| **Administrator** | `admin@campuscoin.edu` | `Admin@123` | Direct-access Admin Portal: Manage system default categories, broadcast campus announcements, monitor user accounts, and view global platform telemetry. |

> **Note:** For evaluator convenience, the top accessibility header includes a one-click **"Role Switcher"** allowing judges to toggle seamlessly between **Student View** and **Admin View** without typing credentials!

---

## 8. Application Flow & Sitemap (SRS Page 15 Compliance)

The application includes an interactive Sitemap modal accessible from the top navigation, user profile dropdown, and footer:

1. **Entry & Auth Layer:** Student Registration, Login, Direct Admin Login, Tokenized Password Reset Link simulation, Profile Configuration.
2. **Personalized Dashboard:** Executive Net Margin, Budget vs Actual meter, Top Category highlights, Dynamic AI Coach card, Pinned Tips widget.
3. **Transaction Hub:** Real-time AI auto-categorization, recurring entry flags, anomaly detection, full edit/delete, CSV bulk upload with batch preview.
4. **Manage Own Categories:** Income & Expense categories, system default protection, custom user additions, per-category budget caps.
5. **Reports & Analytics:** 6-Month Income vs. Expense Bar Chart, Donut Category distribution, Weekly burn velocity, Next-Month Linear Projection, PDF & Print Export.
6. **Smart Budget & Goals:** Category consumption meters, overall allowance baseline, savings goal tracker, progressive color-coded alerts (Green, Amber, Crimson).
7. **AI Assistant & Self-Learning:** Real-time categorization playground, Learned Rules dictionary, Monthly narrative generator, historical insight archive.
8. **Pinned Tips & Notes:** Student bookmarked tips, customized financial notes, email report dispatch.
9. **Admin Control Panel:** System-wide announcements, default categories management, student account oversight, platform-wide analytics.

---

## 9. Assumptions Made During Development
1. **Financial Advisory Disclaimers:** In strict compliance with Section 1.5 of the SRS, all AI categorization suggestions and monthly spending insights are advisory in nature and explicitly presented as guidance that students can override.
2. **No Real Banking Gateway:** Campus Coin deliberately avoids third-party bank integration to respect student privacy and eliminate subscription paywalls; manual entry and CSV bulk import fulfill all logging requirements.
3. **Dual Data Persistence:** The solution provides full SQL schemas (`CampusCoin_Database.sql`) for enterprise relational deployments and reactive HTML5 client storage for instant offline evaluation.
