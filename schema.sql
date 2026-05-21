-- ============================================================
-- CREDIT RISK & FRAUD DETECTION - DATABASE SCHEMA
-- ============================================================
-- Run this to create tables in PostgreSQL/MySQL/SQL Server

-- Drop tables if exist (for clean setup)
DROP TABLE IF EXISTS risk_predictions;
DROP TABLE IF EXISTS fraud_alerts;
DROP TABLE IF EXISTS loan_applications;
DROP TABLE IF EXISTS customer_transactions;
DROP TABLE IF EXISTS customers;

-- ============================================================
-- 1. CUSTOMERS TABLE
-- ============================================================
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    age INT NOT NULL CHECK (age >= 18 AND age <= 100),
    gender CHAR(1) CHECK (gender IN ('M', 'F')),
    marital_status VARCHAR(20) CHECK (marital_status IN ('Single', 'Married', 'Divorced', 'Widowed')),
    education VARCHAR(20) CHECK (education IN ('High School', 'Bachelor', 'Master', 'PhD')),
    employment_type VARCHAR(20) CHECK (employment_type IN ('Salaried', 'Self-Employed', 'Business', 'Unemployed')),
    annual_income DECIMAL(12,2) CHECK (annual_income > 0),
    years_employed INT CHECK (years_employed >= 0),
    credit_score INT CHECK (credit_score >= 300 AND credit_score <= 850),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- 2. LOAN APPLICATIONS TABLE
-- ============================================================
CREATE TABLE loan_applications (
    application_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    loan_amount DECIMAL(12,2) NOT NULL CHECK (loan_amount > 0),
    loan_term_months INT NOT NULL CHECK (loan_term_months > 0),
    loan_purpose VARCHAR(50),
    application_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    application_channel VARCHAR(20) CHECK (application_channel IN ('Web', 'Mobile', 'Branch', 'Agent')),
    debt_to_income_ratio DECIMAL(5,2) CHECK (debt_to_income_ratio >= 0 AND debt_to_income_ratio <= 100),
    credit_utilization DECIMAL(5,2) CHECK (credit_utilization >= 0 AND credit_utilization <= 100),
    num_credit_inquiries_6m INT DEFAULT 0,
    num_late_payments_12m INT DEFAULT 0,
    bankruptcy_history INT DEFAULT 0 CHECK (bankruptcy_history IN (0, 1)),
    has_mortgage INT DEFAULT 0 CHECK (has_mortgage IN (0, 1)),
    has_credit_card INT DEFAULT 0 CHECK (has_credit_card IN (0, 1)),
    monthly_emi DECIMAL(12,2),
    savings_balance DECIMAL(12,2),
    existing_loans INT DEFAULT 0,
    status VARCHAR(20) DEFAULT 'Pending' CHECK (status IN ('Pending', 'Approved', 'Rejected', 'Under Review'))
);

-- ============================================================
-- 3. CUSTOMER TRANSACTIONS TABLE (For Fraud Detection)
-- ============================================================
CREATE TABLE customer_transactions (
    transaction_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    transaction_amount DECIMAL(12,2) NOT NULL,
    transaction_type VARCHAR(20) CHECK (transaction_type IN ('Debit', 'Credit', 'Transfer', 'Withdrawal')),
    merchant_category VARCHAR(50),
    device_id VARCHAR(100),
    device_risk_score DECIMAL(5,2) CHECK (device_risk_score >= 0 AND device_risk_score <= 100),
    location_risk_score DECIMAL(5,2) CHECK (location_risk_score >= 0 AND location_risk_score <= 100),
    is_international INT DEFAULT 0 CHECK (is_international IN (0, 1)),
    transaction_velocity_30d INT DEFAULT 0,
    is_fraud INT DEFAULT 0 CHECK (is_fraud IN (0, 1)),
    fraud_confidence DECIMAL(5,4)
);

