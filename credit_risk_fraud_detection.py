"""
Main Pipeline Script
====================
End-to-end execution of the Credit Risk & Fraud Detection pipeline.
Run this script to execute the complete workflow.

Usage:
    python main_pipeline.py
"""

import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), 'src'))

import pandas as pd
import numpy as np
import logging
from datetime import datetime

# Import custom modules
from data_loader import DataLoader
from feature_engineering import FeatureEngineer
from model_training import train_all_models
from model_interpretability import ModelExplainer

# Setup logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('pipeline.log'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)


def run_pipeline():
    """Execute complete ML pipeline."""

    logger.info("=" * 60)
    logger.info("CREDIT RISK & FRAUD DETECTION PIPELINE")
    logger.info("=" * 60)
    logger.info(f"Start Time: {datetime.now()}")

    # Step 1: Load Data
    logger.info("\n[STEP 1] Loading Data...")
    loader = DataLoader()
    df = loader.load_from_csv("data/raw/credit_risk_dataset.csv")
    logger.info(f"Loaded {len(df)} records with {len(df.columns)} columns")

    # Step 2: Feature Engineering
    logger.info("\n[STEP 2] Feature Engineering...")
    engineer = FeatureEngineer()
    X, y_default, y_fraud = engineer.prepare_features(df, fit=True)
    engineer.save_transformers("models/transformers.pkl")
    logger.info(f"Created {len(X.columns)} features")

    # Step 3: Train Models
    logger.info("\n[STEP 3] Training Models...")
    results = train_all_models(X, y_default, y_fraud)

    # Save models
    for name, result in results.items():
        if name == 'fraud_detection':
            result['model'].save("models/fraud_detection_model.pkl")
        else:
            result['model'].save(f"models/{name}.pkl")
        logger.info(f"Saved {name} model")

    # Step 4: Model Interpretability
    logger.info("\n[STEP 4] Model Interpretability...")
    best_model = results['random_forest']['model']
    explainer = ModelExplainer(best_model.model, X.columns.tolist())

    from sklearn.model_selection import train_test_split
    X_train, X_test, y_train, y_test = train_test_split(
        X, y_default, test_size=0.2, random_state=42, stratify=y_default
    )

    explainer.calculate_permutation_importance(X_test.iloc[:500], y_test.iloc[:500])
    explainer.plot_feature_importance(top_n=15, save_path="reports/feature_importance.png")
    logger.info("Generated feature importance plot")

    # Step 5: Generate Predictions
    logger.info("\n[STEP 5] Generating Predictions...")
    df['default_probability'] = best_model.predict(X)
    df['fraud_probability'] = results['fraud_detection']['model'].predict(X)

    df['risk_category'] = pd.cut(
        df['default_probability'],
        bins=[0, 0.3, 0.5, 0.7, 1.0],
        labels=['Low', 'Medium', 'High', 'Very High']
    )

    df['recommended_action'] = np.where(
        df['default_probability'] > 0.7, 'Reject',
        np.where(df['default_probability'] > 0.4, 'Manual Review', 'Auto Approve')
    )

    # Step 6: Export for Power BI
    logger.info("\n[STEP 6] Exporting for Power BI...")
    df.to_csv("powerbi/credit_risk_dashboard_data.csv", index=False)

    # Create summary tables
    risk_summary = df.groupby('risk_category').agg({
        'customer_id': 'count',
        'loan_amount': 'sum',
        'default_probability': 'mean'
    }).round(2)
    risk_summary.to_csv("powerbi/risk_portfolio_summary.csv")

    logger.info("Exported Power BI datasets")

    # Step 7: Generate Excel Report
    logger.info("\n[STEP 7] Generating Excel Report...")
    summary = pd.DataFrame({
        'Metric': ['Total Applications', 'Total Exposure', 'Predicted Defaults',
                   'High Risk Count', 'Fraud Alerts', 'Avg Credit Score'],
        'Value': [len(df), f"₹{df['loan_amount'].sum():,.0f}",
                  (df['default_probability'] > 0.5).sum(),
                  (df['risk_category'].isin(['High', 'Very High'])).sum(),
                  (df['fraud_probability'] > 0.5).sum(),
                  f"{df['credit_score'].mean():.0f}"]
    })
    summary.to_excel("excel/executive_summary.xlsx", index=False)
    logger.info("Generated Excel report")

    # Final Summary
    logger.info("\n" + "=" * 60)
    logger.info("PIPELINE COMPLETED SUCCESSFULLY!")
    logger.info("=" * 60)
    logger.info(f"End Time: {datetime.now()}")
    logger.info("\nOutputs Generated:")
    logger.info("  - Trained Models: models/")
    logger.info("  - Power BI Data: powerbi/")
    logger.info("  - Excel Reports: excel/")
    logger.info("  - Visualizations: reports/")
    logger.info("  - SQL Schema: sql/")

    return df


if __name__ == "__main__":
    try:
        result_df = run_pipeline()
        print("\n✅ Pipeline completed successfully!")
        print(f"   Processed {len(result_df)} records")
        print(f"   Check the output folders for results")
    except Exception as e:
        logger.error(f"Pipeline failed: {e}")
        print(f"\n❌ Pipeline failed: {e}")
        sys.exit(1)
