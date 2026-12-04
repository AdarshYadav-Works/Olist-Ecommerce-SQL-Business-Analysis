USE Olist_Ecommerce;
GO

-- Preview review records
SELECT TOP 10 *
FROM dbo.reviews;

-- Validate review records and scores
SELECT
    COUNT(*) AS Total_Reviews,
    COUNT(DISTINCT review_id) AS Unique_Review_IDs,
    COUNT(DISTINCT order_id) AS Unique_Orders,
    CAST(AVG(CAST(review_score AS DECIMAL(10,2)))
        AS DECIMAL(10,2)) AS Average_Rating,
    MIN(review_score) AS Minimum_Rating,
    MAX(review_score) AS Maximum_Rating
FROM dbo.reviews;

-- Analyze review score distribution
SELECT
    review_score,
    COUNT(*) AS Review_Count,
    CAST(COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM dbo.reviews)
        AS DECIMAL(10,2)) AS Percentage
FROM dbo.reviews
GROUP BY review_score
ORDER BY review_score DESC;

-- Check missing customer feedback
SELECT
    COUNT(*) - COUNT(review_comment_title) AS Missing_Titles,
    COUNT(*) - COUNT(review_comment_message) AS Missing_Comments
FROM dbo.reviews;