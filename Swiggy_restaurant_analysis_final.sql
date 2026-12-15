create database Swiggy_restaurant_analysis;
USE Swiggy_restaurant_analysis;
SELECT * FROM cuisine_data LIMIT 5;


/* ============================================================
   OBJECTIVE:
   Analyze restaurant ratings, customer engagement, cuisines,
   pricing, offers, and location-based performance.

   TABLES:
   1. dataset      - Main cleaned restaurant dataset
   2. cuisine_data - Exploded dataset with individual cuisines
 ============================================================*/
SELECT *
FROM dataset
LIMIT 5;

/* ============================================================
   SECTION 1: RESTAURANT PERFORMANCE & CUSTOMER ENGAGEMENT
   ============================================================ */

-- Q1. Which restaurants have the highest ratings with meaningful customer engagement?

SELECT
    restaurant_name,
    location,
    rating,
    number_of_ratings
FROM dataset
WHERE rating >= 4.5
  AND number_of_ratings >= 1000
ORDER BY rating DESC, number_of_ratings DESC;

-- Q2. Which restaurants have high ratings but relatively affordable prices?

SELECT
    restaurant_name,
    location,
    rating,
    average_price_for_two
FROM dataset
WHERE rating >= 4.5
  AND average_price_for_two <= 200
ORDER BY rating DESC, average_price_for_two ASC;

-- Q3. Which restaurants have high customer engagement but below-average ratings?

SELECT
    restaurant_name,
    location,
    number_of_ratings,
    rating
FROM dataset
WHERE number_of_ratings >= 1000
  AND rating < (
      SELECT AVG(rating)
      FROM dataset
  )
ORDER BY number_of_ratings DESC, rating ASC;

/* ============================================================
   SECTION 2: CUISINE & LOCATION ANALYSIS
   ============================================================ */

--  Q4. Which are the top 5 highest-rated individual cuisines with at least 100 rated restaurant records?

SELECT
    cuisine,
    ROUND(AVG(rating), 2) AS avg_rating,
    COUNT(rating) AS rated_restaurant_count
FROM cuisine_data
WHERE rating IS NOT NULL
GROUP BY cuisine
HAVING COUNT(rating) >= 100
ORDER BY avg_rating DESC, rated_restaurant_count DESC
LIMIT 5;

-- Q5. Which top 5 locations have strong ratings and a large restaurant presence?

WITH location_stats AS (
    SELECT
        location,
        COUNT(*) AS total_restaurants,
        COUNT(rating) AS rated_restaurants,
        AVG(rating) AS avg_rating
    FROM dataset
    GROUP BY location
)

SELECT
    location,
    total_restaurants,
    rated_restaurants,
    ROUND(avg_rating, 2) AS avg_rating
FROM location_stats
WHERE avg_rating >= 4.0
  AND total_restaurants >= 1000
ORDER BY avg_rating DESC, rated_restaurants DESC
LIMIT 5;

-- Q6. How do average restaurant ratings vary across price categories in different locations?

SELECT
    location,
    price_category,
    ROUND(AVG(rating), 2) AS avg_rating,
    COUNT(rating) AS rated_restaurant_count
FROM dataset
WHERE rating IS NOT NULL
GROUP BY location, price_category
HAVING COUNT(rating) > 100
ORDER BY location, avg_rating DESC;

-- Q12. Which cuisines have high ratings but relatively limited restaurant presence?

SELECT
    `Cuisine`,
    ROUND(AVG(`Rating`), 2) AS avg_rating,
    COUNT(*) AS restaurant_count
FROM cuisine_data
GROUP BY `Cuisine`
HAVING AVG(`Rating`) >= 4.2
   AND COUNT(`Rating`) >= 100
   AND COUNT(*) <= 500
ORDER BY avg_rating DESC, restaurant_count ASC;

-- Q7. Which cuisines have high ratings but limited availability?

SELECT
    cuisine,
    ROUND(AVG(rating), 2) AS avg_rating,
    COUNT(*) AS restaurant_count,
    COUNT(rating) AS rated_restaurant_count
FROM cuisine_data
GROUP BY cuisine
HAVING AVG(rating) >= 4.2
   AND COUNT(rating) >= 100
   AND COUNT(*) <= 500
ORDER BY avg_rating DESC, restaurant_count ASC;

-- Q8. Which cuisine pairs are most commonly offered together?

SELECT
    c1.`Cuisine` AS cuisine_1,
    c2.`Cuisine` AS cuisine_2,
    COUNT(DISTINCT c1.restaurant_id) AS restaurant_count

FROM cuisine_data c1
INNER JOIN cuisine_data c2
    ON c1.restaurant_id = c2.restaurant_id
    AND c1.`Cuisine` < c2.`Cuisine`
GROUP BY
    c1.`Cuisine`,
    c2.`Cuisine`
ORDER BY restaurant_count DESC
LIMIT 10;

/* ============================================================
   SECTION 3: OFFERS & PROMOTIONAL ANALYSIS
   ============================================================ */

-- Q9. What percentage of restaurants have no offers?

