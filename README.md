Project Overview

This project demonstrates a complete data cleaning workflow using Microsoft SQL Server on the Nashville Housing dataset. The dataset contains property sale records, including sale dates, property and owner addresses, sale prices, and other related fields. The goal of the project is to transform messy, inconsistent data into a clean, structured, and analysis-ready format using SQL.

Key Features / Cleaning Steps

Standardize Date Format

Created a new column SaleDateConverted to store dates in a consistent format.

Original raw data is preserved to avoid accidental loss.

Populate Missing Property Addresses

Filled missing PropertyAddress values using self-joins based on ParcelID.

Ensures completeness without introducing errors.

Split Addresses into Structured Columns

PropertyAddress → PropertySplitAddress, PropertySplitCity

OwnerAddress → OwnerSplitAddress, OwnerSplitCity, OwnerSplitState

Transforms unstructured text into queryable columns for analysis.

Normalize Categorical Data

Converted SoldAsVacant values from 'Y'/'N' to 'Yes'/'No'.

Trimmed whitespace and handled inconsistent capitalization.

Remove Duplicate Records

Used a CTE (ROW_NUMBER()) to identify and delete duplicates based on key fields: ParcelID, PropertyAddress, SalePrice, SaleDateConverted, LegalReference.

Drop Unused Columns

Removed redundant or raw columns (OwnerAddress, PropertyAddress, TaxDistrict, SaleDate) to optimize table structure.

SQL Techniques Used

T-SQL (Microsoft SQL Server)

Common Table Expressions (CTEs) for duplicate handling

Window Functions (ROW_NUMBER())

String functions (SUBSTRING, PARSENAME, CHARINDEX) for address splitting

CASE statements for categorical data normalization

Data validation with SELECT statements for verification at each step

How to Use

Clone or download the repository.

Open NashvilleHousing_DataCleaning_With_Selects.sql in SQL Server Management Studio (SSMS).

Execute the script step by step or entirely.

Use the included SELECT queries to verify transformations and data integrity.

Project Benefits

Demonstrates real-world SQL data cleaning techniques.

Prepares datasets for analytics, reporting, or BI dashboards.

Strong portfolio project for Data Analyst, BI Developer, or Database roles.

Author

Kareeb Sadab – Undergraduate CSE student at CUET, passionate about SQL, data analytics, and blockchain.
