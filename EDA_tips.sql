USE tips_analysis;


-- 1. Dataset dimensions (row count).
SELECT COUNT(*) AS total_records
FROM tips_dataset;

-- 2. Preview records.
SELECT *
FROM tips_dataset
ORDER BY tip_id
LIMIT 10;

-- 3. Column types and table structure.
DESCRIBE tips_dataset;

-- 4. Summary statistics for numeric columns.
SELECT
    COUNT(*) AS record_count,
    ROUND(AVG(total_bill), 2) AS mean_total_bill,
    ROUND(STDDEV_POP(total_bill), 2) AS std_total_bill,
    MIN(total_bill) AS min_total_bill,
    MAX(total_bill) AS max_total_bill,
    ROUND(AVG(tip), 2) AS mean_tip,
    ROUND(STDDEV_POP(tip), 2) AS std_tip,
    MIN(tip) AS min_tip,
    MAX(tip) AS max_tip,
    ROUND(AVG(size), 2) AS mean_party_size,
    MIN(size) AS min_party_size,
    MAX(size) AS max_party_size
FROM tips_dataset;

-- 5. Missing values (should all be zero for the imported dataset).
SELECT
    SUM(total_bill IS NULL) AS missing_total_bill,
    SUM(tip IS NULL) AS missing_tip,
    SUM(sex IS NULL) AS missing_sex,
    SUM(smoker IS NULL) AS missing_smoker,
    SUM(day IS NULL) AS missing_day,
    SUM(time IS NULL) AS missing_time,
    SUM(size IS NULL) AS missing_size
FROM tips_dataset;

-- 6. Exact duplicate rows, excluding the generated tip_id.
SELECT
    total_bill, tip, sex, smoker, day, time, size,
    COUNT(*) AS duplicate_count
FROM tips_dataset
GROUP BY total_bill, tip, sex, smoker, day, time, size
HAVING COUNT(*) > 1;

-- 7. Number of duplicate rows beyond the first copy in each group.
SELECT SUM(duplicate_count - 1) AS duplicate_rows_beyond_first
FROM (
    SELECT COUNT(*) AS duplicate_count
    FROM tips_dataset
    GROUP BY total_bill, tip, sex, smoker, day, time, size
    HAVING COUNT(*) > 1
) AS duplicate_groups;

-- What is the average tip amount across different days and times?

SELECT
    day,
    time,
    COUNT(*) AS transaction_count,
    ROUND(AVG(tip), 2) AS average_tip
FROM tips_dataset
GROUP BY day, time
ORDER BY FIELD(day, 'Thur', 'Fri', 'Sat', 'Sun'),
         FIELD(time, 'Lunch', 'Dinner');
         
-- Do male and female customers tip differently?
SELECT
    sex,
    COUNT(*) AS transaction_count,
    ROUND(AVG(tip), 2) AS average_tip,
    ROUND(MIN(tip), 2) AS minimum_tip,
    ROUND(MAX(tip), 2) AS maximum_tip,
    ROUND(STDDEV_POP(tip), 2) AS tip_std_dev
FROM tips_dataset
GROUP BY sex
ORDER BY sex;

-- Median tip by sex (MySQL 8.0+).
WITH ranked_tips AS (
    SELECT
        sex,
        tip,
        ROW_NUMBER() OVER (PARTITION BY sex ORDER BY tip) AS rn,
        COUNT(*) OVER (PARTITION BY sex) AS cnt
    FROM tips_dataset
)
SELECT
    sex,
    ROUND(AVG(tip), 2) AS median_tip
FROM ranked_tips
WHERE rn IN (FLOOR((cnt + 1) / 2), FLOOR((cnt + 2) / 2))
GROUP BY sex;

-- How does total bill relate to tip amount? Is there a linear trend?

-- Correlation coefficient: closer to +1 means stronger positive
-- linear association; closer to -1 means stronger negative association.
SELECT
    ROUND(
        (AVG(total_bill * tip) - AVG(total_bill) * AVG(tip)) /
        (STDDEV_POP(total_bill) * STDDEV_POP(tip)),
        3
    ) AS pearson_correlation