SELECT
    COUNT(*) AS total_restaurants,

    COUNT(number_of_offers) AS restaurants_with_offer_data,

    SUM(
        CASE
            WHEN number_of_offers = 0 THEN 1
            ELSE 0
        END
    ) AS restaurants_without_offers,

    ROUND(
        SUM(
            CASE
                WHEN number_of_offers = 0 THEN 1
                ELSE 0
            END
        ) * 100.0 / NULLIF(COUNT(number_of_offers), 0),
        2
    ) AS percentage_without_offers

FROM dataset;

-- Q10. Which highly rated restaurants offer the maximum number of promotional deals?

SELECT
    restaurant_name,
    location,
    rating,
    number_of_offers
FROM dataset
WHERE rating >= 4.0
  AND number_of_offers = (
      SELECT MAX(number_of_offers)
      FROM dataset
      WHERE rating >= 4.0
  )
ORDER BY rating DESC;

-- Q11. Which highly rated restaurants offer few or no deals?

SELECT
    restaurant_name,
    location,
    rating,
    number_of_offers
FROM dataset
WHERE rating >= 4.0
  AND number_of_offers <= 1
ORDER BY rating DESC;


/* ============================================================
   SECTION 4: ADVANCED SQL ANALYSIS
   ============================================================ */

-- Q12. Which individual cuisine performs best within each restaurant price category?

WITH cuisine_performance AS (
    SELECT
        price_category,
        cuisine,
        AVG(rating) AS avg_rating,
        COUNT(rating) AS restaurant_count
    FROM cuisine_data
    WHERE rating IS NOT NULL
    GROUP BY price_category, cuisine
    HAVING COUNT(rating) >= 100
),

ranked_cuisines AS (
    SELECT
        price_category,
        cuisine,
        avg_rating,
        restaurant_count,

        ROW_NUMBER() OVER (
            PARTITION BY price_category
            ORDER BY avg_rating DESC,
                     restaurant_count DESC,
                     cuisine ASC
        ) AS cuisine_rank

    FROM cuisine_performance
)

SELECT
    price_category,
    cuisine,
    ROUND(avg_rating, 2) AS avg_rating,
    restaurant_count,
    cuisine_rank
FROM ranked_cuisines
WHERE cuisine_rank = 1
ORDER BY price_category;

-- Q13. Which cuisine pairs are most commonly offered together?

SELECT
    c1.`Cuisine` AS cuisine_1,
    c2.`Cuisine` AS cuisine_2,
    COUNT(DISTINCT c1.restaurant_id) AS restaurant_count

FROM cuisine_data c1
INNER JOIN cuisine_data c2
    ON c1.restaurant_id = c2.restaurant_id
    AND c1.`Cuisine` < c2.`Cuisine`
GROUP BY
    c1.`Cuisine`,
    c2.`Cuisine`
ORDER BY restaurant_count DESC
LIMIT 10;

/* ============================================================
   SECTION 5: BUSINESS KPI SUMMARY
   ============================================================ */


/* ------------------------------------------------------------
   Q14. What are the key business performance indicators
        of restaurants in the Swiggy dataset?

   KPIs:
   1. Total Restaurant Records
   2. Average Restaurant Rating
   3. Average Price for Two
   4. Percentage of Highly Rated Restaurants
   5. Percentage of Pure Vegetarian Restaurants
   6. Percentage of Restaurants Without Offers
   ------------------------------------------------------------ */

SELECT

    -- KPI 1: Total Restaurant Records
    COUNT(*) AS total_restaurants,

    -- KPI 2: Average Restaurant Rating
    ROUND(
        AVG(rating),
        2
    ) AS avg_restaurant_rating,

    -- KPI 3: Average Price for Two
    ROUND(
        AVG(average_price_for_two),
        2
    ) AS avg_price_for_two,

    -- KPI 4: Percentage of Highly Rated Restaurants
    ROUND(
        SUM(
            CASE
                WHEN rating >= 4.0 THEN 1
                ELSE 0
            END
        ) * 100.0 / NULLIF(COUNT(rating), 0),
        2
    ) AS highly_rated_percentage,

    -- KPI 5: Percentage of Pure Vegetarian Restaurants
    ROUND(
        SUM(
            CASE
                WHEN pure_veg = 'Yes' THEN 1
                ELSE 0
            END
        ) * 100.0 / NULLIF(COUNT(pure_veg), 0),
        2
    ) AS pure_veg_percentage,

    -- KPI 6: Percentage of Restaurants Without Offers
    ROUND(
        SUM(
            CASE
                WHEN number_of_offers = 0 THEN 1
                ELSE 0
            END
        ) * 100.0 / NULLIF(COUNT(number_of_offers), 0),
        2
    ) AS no_offers_percentage

FROM dataset;

/*--------------------------*/
/* Creating New table cuisine pairs */
CREATE TABLE cuisine_pairs AS
SELECT DISTINCT
    c1.restaurant_id,
    CONCAT(
        TRIM(c1.cuisine),
        ' + ',
        TRIM(c2.cuisine)
    ) AS cuisine_pair
FROM cuisine_data c1
JOIN cuisine_data c2
    ON c1.restaurant_id = c2.restaurant_id
    AND TRIM(c1.cuisine) < TRIM(c2.cuisine);

CREATE INDEX idx_cuisine_pairs_restaurant
ON cuisine_pairs (restaurant_id);
