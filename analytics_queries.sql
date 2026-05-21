-- ============================================================
-- CREDIT RISK & FRAUD DETECTION - ANALYTICS QUERIES
-- ============================================================

-- ============================================================
-- QUERY 1: HIGH RISK CUSTOMERS (For Manual Review)
-- ============================================================
SELECT 
    c.customer_id,
    c.age,
    c.employment_type,
    c.annual_income,
    c.credit_score,
    la.loan_amount,
    la.loan_term_months,
    la.debt_to_income_ratio,
    la.num_late_payments_12m,
    rp.default_probability,
    rp.risk_category
FROM customers c
JOIN loan_applications la ON c.customer_id = la.customer_id
JOIN risk_predictions rp ON la.application_id = rp.application_id
WHERE rp.risk_category IN ('High', 'Very High')
    AND la.status = 'Pending'
ORDER BY rp.default_probability DESC
LIMIT 100;

-- ============================================================
-- QUERY 2: PORTFOLIO RISK DISTRIBUTION
-- ============================================================
SELECT 
    risk_category,
    COUNT(*) as customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as percentage,
    SUM(loan_amount) as total_exposure,
    AVG(default_probability) as avg_default_prob
FROM vw_customer_risk_profile
GROUP BY risk_category
ORDER BY avg_default_prob DESC;

-- ============================================================
-- QUERY 3: FRAUD DETECTION - SUSPICIOUS PATTERNS
-- ============================================================
SELECT 
    ct.customer_id,
    c.credit_score,
    COUNT(*) as transaction_count_30d,
    SUM(ct.transaction_amount) as total_amount_30d,
    AVG(ct.transaction_amount) as avg_transaction_amount,
    MAX(ct.transaction_amount) as max_transaction_amount,
    ct.device_risk_score,
    ct.location_risk_score,
    COUNT(DISTINCT ct.device_id) as unique_devices,
    CASE 
        WHEN COUNT(*) > 50 AND AVG(ct.transaction_amount) > 10000 THEN 'High Risk'
        WHEN ct.device_risk_score > 70 OR ct.location_risk_score > 70 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END as fraud_risk_level
FROM customer_transactions ct
JOIN customers c ON ct.customer_id = c.customer_id
WHERE ct.transaction_date >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY ct.customer_id, c.credit_score, ct.device_risk_score, ct.location_risk_score
HAVING COUNT(*) > 20 OR AVG(ct.transaction_amount) > 5000
ORDER BY total_amount_30d DESC;

