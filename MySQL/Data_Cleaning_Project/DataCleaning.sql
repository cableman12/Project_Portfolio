
-- Data  Cleaning SQL Project


SELECT *
FROM world_layoffs.layoffs;

-- DROP TABLE world_layoffs.staging;

-- Step 1. Remove ANY DUPLiCATES IN THE RECORD
-- STEP 2. STANDARDIZE THE DATA
-- STEP 3. Look into the NULL Values or BLANK Values and Clean them up  
-- Step 4. remove Any Columns (Propably do some staging or create a new table so nothing is affected into the main table)


CREATE TABLE world_layoffs.layoffs_staging
LIKE world_layoffs.layoffs;

INSERT world_layoffs.layoffs_staging
SELECT *
FROM world_layoffs.layoffs;


-- Step 1. Remove ANY DUPLiCATES IN THE RECORD
SELECT *
FROM world_layoffs.layoffs;

SELECT *
FROM world_layoffs.layoffs_staging;

SELECT *, 
ROW_NUMBER() OVER (
    PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`) AS row_num
FROM world_layoffs.layoffs_staging;

WITH duplicate_CTE AS(

    SELECT *,
    ROW_NUMBER() OVER (
    PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, 
    stage, country, funds_raised_millions) AS row_num
    FROM world_layoffs.layoffs_staging
)

SELECT *
FROM duplicate_CTE
WHERE row_num > 1;



SELECT *
FROM world_layoffs.layoffs_staging
WHERE company = 'Casper';



-- Not possible because MySQL does not allow DELETE from CTE directly. It is not updatedable:
-- The target table duplicate_CTE of the DELETE is not updatable
WITH duplicate_CTE AS(

    SELECT *,
    ROW_NUMBER() OVER (
    PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, 
    stage, country, funds_raised_millions) AS row_num
    FROM world_layoffs.layoffs_staging
)


DELETE 
FROM duplicate_CTE
WHERE row_num > 1;


--  Solution for deleting duplicates is to create a new table and 
--  insert the all the values from the old table. AS well as add a new row called row_num.
--  That new row_num will be used to identify the duplicates and delete them from the new table. 
--  After we insert we parition by all the columns and assign a row number to each record.
--  Then we will delete all the records that have a row number greater than 1.


CREATE TABLE `world_layoffs`.`layoffs_staging2`(

    `company` text,
    `location` text,
    `industry` text,
    `total_laid_off` int DEFAULT NULL,
    `percentage_laid_off` text,
    `date` text,
    `stage` text,
    `country` text,
    `funds_raised_millions` int DEFAULT NULL,
    `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



SELECT *
FROM world_layoffs.layoffs_staging2;

INSERT INTO world_layoffs.layoffs_staging2
SELECT *,
ROW_NUMBER() OVER (
    PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, 
    stage, country, funds_raised_millions) AS row_num
FROM world_layoffs.layoffs_staging;


SELECT *
FROM world_layoffs.layoffs_staging2
WHERE row_num > 1;



DELETE 
FROM world_layoffs.layoffs_staging2
WHERE row_num > 1;

SELECT *
FROM world_layoffs.layoffs_staging2;


-- Standardize the Data
-- Finding the issues within data and fixing it

SELECT *
FROM world_layoffs.layoffs_staging2;


SELECT TRIM(company)
FROM world_layoffs.layoffs_staging2;

UPDATE world_layoffs.layoffs_staging2
SET company = TRIM(company);