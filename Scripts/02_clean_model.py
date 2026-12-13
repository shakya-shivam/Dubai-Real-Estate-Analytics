"""
Dubai Real Estate ETL Pipeline
Cleans raw DLD transaction records (2018+) and transforms them into
normalized Star Schema CSV tables ready for PostgreSQL ingestion.
"""

import os
import pandas as pd
import numpy as np

# 1. Path Setup (Resolves the project root dynamically regardless of execution directory)
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW_PATH = os.path.join(BASE_DIR, "Data", "Raw", "Transactions.csv")
OUT_DIR = os.path.join(BASE_DIR, "Data", "Processed")
os.makedirs(OUT_DIR, exist_ok=True)

# Load only relevant analytical columns (excluding Arabic text and rental fields)
USE_COLS = [
    "transaction_id", "instance_date", "trans_group_en", "procedure_name_en",
    "reg_type_en", "property_type_en", "property_sub_type_en", "property_usage_en",
    "rooms_en", "has_parking", "area_id", "area_name_en", "project_number",
    "project_name_en", "master_project_en", "nearest_metro_en", "nearest_mall_en",
    "nearest_landmark_en", "procedure_area", "actual_worth", "meter_sale_price",
    "no_of_parties_role_1", "no_of_parties_role_2", "no_of_parties_role_3"
]

print("1/4: Loading raw data...")
df = pd.read_csv(RAW_PATH, usecols=USE_COLS, low_memory=False)

# 2. Date Parsing and Filtering (2018 onwards)
df["instance_date"] = pd.to_datetime(df["instance_date"], dayfirst=True, errors="coerce")
df = df[df["instance_date"].dt.year >= 2018].copy()

# 3. Data Cleaning & Deduplication
print("2/4: Cleaning nulls and invalid numbers...")
df = df.drop_duplicates(subset=["transaction_id"])
df = df.dropna(subset=["actual_worth", "procedure_area", "area_id"])
df = df[(df["actual_worth"] > 0) & (df["procedure_area"] > 0)].copy()

# Impute missing IDs and categorical values to preserve SQL JOIN integrity
df["area_id"] = df["area_id"].astype(int)
df["project_number"] = pd.to_numeric(df["project_number"], errors="coerce").fillna(-1).astype(int)
df["has_parking"] = df["has_parking"].fillna(0).astype(int)

for col in ["no_of_parties_role_1", "no_of_parties_role_2", "no_of_parties_role_3"]:
    df[col] = df[col].fillna(0).astype(int)

fill_unknown = [
    "property_sub_type_en", "property_usage_en", "rooms_en",
    "nearest_metro_en", "nearest_mall_en", "nearest_landmark_en",
    "area_name_en", "property_type_en", "trans_group_en", "procedure_name_en",
    "reg_type_en"
]
for col in fill_unknown:
    df[col] = df[col].fillna("Not Specified").astype(str).str.strip()

df["project_name_en"] = df["project_name_en"].fillna("Standalone / No Project").astype(str).str.strip()
df["master_project_en"] = df["master_project_en"].fillna("Standalone / No Master Project").astype(str).str.strip()

# 4. Star Schema Modeling (Dimension & Fact Tables)
print("3/4: Building Star Schema tables...")

# --- dim_date ---
unique_dates = pd.Series(df["instance_date"].dt.normalize().unique()).sort_values()
dim_date = pd.DataFrame({
    "date_key": unique_dates.dt.strftime("%Y%m%d").astype(int),
    "full_date": unique_dates.dt.date,
    "year": unique_dates.dt.year,
    "quarter": unique_dates.dt.quarter,
    "month_num": unique_dates.dt.month,
    "month_name": unique_dates.dt.strftime("%b"),
    "year_month": unique_dates.dt.strftime("%Y-%m")
})
df["date_key"] = df["instance_date"].dt.strftime("%Y%m%d").astype(int)

# --- dim_area ---
dim_area = df[["area_id", "area_name_en"]].drop_duplicates(subset=["area_id"]).sort_values("area_id")

# --- dim_project ---
dim_project = df[["project_number", "project_name_en", "master_project_en"]].drop_duplicates(subset=["project_number"]).sort_values("project_number")

# --- dim_property (with Surrogate Key) ---
prop_cols = ["property_type_en", "property_sub_type_en", "property_usage_en", "rooms_en", "has_parking"]
dim_property = df[prop_cols].drop_duplicates().reset_index(drop=True)
dim_property.insert(0, "property_key", dim_property.index + 1)
df = df.merge(dim_property, on=prop_cols, how="left")

# --- dim_trans_type (with Surrogate Key) ---
trans_cols = ["trans_group_en", "procedure_name_en", "reg_type_en"]
dim_trans_type = df[trans_cols].drop_duplicates().reset_index(drop=True)
dim_trans_type.insert(0, "trans_type_key", dim_trans_type.index + 1)
df = df.merge(dim_trans_type, on=trans_cols, how="left")

# --- fact_transactions ---
fact_cols = [
    "transaction_id", "date_key", "area_id", "project_number",
    "property_key", "trans_type_key", "nearest_metro_en",
    "nearest_mall_en", "nearest_landmark_en", "procedure_area",
    "actual_worth", "meter_sale_price", "no_of_parties_role_1",
    "no_of_parties_role_2", "no_of_parties_role_3"
]
fact_transactions = df[fact_cols].copy()

# 5. Export Processed Star Schema Tables to CSV
print("4/4: Saving tables to data/processed/...")
tables = {
    "dim_date": dim_date,
    "dim_area": dim_area,
    "dim_project": dim_project,
    "dim_property": dim_property,
    "dim_trans_type": dim_trans_type,
    "fact_transactions": fact_transactions
}

for name, table in tables.items():
    path = os.path.join(OUT_DIR, f"{name}.csv")
    table.to_csv(path, index=False)
    print(f"   Saved {name:<20} -> {len(table):,} rows")

print("\nDone! Data is ready for PostgreSQL.")