FROM tips;

-- Scatter-plot source data. Export this result if you want to
-- recreate the scatter/regression chart outside Workbench.
SELECT total_bill, tip, time, sex
FROM tips
ORDER BY total_bill;

-- Does party size influence tip percentage?
-- Tip percentage = tip / total_bill * 100
SELECT
    size AS party_size,
    COUNT(*) AS transaction_count,
    ROUND(AVG((tip / total_bill) * 100), 2) AS average_tip_percentage,
    ROUND(MIN((tip / total_bill) * 100), 2) AS minimum_tip_percentage,
    ROUND(MAX((tip / total_bill) * 100), 2) AS maximum_tip_percentage
FROM tips
GROUP BY size
ORDER BY size;

-- Distribution-level detail by party size.
SELECT
    size AS party_size,
    ROUND(AVG((tip / total_bill) * 100), 2) AS average_tip_percentage,
    ROUND(STDDEV_POP((tip / total_bill) * 100), 2) AS std_dev_tip_percentage
FROM tips
GROUP BY size
ORDER BY size;
-- Which day of the week has the highest average total bill?
SELECT
    day,
    COUNT(*) AS transaction_count,
    ROUND(AVG(total_bill), 2) AS average_total_bill,
    ROUND(MIN(total_bill), 2) AS minimum_total_bill,
    ROUND(MAX(total_bill), 2) AS maximum_total_bill
FROM tips
GROUP BY day
ORDER BY average_total_bill DESC;

-- Are tips affected by smoker vs non-smoker status?

SELECT
    smoker,
    COUNT(*) AS transaction_count,
    ROUND(AVG(tip), 2) AS average_tip,
    ROUND(AVG((tip / total_bill) * 100), 2) AS average_tip_percentage,
    ROUND(STDDEV_POP(tip), 2) AS tip_std_dev
FROM tips
GROUP BY smoker
ORDER BY smoker;

-- Visualize distributions of total bills and tips.
-- SQL returns histogram bins and counts; use Workbench's result
-- grid/chart or export results for plotting.

-- Total bill histogram, bin width = $5.
SELECT
    FLOOR(total_bill / 5) * 5 AS bill_bin_start,
    CONCAT('$', FLOOR(total_bill / 5) * 5, ' to $',
           FLOOR(total_bill / 5) * 5 + 5) AS bill_range,
    COUNT(*) AS frequency
FROM tips
GROUP BY FLOOR(total_bill / 5)
ORDER BY bill_bin_start;

-- Tip histogram, bin width = $1.
SELECT
    FLOOR(tip) AS tip_bin_start,
    CONCAT('$', FLOOR(tip), ' to $', FLOOR(tip) + 1) AS tip_range,
    COUNT(*) AS frequency
FROM tips
GROUP BY FLOOR(tip)
ORDER BY tip_bin_start;

-- PART 11: CORRELATION MATRIX AND ADDITIONAL EXPLORATION

SELECT
    ROUND((AVG(total_bill * tip) - AVG(total_bill) * AVG(tip)) /
          (STDDEV_POP(total_bill) * STDDEV_POP(tip)), 3) AS corr_bill_tip,
    ROUND((AVG(total_bill * size) - AVG(total_bill) * AVG(size)) /
          (STDDEV_POP(total_bill) * STDDEV_POP(size)), 3) AS corr_bill_party_size,
    ROUND((AVG(tip * size) - AVG(tip) * AVG(size)) /
          (STDDEV_POP(tip) * STDDEV_POP(size)), 3) AS corr_tip_party_size,
    ROUND((AVG(total_bill * (tip / total_bill * 100)) -
           AVG(total_bill) * AVG(tip / total_bill * 100)) /
          (STDDEV_POP(total_bill) * STDDEV_POP(tip / total_bill * 100)), 3)
          AS corr_bill_tip_percentage,
    ROUND((AVG(size * (tip / total_bill * 100)) -
           AVG(size) * AVG(tip / total_bill * 100)) /
          (STDDEV_POP(size) * STDDEV_POP(tip / total_bill * 100)), 3)
          AS corr_party_size_tip_percentage
