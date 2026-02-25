/*
==========================================================
Nashville Housing Data Cleaning Project
Database: PortfolioProject
Table: dbo.NashvilleHousing
Platform: Microsoft SQL Server
Includes: Verification SELECT statements
==========================================================
*/

USE PortfolioProject;
GO

----------------------------------------------------------
-- View Raw Data
----------------------------------------------------------

SELECT *
FROM dbo.NashvilleHousing;
GO

----------------------------------------------------------
-- 1️. Standardize Sale Date Format
----------------------------------------------------------

-- Preview Conversion
SELECT SaleDate,
       CONVERT(DATE, SaleDate) AS ConvertedDate
FROM dbo.NashvilleHousing;
GO

-- Add New Date Column If Not Exists
IF COL_LENGTH('dbo.NashvilleHousing', 'SaleDateConverted') IS NULL
BEGIN
    ALTER TABLE dbo.NashvilleHousing
    ADD SaleDateConverted DATE;
END
GO

-- Update Converted Date
UPDATE dbo.NashvilleHousing
SET SaleDateConverted = CONVERT(DATE, SaleDate)
WHERE SaleDate IS NOT NULL;
GO

-- Verify
SELECT SaleDate, SaleDateConverted
FROM dbo.NashvilleHousing;
GO

----------------------------------------------------------
-- 2️. Populate Missing PropertyAddress
----------------------------------------------------------

-- Check NULL Addresses
SELECT *
FROM dbo.NashvilleHousing
WHERE PropertyAddress IS NULL
ORDER BY ParcelID;
GO

-- Update Missing Values
UPDATE a
SET a.PropertyAddress = b.PropertyAddress
FROM dbo.NashvilleHousing a
JOIN dbo.NashvilleHousing b
    ON a.ParcelID = b.ParcelID
    AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress IS NULL
AND b.PropertyAddress IS NOT NULL;
GO

-- Verify
SELECT *
FROM dbo.NashvilleHousing
WHERE PropertyAddress IS NULL;
GO

----------------------------------------------------------
-- 3️. Split PropertyAddress into Individual Columns
----------------------------------------------------------

-- Preview Split
SELECT PropertyAddress,
       LEFT(PropertyAddress, CHARINDEX(',', PropertyAddress) - 1) AS Address,
       LTRIM(RIGHT(PropertyAddress, LEN(PropertyAddress) - CHARINDEX(',', PropertyAddress))) AS City
FROM dbo.NashvilleHousing
WHERE PropertyAddress IS NOT NULL;
GO

-- Add Columns If Not Exist
IF COL_LENGTH('dbo.NashvilleHousing', 'PropertySplitAddress') IS NULL
BEGIN
    ALTER TABLE dbo.NashvilleHousing
    ADD PropertySplitAddress NVARCHAR(255),
        PropertySplitCity NVARCHAR(255);
END
GO

-- Update Split Columns
UPDATE dbo.NashvilleHousing
SET 
    PropertySplitAddress = LEFT(PropertyAddress, CHARINDEX(',', PropertyAddress) - 1),
    PropertySplitCity = LTRIM(RIGHT(PropertyAddress, LEN(PropertyAddress) - CHARINDEX(',', PropertyAddress)))
WHERE PropertyAddress IS NOT NULL
AND CHARINDEX(',', PropertyAddress) > 0;
GO

-- Verify
SELECT PropertyAddress, PropertySplitAddress, PropertySplitCity
FROM dbo.NashvilleHousing;
GO

----------------------------------------------------------
-- 4️. Split OwnerAddress
----------------------------------------------------------

-- Preview Split
SELECT OwnerAddress,
       PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3) AS OwnerAddressSplit,
       PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2) AS OwnerCitySplit,
       PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1) AS OwnerStateSplit
FROM dbo.NashvilleHousing
WHERE OwnerAddress IS NOT NULL;
GO

-- Add Columns If Not Exist
IF COL_LENGTH('dbo.NashvilleHousing', 'OwnerSplitAddress') IS NULL
BEGIN
    ALTER TABLE dbo.NashvilleHousing
    ADD OwnerSplitAddress NVARCHAR(255),
        OwnerSplitCity NVARCHAR(255),
        OwnerSplitState NVARCHAR(255);
END
GO

-- Update Columns
UPDATE dbo.NashvilleHousing
SET 
    OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3),
    OwnerSplitCity    = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2),
    OwnerSplitState   = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1)
WHERE OwnerAddress IS NOT NULL;
GO

-- Verify
SELECT OwnerAddress, OwnerSplitAddress, OwnerSplitCity, OwnerSplitState
FROM dbo.NashvilleHousing;
GO

----------------------------------------------------------
-- 5️. Clean SoldAsVacant Column
----------------------------------------------------------

-- Check Current Values
SELECT SoldAsVacant, COUNT(*) AS TotalCount
FROM dbo.NashvilleHousing
GROUP BY SoldAsVacant
ORDER BY TotalCount;
GO

-- Preview Conversion
SELECT SoldAsVacant,
       CASE 
           WHEN UPPER(LTRIM(RTRIM(SoldAsVacant))) = 'Y' THEN 'Yes'
           WHEN UPPER(LTRIM(RTRIM(SoldAsVacant))) = 'N' THEN 'No'
           ELSE SoldAsVacant
       END AS CleanedValue
FROM dbo.NashvilleHousing;
GO

-- Update Values
UPDATE dbo.NashvilleHousing
SET SoldAsVacant =
    CASE 
        WHEN UPPER(LTRIM(RTRIM(SoldAsVacant))) = 'Y' THEN 'Yes'
        WHEN UPPER(LTRIM(RTRIM(SoldAsVacant))) = 'N' THEN 'No'
        ELSE SoldAsVacant
    END
WHERE SoldAsVacant IS NOT NULL;
GO

-- Verify
SELECT SoldAsVacant, COUNT(*) AS TotalCount
FROM dbo.NashvilleHousing
GROUP BY SoldAsVacant;
GO

----------------------------------------------------------
-- 6️. Remove Duplicates
----------------------------------------------------------

-- Preview Duplicates
;WITH RowNumCTE AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY ParcelID,
                         PropertyAddress,
                         SalePrice,
                         SaleDateConverted,
                         LegalReference
            ORDER BY [UniqueID ]
        ) AS row_num
    FROM dbo.NashvilleHousing
)
SELECT *
FROM RowNumCTE
WHERE row_num > 1;
GO

-- Delete Duplicates
;WITH RowNumCTE AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY ParcelID,
                         PropertyAddress,
                         SalePrice,
                         SaleDateConverted,
                         LegalReference
            ORDER BY [UniqueID ]
        ) AS row_num
    FROM dbo.NashvilleHousing
)
DELETE FROM RowNumCTE
WHERE row_num > 1;
GO

----------------------------------------------------------
-- 7️. Final Cleaned Data View
----------------------------------------------------------

SELECT *
FROM dbo.NashvilleHousing;
GO

PRINT 'Nashville Housing Data Cleaning Completed Successfully';
GO