CREATE DATABASE IF NOT EXISTS tips_analysis;
USE tips_analysis;
DROP TABLE IF EXISTS tips;

USE tips_analysis;

SELECT COUNT(*) FROM tips_dataset;
SELECT * FROM tips_dataset LIMIT 10;

-- 1. All records where the day is Sunday and the customer is a smoker.
SELECT *
FROM tips_dataset
WHERE day = 'Sun' AND smoker = 'Yes';

-- 2. Tip greater than 5 and total bill less than 25.
SELECT *
FROM tips
WHERE tip > 5 AND total_bill < 25;

-- 3. Female customers who visited during Dinner.
SELECT *
FROM tips
WHERE sex = 'Female' AND time = 'Dinner';

-- 4. Group size >= 4 and day = Saturday.
SELECT *
FROM tips
WHERE size >= 4 AND day = 'Sat';

-- 5. Top 10 highest total bills.
SELECT *
FROM tips
ORDER BY total_bill DESC
LIMIT 10;

-- 6. Five lowest tips given on Fridays.
SELECT *
FROM tips
WHERE day = 'Fri'
ORDER BY tip ASC
LIMIT 5;

-- 7. Tip between 3 and 6 (inclusive) and customer is not a smoker.
SELECT *
FROM tips
WHERE tip BETWEEN 3 AND 6
  AND smoker = 'No';

-- 8a. First 10 rows.
SELECT *
FROM tips
ORDER BY tip_id
LIMIT 10;

-- 8b. Next 10 rows (rows 11-20).
SELECT *
FROM tips
ORDER BY tip_id
LIMIT 10 OFFSET 10;

-- 9. Total bill > 40, ordered by tip descending, top 5.
SELECT *
FROM tips
WHERE total_bill > 40
ORDER BY tip DESC
LIMIT 5;

-- 10. Lunch records where tip is greater than 20% of total bill.
SELECT *
FROM tips
WHERE time = 'Lunch'
  AND tip > (total_bill * 0.20);



-- 11. Total number of records.
SELECT COUNT(*) AS total_records
FROM tips;

-- 12. Sum of all tips.
SELECT SUM(tip) AS total_tips
FROM tips;
