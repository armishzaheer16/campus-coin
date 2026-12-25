-- =============================================================================
-- CAMPUS COIN - SMART SPENDING STUDENT STYLE
-- Theme: NextGen BudgetBee | Category: End-to-End Web Solutions
-- Competition: TechWiz 7 (Aptech Limited)
-- Database Script: CampusCoin_Database.sql
-- Compatible with: MySQL 8.0+ / MariaDB 10.5+ / PostgreSQL
-- =============================================================================

CREATE DATABASE IF NOT EXISTS campus_coin_db
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_unicode_ci;

USE campus_coin_db;

-- -----------------------------------------------------------------------------
-- 1. TABLE: users
-- Stores student and administrator accounts with role, profile & budget baseline
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS users;
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('student', 'admin') DEFAULT 'student' NOT NULL,
    academic_year VARCHAR(50) DEFAULT 'Freshman', -- e.g., Freshman, Sophomore, Junior, Senior, Graduate
    monthly_allowance_baseline DECIMAL(10, 2) DEFAULT 350.00,
    monthly_savings_goal DECIMAL(10, 2) DEFAULT 80.00,
    status ENUM('active', 'disabled') DEFAULT 'active' NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 2. TABLE: categories
-- Default system categories and user-specific custom categories
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS categories;
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(80) NOT NULL,
    type ENUM('income', 'expense') NOT NULL,
    is_default BOOLEAN DEFAULT TRUE NOT NULL,
    user_id INT NULL, -- NULL if system default; user_id if student custom category
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_categories_user FOREIGN KEY (user_id) 
        REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 3. TABLE: transactions