-- ============================================================
-- QUERY 4: CREDIT SCORE BUCKET ANALYSIS
-- ============================================================
SELECT 
    CASE 
        WHEN c.credit_score >= 750 THEN 'Excellent (750+)'
        WHEN c.credit_score >= 650 THEN 'Good (650-749)'
        WHEN c.credit_score >= 550 THEN 'Fair (550-649)'
        ELSE 'Poor (<550)'
    END as credit_tier,
    COUNT(*) as total_customers,
    AVG(la.loan_amount) as avg_loan_amount,
    AVG(rp.default_probability) as avg_default_prob,
    SUM(CASE WHEN rp.default_probability > 0.5 THEN 1 ELSE 0 END) as high_risk_count,
    ROUND(SUM(CASE WHEN rp.default_probability > 0.5 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as high_risk_pct
FROM customers c
JOIN loan_applications la ON c.customer_id = la.customer_id
JOIN risk_predictions rp ON la.application_id = rp.application_id
GROUP BY 
    CASE 
        WHEN c.credit_score >= 750 THEN 'Excellent (750+)'
        WHEN c.credit_score >= 650 THEN 'Good (650-749)'
        WHEN c.credit_score >= 550 THEN 'Fair (550-649)'
        ELSE 'Poor (<550)'
    END
ORDER BY avg_default_prob;

-- ============================================================
-- QUERY 5: REAL-TIME FRAUD ALERTS (Last 24 Hours)
-- ============================================================
SELECT 
    fa.alert_id,
    fa.transaction_id,
    fa.customer_id,
    ct.transaction_amount,
    ct.transaction_date,
    fa.fraud_probability,
    fa.alert_type,
    fa.alert_status,
    c.credit_score,
    ct.device_risk_score,
    ct.location_risk_score
FROM fraud_alerts fa
JOIN customer_transactions ct ON fa.transaction_id = ct.transaction_id
JOIN customers c ON fa.customer_id = c.customer_id
WHERE fa.created_at >= CURRENT_DATE - INTERVAL '24 hours'
    AND fa.alert_status = 'Open'
ORDER BY fa.fraud_probability DESC;

-- ============================================================
-- QUERY 6: MONTHLY DEFAULT RATE TREND
-- ============================================================
SELECT 
    DATE_TRUNC('month', la.application_date) as month,
    COUNT(*) as total_applications,
    SUM(CASE WHEN rp.default_probability > 0.5 THEN 1 ELSE 0 END) as predicted_defaults,
    ROUND(SUM(CASE WHEN rp.default_probability > 0.5 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as predicted_default_rate,
    SUM(la.loan_amount) as total_disbursed,
    SUM(CASE WHEN rp.default_probability > 0.5 THEN la.loan_amount ELSE 0 END) as at_risk_amount
FROM loan_applications la
JOIN risk_predictions rp ON la.application_id = rp.application_id
GROUP BY DATE_TRUNC('month', la.application_date)
ORDER BY month DESC;

-- ============================================================
-- QUERY 7: FEATURE IMPORTANCE TRACKING (For Model Monitoring)
-- ============================================================
-- This query helps track which features are most correlated with defaults
SELECT 
    AVG(CASE WHEN rp.default_probability > 0.5 THEN la.debt_to_income_ratio END) as avg_dti_high_risk,
    AVG(CASE WHEN rp.default_probability <= 0.5 THEN la.debt_to_income_ratio END) as avg_dti_low_risk,
    AVG(CASE WHEN rp.default_probability > 0.5 THEN la.credit_utilization END) as avg_util_high_risk,
    AVG(CASE WHEN rp.default_probability <= 0.5 THEN la.credit_utilization END) as avg_util_low_risk,
    AVG(CASE WHEN rp.default_probability > 0.5 THEN c.credit_score END) as avg_credit_high_risk,
    AVG(CASE WHEN rp.default_probability <= 0.5 THEN c.credit_score END) as avg_credit_low_risk,
    AVG(CASE WHEN rp.default_probability > 0.5 THEN la.num_late_payments_12m END) as avg_late_high_risk,
    AVG(CASE WHEN rp.default_probability <= 0.5 THEN la.num_late_payments_12m END) as avg_late_low_risk
FROM loan_applications la
JOIN customers c ON la.customer_id = c.customer_id
JOIN risk_predictions rp ON la.application_id = rp.application_id;

-- ============================================================
-- QUERY 8: EARLY WARNING SYSTEM (Customers showing deteriorating patterns)
-- ============================================================
WITH customer_trends AS (
    SELECT 
        customer_id,
        COUNT(*) as recent_transactions,
        AVG(transaction_amount) as avg_amount,
        MAX(transaction_amount) as max_amount,
        COUNT(DISTINCT device_id) as device_changes,
        AVG(device_risk_score) as avg_device_risk
    FROM customer_transactions
    WHERE transaction_date >= CURRENT_DATE - INTERVAL '7 days'
    GROUP BY customer_id
)
SELECT 
    ct.customer_id,
    c.credit_score,
    c.annual_income,
    ct.recent_transactions,
    ct.avg_amount,
    ct.max_amount,
    ct.device_changes,
    ct.avg_device_risk,
    CASE 
        WHEN ct.device_changes > 3 AND ct.avg_device_risk > 60 THEN 'Critical'
        WHEN ct.recent_transactions > 30 AND ct.avg_amount > 10000 THEN 'High Risk'
        WHEN ct.avg_device_risk > 50 THEN 'Medium Risk'
        ELSE 'Normal'
    END as alert_level
FROM customer_trends ct
JOIN customers c ON ct.customer_id = c.customer_id
WHERE ct.device_changes > 2 OR ct.recent_transactions > 20 OR ct.avg_device_risk > 40
ORDER BY ct.avg_device_risk DESC, ct.recent_transactions DESC;
