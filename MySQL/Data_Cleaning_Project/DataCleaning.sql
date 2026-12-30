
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

-- Setting the company names to be trimmed of any leading or trailing spaces.
SELECT TRIM(company)
FROM world_layoffs.layoffs_staging2;

UPDATE world_layoffs.layoffs_staging2
SET company = TRIM(company);

-- Standardizing the industry column
-- Changing any industry that has the word "Crypto" to be just "Crypto" instead of 
-- "Crypto Currency" or "Crypto Currency Exchange" or "Crypto Exchange" etc.
SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2;

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry LIKE 'Crypto%'; 

UPDATE world_layoffs.layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';


-- Location: Looks good
SELECT *
FROM world_layoffs.layoffs_staging2;

SELECT DISTINCT location
FROM world_layoffs.layoffs_staging2
ORDER BY 1;

-- Country:
SELECT *
FROM world_layoffs.layoffs_staging2;


-- Country:  There is a period at the end of united states, where it is 'United States.'  
-- We will remove the period at the end of United States.
SELECT DISTINCT country
FROM world_layoffs.layoffs_staging2
ORDER BY 1;

--  Trim didn't fix it at first, but we can use TRAILING to remove the period at the end of United States.
-- Update: Fixed
SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
FROM world_layoffs.layoffs_staging2
ORDER BY 1;

UPDATE world_layoffs.layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';


-- Let's fixed date where we are trying to time series analysis
-- At the moment the date is in text format, we will convert it to date format.
-- We do STRING TO DATE to convert the text to date format. (STR_TO_DATE Function)
-- Updated to date format, and changed the column type to DATE instead of TEXT.
-- update: Fixed

SELECT `date`, 
STR_TO_DATE(`date`, '%m/%d/%Y') 
FROM world_layoffs.layoffs_staging2;


UPDATE world_layoffs.layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

SELECT `date`
FROM world_layoffs.layoffs_staging2;

ALTER TABLE world_layoffs.layoffs_staging2
MODIFY COLUMN `date` DATE;

SELECT *
FROM world_layoffs.layoffs_staging2;


-- Do something with the NULL and blank values.  Populating the NULL/blank values
-- We realized that any rows that have both NULL/BLANK values for total_laid_off and percentage_laid_off, 
-- we will remove those rows from the table. That will be resolved later

-- Then we realized that any companies that have NULL/BLANK values for industry, we can populate those values 
-- with duplicates of those rows that have the same company name and location
-- To locate which companies we can populate with values, we will check for BLANKS/NULLS in the industry column 
-- Then convert those BLANKS to NULLS

-- We will join those two tables values where location and company are the same
-- Then we will only output those rows where at one  has a NULL value for industry and the other is NOT NULL
-- Lastly we date it based o those conditions

-- Only exception from the table is the companny: Bally's Interactive
-- It has no other duplicates of itself where it can fill in itself.

Select *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

UPDATE world_layoffs.layoffs_staging2
SET industry = NULL
WHERE industry = '';

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL 
OR industry = '';

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'Airbnb%';

SELECT *
FROM world_layoffs.layoffs_staging2 AS t2
JOIN world_layoffs.layoffs_staging2 AS t1
    ON t2.company = t1.company
    AND t1.location = t2.location
WHERE (t1.industry IS NULL)
AND t2.industry IS NOT NULL;

UPDATE world_layoffs.layoffs_staging2 AS t1
JOIN world_layoffs.layoffs_staging2 AS t2
    ON t2.company = t1.company
    AND t1.location = t2.location
SET t1.industry = t2.industry
WHERE (t1.industry IS NULL)
AND t2.industry IS NOT NULL;

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'Bally%';


-- Remove any columns/rows



Select *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;