FROM tips;

-- Day/time transaction counts.
SELECT day, time, COUNT(*) AS transaction_count
FROM tips
GROUP BY day, time
ORDER BY FIELD(day, 'Thur', 'Fri', 'Sat', 'Sun'),
         FIELD(time, 'Lunch', 'Dinner');

-- Tip percentage distribution summary.
SELECT
    ROUND(AVG(tip / total_bill * 100), 2) AS mean_tip_percentage,
    ROUND(MIN(tip / total_bill * 100), 2) AS min_tip_percentage,
    ROUND(MAX(tip / total_bill * 100), 2) AS max_tip_percentage,
    ROUND(STDDEV_POP(tip / total_bill * 100), 2) AS std_tip_percentage
FROM tips;

-- PART 12: OUTLIER DETECTION USING IQR (MySQL 8.0+)
-- Flags observations outside Q1 - 1.5*IQR or Q3 + 1.5*IQR.

WITH ordered_bills AS (
    SELECT
        total_bill,
        PERCENT_RANK() OVER (ORDER BY total_bill) AS percentile_rank
    FROM tips
),
quartiles AS (
    SELECT
        MIN(CASE WHEN percentile_rank >= 0.25 THEN total_bill END) AS q1,
        MIN(CASE WHEN percentile_rank >= 0.75 THEN total_bill END) AS q3
    FROM ordered_bills
)
SELECT
    t.*,
    q.q1,
    q.q3,
    (q.q3 - q.q1) AS iqr,
    (q.q1 - 1.5 * (q.q3 - q.q1)) AS lower_fence,
    (q.q3 + 1.5 * (q.q3 - q.q1)) AS upper_fence,
    CASE
        WHEN t.total_bill < q.q1 - 1.5 * (q.q3 - q.q1)
          OR t.total_bill > q.q3 + 1.5 * (q.q3 - q.q1)
        THEN 'Potential outlier'
        ELSE 'Within fences'
    END AS outlier_status
FROM tips t
CROSS JOIN quartiles q
ORDER BY t.total_bill DESC;

-- Tip outlier detection using IQR.
WITH ordered_tips AS (
    SELECT
        tip,
        PERCENT_RANK() OVER (ORDER BY tip) AS percentile_rank
    FROM tips
),
quartiles AS (
    SELECT
        MIN(CASE WHEN percentile_rank >= 0.25 THEN tip END) AS q1,
        MIN(CASE WHEN percentile_rank >= 0.75 THEN tip END) AS q3
    FROM ordered_tips
)
SELECT
    t.*,
    CASE
        WHEN t.tip < q.q1 - 1.5 * (q.q3 - q.q1)
          OR t.tip > q.q3 + 1.5 * (q.q3 - q.q1)
        THEN 'Potential outlier'
        ELSE 'Within fences'
    END AS outlier_status
FROM tips t
CROSS JOIN quartiles q
ORDER BY t.tip DESC;


SELECT
    COUNT(*) AS total_transactions,
    ROUND(AVG(total_bill), 2) AS average_total_bill,
    ROUND(AVG(tip), 2) AS average_tip,
    ROUND(AVG(tip / total_bill * 100), 2) AS average_tip_percentage,
    ROUND((AVG(total_bill * tip) - AVG(total_bill) * AVG(tip)) /
          (STDDEV_POP(total_bill) * STDDEV_POP(tip)), 3) AS bill_tip_correlation,
    (SELECT day
     FROM tips
     GROUP BY day
     ORDER BY AVG(total_bill) DESC
     LIMIT 1) AS day_with_highest_average_bill,
    (SELECT CONCAT(day, ' - ', time)
     FROM tips
     GROUP BY day, time
     ORDER BY AVG(tip) DESC
     LIMIT 1) AS day_time_with_highest_average_tip
FROM tips;