-- Records student income and expenses, recurring flags, and AI classification
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS transactions;
CREATE TABLE transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    category_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    type ENUM('income', 'expense') NOT NULL,
    description VARCHAR(255) NOT NULL,
    ai_suggested_category INT NULL,
    is_recurring BOOLEAN DEFAULT FALSE,
    recurring_period ENUM('none', 'weekly', 'monthly') DEFAULT 'none',
    notes TEXT NULL,
    date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_transactions_user FOREIGN KEY (user_id) 
        REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_transactions_category FOREIGN KEY (category_id) 
        REFERENCES categories(category_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 4. TABLE: budgets
-- Monthly budget caps per category set by students
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS budgets;
CREATE TABLE budgets (
    budget_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    category_id INT NOT NULL,
    month VARCHAR(7) NOT NULL, -- Format: YYYY-MM
    limit_amount DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_budgets_user FOREIGN KEY (user_id) 
        REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_budgets_category FOREIGN KEY (category_id) 
        REFERENCES categories(category_id) ON DELETE CASCADE,
    UNIQUE KEY uq_user_category_month (user_id, category_id, month)
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 5. TABLE: insights
-- AI-generated monthly spending analysis, pattern flags, and actionable advice
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS insights;
CREATE TABLE insights (
    insight_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    month VARCHAR(7) NOT NULL, -- Format: YYYY-MM
    summary_text TEXT NOT NULL,
    tip_text TEXT NOT NULL,
    is_pinned BOOLEAN DEFAULT FALSE,
    is_dismissed BOOLEAN DEFAULT FALSE,
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_insights_user FOREIGN KEY (user_id) 
        REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 6. TABLE: announcements (Admin Control Panel)
-- System-wide bulletins and financial tips broadcast to all students
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS announcements;
CREATE TABLE announcements (
    announcement_id INT AUTO_INCREMENT PRIMARY KEY,
    admin_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    content TEXT NOT NULL,
    priority ENUM('info', 'warning', 'tip') DEFAULT 'info',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_announcements_admin FOREIGN KEY (admin_id) 
        REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- 7. TABLE: ai_learned_rules (AI Self-Correction Engine)
-- Remembers student's manual overrides to improve future auto-categorization
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS ai_learned_rules;
CREATE TABLE ai_learned_rules (
    rule_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    keyword VARCHAR(100) NOT NULL,
    preferred_category_id INT NOT NULL,
    confidence_weight INT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_rules_user FOREIGN KEY (user_id) 
        REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_rules_category FOREIGN KEY (preferred_category_id) 
        REFERENCES categories(category_id) ON DELETE CASCADE,
    UNIQUE KEY uq_user_keyword (user_id, keyword)
) ENGINE=InnoDB;

-- =============================================================================
-- SEED DATA INSERTION (MANDATORY TEST DATA AS PER SRS SPECIFICATIONS)
-- =============================================================================

-- 1. Insert Default System Administrator and Demonstration Student Users
INSERT INTO users (user_id, name, email, password_hash, role, academic_year, monthly_allowance_baseline, monthly_savings_goal, status)
VALUES 
(1, 'TechWiz Administrator', 'admin@campuscoin.edu', 'Admin@123', 'admin', 'Staff', 0.00, 0.00, 'active'),
(2, 'Alex Chen', 'student@campuscoin.edu', 'Student@123', 'student', 'Sophomore', 450.00, 90.00, 'active'),
(3, 'Sara Khan', 'sara.k@campuscoin.edu', 'Student@123', 'student', 'Junior', 500.00, 120.00, 'active');

-- 2. Insert Default Categories (SRS Specified)
-- Income Categories
INSERT INTO categories (category_id, name, type, is_default, user_id) VALUES
(1, 'Allowance', 'income', TRUE, NULL),
(2, 'Part-time Job', 'income', TRUE, NULL),
(3, 'Scholarship', 'income', TRUE, NULL),
(4, 'Gift', 'income', TRUE, NULL),
(5, 'Other Income', 'income', TRUE, NULL);

-- Expense Categories
INSERT INTO categories (category_id, name, type, is_default, user_id) VALUES
(6, 'Food', 'expense', TRUE, NULL),
(7, 'Transport', 'expense', TRUE, NULL),
(8, 'Hostel/Rent', 'expense', TRUE, NULL),
(9, 'Academics', 'expense', TRUE, NULL),
(10, 'Subscriptions', 'expense', TRUE, NULL),
(11, 'Entertainment', 'expense', TRUE, NULL),
(12, 'Miscellaneous', 'expense', TRUE, NULL);

-- 3. Insert Demonstration Budget Caps for Student #2 (Alex Chen)
INSERT INTO budgets (user_id, category_id, month, limit_amount) VALUES
(2, 6, '2026-09', 140.00), -- Food
(2, 7, '2026-09', 50.00),  -- Transport
(2, 8, '2026-09', 150.00), -- Hostel/Rent
(2, 9, '2026-09', 60.00),  -- Academics
(2, 10, '2026-09', 20.00), -- Subscriptions
(2, 11, '2026-09', 40.00); -- Entertainment

-- 4. Insert Realistic Historical Transactions for Demonstration
INSERT INTO transactions (user_id, category_id, amount, type, description, is_recurring, date) VALUES
-- September 2026
(2, 1, 450.00, 'income', 'Monthly Parents Allowance', TRUE, '2026-09-01'),
(2, 2, 135.00, 'income', 'Library Assistant Work Study', FALSE, '2026-09-15'),
(2, 8, 150.00, 'expense', 'Monthly Hostel Room Share', TRUE, '2026-09-02'),
(2, 6, 12.50, 'expense', 'Campus Cafeteria Lunch', FALSE, '2026-09-03'),
(2, 7, 45.00, 'expense', 'Metro Monthly Student Pass', TRUE, '2026-09-04'),
(2, 9, 58.00, 'expense', 'Algorithms & Data Structures Textbook', FALSE, '2026-09-06'),
(2, 6, 28.50, 'expense', 'Late Night Food Delivery', FALSE, '2026-09-09'),
(2, 10, 5.99, 'expense', 'Spotify Student Plan', TRUE, '2026-09-10'),
(2, 11, 16.00, 'expense', 'Weekend Cinema Outing', FALSE, '2026-09-12'),
(2, 6, 15.00, 'expense', 'Canteen Meals', FALSE, '2026-09-14'),
(2, 6, 32.00, 'expense', 'Campus Bistro Pizza Party', FALSE, '2026-09-18'),
(2, 10, 9.99, 'expense', 'Streaming App Subscription', TRUE, '2026-09-20'),
-- August 2026 (Historical)
(2, 1, 450.00, 'income', 'Monthly Parents Allowance', TRUE, '2026-08-01'),
(2, 8, 150.00, 'expense', 'Hostel Rent', TRUE, '2026-08-02'),
(2, 6, 85.00, 'expense', 'August Meals & Snacks', FALSE, '2026-08-10'),
(2, 7, 45.00, 'expense', 'Metro Pass', TRUE, '2026-08-05'),
-- July 2026 (Historical)
(2, 1, 450.00, 'income', 'Monthly Parents Allowance', TRUE, '2026-07-01'),
(2, 8, 150.00, 'expense', 'Hostel Rent', TRUE, '2026-07-02'),
(2, 6, 90.00, 'expense', 'July Groceries & Food', FALSE, '2026-07-15'),
(2, 11, 35.00, 'expense', 'Concert Outing', FALSE, '2026-07-20');

-- 5. Insert Sample AI Spending Insights & Advice
INSERT INTO insights (user_id, month, summary_text, tip_text, is_pinned) VALUES
(2, '2026-09', 
 'Food spending is trending 32% above your historical average ($88.00 spent so far vs. $65.00 projected mid-month).', 
 'You could save ~$45/month by utilizing campus mess coupons instead of outside food deliveries. Setting a $25 weekly cap on dining out will protect your savings goal.', 
 TRUE),
(2, '2026-08', 
 'August was a disciplined month! Total expenses remained within 85% of your baseline cap.', 
 'You successfully saved $82.50 towards your target emergency fund. Excellent financial pacing!', 
 FALSE);

-- 6. Insert System Announcements (Broadcasted by Admin)
INSERT INTO announcements (admin_id, title, content, priority) VALUES
(1, 'Welcome to Campus Coin 2026!', 'Smart spending student style is now live. Make sure to set your category budgets in the Smart Budget tab.', 'info'),
(1, 'Mid-Semester Exam Tip', 'Library textbooks and study guides can be rented digitally at 50% discount via the student portal.', 'tip');

-- 7. Insert AI Initial Learned Rules
INSERT INTO ai_learned_rules (user_id, keyword, preferred_category_id) VALUES
(2, 'canteen', 6),
(2, 'subway', 6),
(2, 'uber', 7),
(2, 'metro', 7),
(2, 'coursera', 9),
(2, 'netflix', 10);

-- =============================================================================
-- HELPER VIEWS FOR REAL-TIME ANALYTICS & REPORTS
-- =============================================================================

-- View: Student Monthly Category Expense Summary
CREATE OR REPLACE VIEW view_monthly_category_expenses AS
SELECT 
    t.user_id,
    DATE_FORMAT(t.date, '%Y-%m') AS month,
    c.name AS category_name,
    SUM(t.amount) AS total_spent,
    COUNT(t.transaction_id) AS transaction_count
FROM transactions t
JOIN categories c ON t.category_id = c.category_id
WHERE t.type = 'expense'
GROUP BY t.user_id, DATE_FORMAT(t.date, '%Y-%m'), c.name;

-- View: System-wide Usage Statistics for Administrator Control Panel
CREATE OR REPLACE VIEW view_admin_usage_stats AS
SELECT 
    (SELECT COUNT(*) FROM users WHERE role = 'student' AND status = 'active') AS active_students,
    (SELECT COUNT(*) FROM transactions) AS total_transactions,
    (SELECT IFNULL(SUM(amount), 0) FROM transactions WHERE type = 'expense') AS total_expense_volume,
    (SELECT IFNULL(SUM(amount), 0) FROM transactions WHERE type = 'income') AS total_income_volume;

-- End of CampusCoin_Database.sql
