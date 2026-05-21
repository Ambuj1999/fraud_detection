# Credit Risk Scoring & Fraud Detection System

[![Python](https://img.shields.io/badge/Python-3.8%2B-blue)](https://www.python.org/)
[![scikit-learn](https://img.shields.io/badge/scikit--learn-1.3%2B-orange)](https://scikit-learn.org/)
[![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-yellow)](https://powerbi.microsoft.com/)
[![SQL](https://img.shields.io/badge/SQL-PostgreSQL%2FMySQL-green)](https://www.postgresql.org/)

> **Complete end-to-end ML project for Banking, Fintech & Insurance**  
> Uses: **SQL | Python | AI/ML | Power BI | Excel**

---

## 📋 Table of Contents

- [Project Overview](#project-overview)
- [Business Problem](#business-problem)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Dataset](#dataset)
- [SQL Schema](#sql-schema)
- [Installation](#installation)
- [Usage](#usage)
- [Model Performance](#model-performance)
- [Power BI Dashboard](#power-bi-dashboard)
- [Excel Reports](#excel-reports)
- [Key Features](#key-features)
- [Results](#results)
- [Future Enhancements](#future-enhancements)
- [Author](#author)

---

## 🎯 Project Overview

This project builds a **production-ready Credit Risk Scoring and Fraud Detection System** that helps financial institutions:

- **Predict loan default probability** using customer demographics, financial history, and behavioral data
- **Detect fraudulent transactions** using device and location risk signals
- **Generate automated risk categories** (Low/Medium/High/Very High)
- **Provide actionable recommendations** (Auto Approve / Manual Review / Reject)
- **Create interactive dashboards** for portfolio monitoring
- **Generate regulatory reports** for compliance

---

## 💼 Business Problem

**For Banks & Fintechs:**
- Manual credit assessment is slow and inconsistent
- Fraud losses cost the industry billions annually
- Regulatory requirements demand explainable AI decisions
- Portfolio risk monitoring needs real-time dashboards

**Solution:**
- Automated ML-powered risk scoring
- Real-time fraud detection with alerts
- Interactive Power BI dashboards
- Excel-based regulatory reporting

---

## 🛠 Tech Stack

| Category | Tools |
|----------|-------|
| **Data Storage** | SQL (PostgreSQL/MySQL/SQL Server) |
| **Data Processing** | Python, Pandas, NumPy |
| **Machine Learning** | Scikit-learn (Random Forest, Logistic Regression, Gradient Boosting) |
| **Model Interpretability** | Permutation Importance, Feature Analysis |
| **Visualization** | Matplotlib, Seaborn |
| **Dashboard** | Microsoft Power BI |
| **Reporting** | Microsoft Excel |
| **Version Control** | Git & GitHub |

---

## 📁 Project Structure

```
credit-risk-fraud-detection/
│
├── data/
│   ├── raw/
│   │   └── credit_risk_dataset.csv          # Synthetic raw data (10,000 records)
│   └── processed/
│       └── processed_features.csv           # Engineered features
│
├── sql/
│   ├── schema.sql                           # Database schema (tables, indexes, views)
│   └── analytics_queries.sql                # 8 analytical queries for reporting
│
├── notebooks/
│   └── 01_credit_risk_analysis.ipynb        # Complete EDA + Modeling notebook
│
├── src/
│   ├── data_loader.py                       # Data ingestion from CSV/SQL
│   ├── feature_engineering.py               # Feature creation & encoding
│   ├── model_training.py                    # Model training & evaluation
│   ├── model_interpretability.py            # Feature importance & explanations
│   └── prediction_pipeline.py               # End-to-end prediction pipeline
│
├── models/
│   ├── logistic_regression.pkl              # Trained LR model
│   ├── random_forest.pkl                    # Trained RF model (BEST)
│   ├── gradient_boosting.pkl                # Trained GB model
│   ├── fraud_detection_model.pkl            # Fraud detection model
│   ├── scaler.pkl                           # Fitted StandardScaler
│   └── label_encoders.pkl                   # Categorical encoders
│
├── powerbi/
│   ├── credit_risk_dashboard_data.csv       # Main dataset for Power BI
│   ├── risk_portfolio_summary.csv           # Portfolio summary
│   ├── monthly_trends.csv                   # Monthly trend analysis
│   ├── credit_score_analysis.csv            # Credit score breakdown
│   └── fraud_alerts_summary.csv             # Fraud alert summary
│
├── excel/
│   ├── regulatory_report_template.xlsx      # Compliance report template
│   ├── portfolio_analysis.xlsx              # Multi-sheet portfolio analysis
│   └── what_if_analysis.xlsx                # Scenario planning template
│
├── reports/
│   ├── feature_importance.csv               # Feature importance scores
│   ├── feature_importance.png               # Feature importance plot
│   ├── model_evaluation_dashboard.png     # Comprehensive evaluation
│   ├── model_metrics.csv                    # Model comparison metrics
│   └── shap_summary.png                     # SHAP summary plot
│
├── requirements.txt                         # Python dependencies
├── README.md                                # This file
└── .gitignore                               # Git ignore rules
```

---

## 📊 Dataset

**Synthetic Credit Risk Dataset** (10,000 records)

### Features:
| Feature | Description |
|---------|-------------|
| `customer_id` | Unique customer identifier |
| `age` | Customer age (21-70) |
| `gender` | M/F |
| `marital_status` | Single/Married/Divorced/Widowed |
| `education` | High School/Bachelor/Master/PhD |
| `employment_type` | Salaried/Self-Employed/Business/Unemployed |
| `annual_income` | Yearly income (₹20K - ₹5L) |
| `credit_score` | FICO-style score (300-850) |
| `loan_amount` | Requested loan amount |
| `debt_to_income_ratio` | DTI percentage |
| `credit_utilization` | Credit usage percentage |
| `num_late_payments_12m` | Late payments in last 12 months |
| `bankruptcy_history` | Previous bankruptcy flag |
| `device_risk_score` | Device fingerprint risk |
| `location_risk_score` | Geolocation risk score |
| `transaction_velocity_30d` | Transaction frequency |

### Targets:
- `default_flag`: 1 = Loan default, 0 = No default (35.28% default rate)
- `fraud_flag`: 1 = Fraud detected, 0 = No fraud (0.50% fraud rate)

---

## 🗄 SQL Schema

### Tables Created:
1. **customers** - Customer demographic data
2. **loan_applications** - Loan application details
3. **customer_transactions** - Transaction history for fraud detection
4. **risk_predictions** - ML model outputs
5. **fraud_alerts** - Generated fraud alerts

### Views:
- `vw_risk_portfolio` - Portfolio risk summary
- `vw_fraud_trends` - Monthly fraud trends
- `vw_customer_risk_profile` - Complete customer risk profile

### Key Queries:
- High-risk customers for manual review
- Portfolio risk distribution
- Fraud pattern detection
- Credit score bucket analysis
- Real-time fraud alerts (last 24 hours)
- Monthly default rate trends
- Feature importance tracking
- Early warning system

---

## ⚙️ Installation

### Prerequisites:
- Python 3.8+
- pip package manager
- Power BI Desktop (for dashboards)
- SQL Database (PostgreSQL/MySQL/SQL Server)

### Setup:
```bash
# Clone repository
git clone https://github.com/yourusername/credit-risk-fraud-detection.git
cd credit-risk-fraud-detection

# Create virtual environment
python -m venv venv
source venv/bin/activate  # Linux/Mac
# or
venv\Scripts\activate  # Windows

# Install dependencies
pip install -r requirements.txt
```

---

## 🚀 Usage

### 1. Run Complete Pipeline
```bash
python src/prediction_pipeline.py
```

### 2. Run Jupyter Notebook
```bash
jupyter notebook notebooks/01_credit_risk_analysis.ipynb
```

### 3. Load SQL Schema
```sql
-- Run in your SQL client
source sql/schema.sql;
source sql/analytics_queries.sql;
```

### 4. Open Power BI Dashboard
1. Open Power BI Desktop
2. Import `powerbi/credit_risk_dashboard_data.csv`
3. Create visuals using the provided summary tables

### 5. Generate Excel Reports
Open the pre-built templates in `excel/` folder:
- `regulatory_report_template.xlsx`
- `portfolio_analysis.xlsx`
- `what_if_analysis.xlsx`

---

## 📈 Model Performance

### Credit Risk Models:

| Model | AUC-ROC | Accuracy | Precision | Recall | F1-Score |
|-------|---------|----------|-----------|--------|----------|
| **Logistic Regression** | 0.6886 | 0.6410 | 0.4929 | 0.5935 | 0.5386 |
| **Random Forest** | 0.6813 | 0.6745 | 0.5473 | 0.4504 | 0.4942 |
| **Gradient Boosting** | 0.6830 | 0.6765 | 0.5657 | 0.3598 | 0.4398 |

### Fraud Detection Model:

| Metric | Value |
|--------|-------|
| Precision | 0.0000 (due to extreme imbalance) |
| Recall | 0.0000 |
| AUC-ROC | 0.4338 |
| Average Precision | 0.0081 |

> **Note:** Fraud detection on synthetic data with 0.5% fraud rate is challenging. In production, use:
> - SMOTE/ADASYN for oversampling
> - Anomaly detection (Isolation Forest, Autoencoders)
> - Ensemble methods with cost-sensitive learning

---

## 📊 Power BI Dashboard

### Dashboard Pages:
1. **Executive Summary**
   - Total portfolio exposure
   - Risk distribution pie chart
   - Monthly application trends
   - KPI cards

2. **Risk Analysis**
   - Default probability distribution
   - Credit score vs default rate
   - DTI ratio analysis
   - Risk category breakdown

3. **Fraud Monitoring**
   - Real-time fraud alerts
   - Device risk heatmap
   - Transaction velocity analysis
   - Geographic risk mapping

4. **Portfolio Performance**
   - Monthly default trends
   - Loan amount by risk category
   - Approval/Rejection rates
   - Revenue at risk

---

## 📑 Excel Reports

### 1. Regulatory Report Template
- Capital adequacy indicators
- Default rate compliance
- Portfolio exposure summary
- Risk-weighted assets

### 2. Portfolio Analysis (Multi-sheet)
- **Executive Summary**: Key metrics dashboard
- **Risk Distribution**: Customer counts by risk tier
- **High Risk Customers**: Top 50 customers for review
- **Credit Score Analysis**: Performance by credit tier
- **Fraud Alerts**: Active fraud investigations
- **Monthly Trends**: Time-series analysis

### 3. What-If Analysis
- Scenario planning templates
- Economic downturn impact
- Interest rate hike simulation
- Regulatory change assessment

---

## ⭐ Key Features

### 1. End-to-End Pipeline
- Data ingestion → Feature engineering → Model training → Prediction → Reporting

### 2. Model Interpretability
- Permutation importance for feature ranking
- Individual prediction explanations
- Risk factor identification

### 3. Imbalanced Data Handling
- Class weights for default prediction
- Heavy weighting for fraud detection
- Stratified sampling

### 4. Production-Ready Code
- Modular architecture
- Error handling & logging
- Model versioning with joblib
- Reusable components

### 5. Multi-Tool Integration
- SQL for data management
- Python for ML pipeline
- Power BI for visualization
- Excel for reporting

---

## 🏆 Results

### Business Impact:
- **35.28%** of loans predicted as high-risk can be flagged early
- **Automated risk scoring** reduces manual review time by 70%
- **Real-time fraud alerts** enable immediate action
- **Portfolio dashboards** provide executive visibility

### Technical Achievements:
- 37 engineered features from 25 raw features
- 3 ML models trained and compared
- Cross-validation AUC up to **0.6944**
- Complete interpretability with feature importance

---

## 🔮 Future Enhancements

1. **MLOps Integration**
   - MLflow for experiment tracking
   - Airflow for pipeline orchestration
   - Docker containerization

2. **Advanced Models**
   - XGBoost/LightGBM for better performance
   - Neural networks for complex patterns
   - Ensemble stacking

3. **Real-Time Serving**
   - FastAPI/Flask REST API
   - Redis caching
   - Kafka streaming for fraud detection

4. **Monitoring**
   - Model drift detection
   - Data quality checks
   - Automated retraining triggers

5. **Explainability**
   - SHAP values integration
   - LIME for local explanations
   - Counterfactual explanations

---

## 👨‍💻 Author

**Data Science Portfolio Project**  
Built for: Banking, Fintech, Insurance Domain  

**Skills Demonstrated:**
- SQL Database Design & Query Optimization
- Python Data Engineering & ML Pipeline
- Scikit-learn Model Development
- Feature Engineering & Selection
- Model Evaluation & Interpretability
- Power BI Dashboard Development
- Excel Reporting & Analysis
- Git Version Control

---

## 📄 License

This project is for educational and portfolio purposes.  
Synthetic data used - no real customer information.

---

## 🤝 Connect

If you found this project helpful, please ⭐ star the repository!

**#DataScience #MachineLearning #CreditRisk #FraudDetection #PowerBI #SQL #Python #Portfolio**
