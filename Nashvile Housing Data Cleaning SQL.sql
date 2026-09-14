--Data Cleaning Portfolio 

--Standarisasi Format Tanggal
SELECT SaleDate 
FROM NashvileHousing

UPDATE NashvileHousing
SET SaleDate = CONVERT(Date, SaleDate)

ALTER TABLE NashvileHousing 
ADD SaleDateConverted Date

UPDATE NashvileHousing
SET SaleDateConverted = CONVERT(Date, SaleDate)


--- Populate Property Address -------------------------------------------------------------------------

--Query untuk memeriksa sebelum melakukan populate
SELECT a.UniqueID, a.ParcelID, a.PropertyAddress, b.UniqueId, b.ParcelID, b.PropertyAddress
FROM NashvileHousing AS a
JOIN NashvileHousing AS b
ON a.ParcelID = b.ParcelID 
AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress is null
ORDER BY a.ParcelID 

--Query untuk memperbarui tabel
UPDATE a
SET a.PropertyAddress = ISNULL(a.PropertyAddress, b.propertyAddress) 
FROM NashvileHousing AS a 
JOIN NashvileHousing AS b 
ON a.ParcelID = b.ParcelID 
AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress is null

--- Memisahkan alamat berdasarkan kode, kota, dan state
UPDATE NashvileHousing
SET PropertyAddress = TRIM(
    REPLACE(
        REPLACE(
            REPLACE(
                REPLACE(
                    REPLACE(PropertyAddress, CHAR(13), ' '),
                    CHAR(10), ' '
                ), 
                CHAR(9), ' '
            ), 
            '  ', ' '
        ), 
        '  ', ' '
    )
);

--Query Untuk Memeriksa
SELECT PropertyAddress, SUBSTRING(PropertyAddress, 1, 
CHARINDEX(' ', PropertyAddress) - 1) as CodePropertyAddress,
CASE 
WHEN CHARINDEX(',', PropertyAddress) - CHARINDEX(' ', PropertyAddress) - 1 > 0
THEN TRIM(SUBSTRING(PropertyAddress,
CHARINDEX(' ', PropertyAddress) +  1, 
CHARINDEX(',', PropertyAddress) -  CHARINDEX(' ', PropertyAddress) - 1))
ELSE 'Wrong Format'
END AS CityPropertyAddress, 
TRIM(SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress) - CHARINDEX(',', PropertyAddress) + 1))
FROM NashvileHousing

ALTER TABLE NashvileHousing
DROP COLUMN PropertyCode,PropertyStreet, PropertyCity

ALTER TABLE NashvileHousing
ADD PropertyAddressSplit VARCHAR(255),
    PropertyCity VARCHAR(255);

--Query Untuk Update
UPDATE NashvileHousing
SET PropertyAddressSplit = CASE 
WHEN CHARINDEX(',', PropertyAddress) - CHARINDEX(' ', PropertyAddress) - 1 > 0
THEN TRIM(SUBSTRING(PropertyAddress,1 , 
CHARINDEX(',', PropertyAddress) -  CHARINDEX(' ', PropertyAddress) - 1))
ELSE 'Wrong Format'
END, 
PropertyCity = TRIM(SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress) - CHARINDEX(',', PropertyAddress) + 1))

SELECT OwnerAddress FROM NashvileHousing

--Query untuk memisahkan Owner Address
--Query untuk memeriksa 
SELECT OwnerAddress, PARSENAME(REPLACE(OwnerAddress, ',','.'), 3) AS OwnerAddressSplit, 
PARSENAME(REPLACE(OwnerAddress,',', '.'), 2) AS OwnerCity,
PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1) As OwnerState
FROM NashvileHousing

ALTER TABLE NashvileHousing 
ADD OwnerAddressSplit VARCHAR(255),
    OwnerCity VARCHAR(255),
    OwnerState VARCHAR(255);

--Update Tabel Isi dengan kolom baru OwnerAddress yang sudah displit
UPDATE NashvileHousing
SET OwnerAddressSplit = PARSENAME(REPLACE(OwnerAddress, ',','.'), 3), 
OwnerCity = PARSENAME(REPLACE(OwnerAddress,',', '.'), 2), 
OwnerState = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1)

--Mengisi Kolom Owner Address yang null
SELECT UniqueID, ParcelID, PropertyAddress, OwnerAddress, PropertyCity, OwnerAddressSplit, OwnerCity, OwnerState
FROM NashvileHousing

SELECT a.UniqueID, a.PropertyCity, b.OwnerCity, b.OwnerState
FROM NashvileHousing AS a
JOIN NashvileHousing AS b
ON a.PropertyCity = b.PropertyCity
AND a.UniqueID = b.UniqueID
WHERE b.OwnerCity is null
ORDER BY UniqueID

--Update dengan mengisi is null untuk owner city 
UPDATE a
SET a.OwnerCity = (b.OwnerCity, TRIM(a.PropertyCity)) 
FROM NashvileHousing AS a 
JOIN NashvileHousing AS b 
ON a.ParcelID = b.ParcelID
	AND a.UniqueID <> b.UniqueID

UPDATE NashvileHousing 
SET OwnerCity = TRIM(PropertyCity)

--Mengisi owner address yang sebelumnya null 
--[PERIKSA]
SELECT a.UniqueID, a.PropertyAddressSplit, b.OwnerAddressSplit
FROM NashvileHousing AS a
JOIN NashvileHousing AS b
ON a.PropertyAddressSplit = b.PropertyAddressSplit
AND a.UniqueID = b.UniqueID
WHERE a.UniqueID = 6
ORDER BY a.UniqueID

--[UPDATE]
UPDATE a 
SET OwnerAddressSplit = ISNULL(b.OwnerAddressSplit, a.PropertyAddressSplit)
FROM NashvileHousing AS a
JOIN NashvileHousing AS b
ON a.PropertyAddressSplit = b.PropertyAddressSplit
AND a.UniqueID = b.UniqueID
WHERE b.OwnerAddressSplit is null

--[PERIKSA] 
SELECT a.UniqueID, a.OwnerState, b.OwnerCity, b.OwnerState
FROM NashvileHousing AS a
JOIN NashvileHousing AS b
ON a.ParcelID = b.ParcelID
AND a.UniqueID <> b.UniqueID
ORDER BY UniqueID

WITH TabelAcuanVLOOKUP AS (
    SELECT PropertyCity, OwnerState, OwnerCity
    FROM NashvileHousing
    WHERE PropertyCity IS NOT NULL 
      AND OwnerState IS NOT NULL
    GROUP BY PropertyCity, OwnerState, OwnerCity
)
SELECT a.OwnerCity, a.OwnerState, b.OwnerState, isnull(a.OwnerState, b.OwnerState)
FROM NashvileHousing AS a
LEFT JOIN TabelAcuanVLOOKUP AS b
ON a.OwnerCity = b.OwnerCity 
WHERE a.OwnerState is null


SELECT * FROM NashvileHousing

-- Menghapus data duplicate 
WITH RowNumCTE AS(
Select *,
	ROW_NUMBER() OVER (
	PARTITION BY ParcelID,
				 PropertyAddress,
				 SalePrice,
				 SaleDate,
				 LegalReference
				 ORDER BY
					UniqueID
					) row_num

From NashvileHousing
--order by ParcelID
)
Select *
From RowNumCTE
Where row_num > 1
Order by PropertyAddress