-- ============================================================
-- 4. RISK PREDICTIONS TABLE (ML Model Outputs)
-- ============================================================
CREATE TABLE risk_predictions (
    prediction_id SERIAL PRIMARY KEY,
    application_id INT REFERENCES loan_applications(application_id),
    customer_id INT REFERENCES customers(customer_id),
    model_name VARCHAR(50) NOT NULL,
    default_probability DECIMAL(5,4) CHECK (default_probability >= 0 AND default_probability <= 1),
    risk_category VARCHAR(20) CHECK (risk_category IN ('Low', 'Medium', 'High', 'Very High')),
    prediction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    shap_values JSON,  -- Store SHAP explanations
    approved_by_model INT DEFAULT 0 CHECK (approved_by_model IN (0, 1))
);

-- ============================================================
-- 5. FRAUD ALERTS TABLE
-- ============================================================
CREATE TABLE fraud_alerts (
    alert_id SERIAL PRIMARY KEY,
    transaction_id INT REFERENCES customer_transactions(transaction_id),
    customer_id INT REFERENCES customers(customer_id),
    alert_type VARCHAR(50),
    fraud_probability DECIMAL(5,4),
    alert_status VARCHAR(20) DEFAULT 'Open' CHECK (alert_status IN ('Open', 'Investigating', 'Confirmed', 'False Positive')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP,
    resolved_by VARCHAR(100)
);

-- ============================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================
CREATE INDEX idx_customers_credit_score ON customers(credit_score);
CREATE INDEX idx_loan_applications_customer ON loan_applications(customer_id);
CREATE INDEX idx_loan_applications_status ON loan_applications(status);
CREATE INDEX idx_transactions_customer ON customer_transactions(customer_id);
CREATE INDEX idx_transactions_date ON customer_transactions(transaction_date);
CREATE INDEX idx_risk_predictions_date ON risk_predictions(prediction_date);
CREATE INDEX idx_fraud_alerts_status ON fraud_alerts(alert_status);

-- ============================================================
-- VIEWS FOR REPORTING
-- ============================================================

-- Risk Portfolio Summary View
CREATE OR REPLACE VIEW vw_risk_portfolio AS
SELECT 
    rp.risk_category,
    COUNT(*) as total_applications,
    AVG(rp.default_probability) as avg_default_probability,
    SUM(la.loan_amount) as total_exposure,
    AVG(la.debt_to_income_ratio) as avg_dti,
    AVG(c.credit_score) as avg_credit_score
FROM risk_predictions rp
JOIN loan_applications la ON rp.application_id = la.application_id
JOIN customers c ON rp.customer_id = c.customer_id
GROUP BY rp.risk_category;

-- Fraud Trends View
CREATE OR REPLACE VIEW vw_fraud_trends AS
SELECT 
    DATE_TRUNC('month', transaction_date) as month,
    COUNT(*) as total_transactions,
    SUM(is_fraud) as fraud_count,
    ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 2) as fraud_rate_pct,
    AVG(transaction_amount) as avg_transaction_amount,
    SUM(CASE WHEN is_fraud = 1 THEN transaction_amount ELSE 0 END) as fraud_amount
FROM customer_transactions
GROUP BY DATE_TRUNC('month', transaction_date)
ORDER BY month DESC;

-- Customer Risk Profile View
CREATE OR REPLACE VIEW vw_customer_risk_profile AS
SELECT 
    c.customer_id,
    c.age,
    c.gender,
    c.employment_type,
    c.annual_income,
    c.credit_score,
    la.loan_amount,
    la.debt_to_income_ratio,
    la.credit_utilization,
    la.num_late_payments_12m,
    la.bankruptcy_history,
    rp.default_probability,
    rp.risk_category,
    CASE 
        WHEN rp.default_probability > 0.7 THEN 'Reject'
        WHEN rp.default_probability > 0.4 THEN 'Manual Review'
        ELSE 'Auto Approve'
    END as recommended_action
FROM customers c
LEFT JOIN loan_applications la ON c.customer_id = la.customer_id
LEFT JOIN risk_predictions rp ON la.application_id = rp.application_id;
