CREATE TABLE providers (
    provider_id INT PRIMARY KEY,
    name VARCHAR(300),
    type VARCHAR(150),
    address TEXT,
    city VARCHAR(150),
    contact VARCHAR(150)
);

CREATE TABLE receivers (
    receiver_id INT PRIMARY KEY,
    name VARCHAR(300),
    type VARCHAR(150),
    city VARCHAR(150),
    contact VARCHAR(150)
);

CREATE TABLE food_listings (
    food_id INT PRIMARY KEY,
    food_name VARCHAR(100),
    quantity INT,
    expiry_date VARCHAR,
    provider_id INT,
    provider_type VARCHAR(100),
    location VARCHAR(100),
    food_type VARCHAR(100),
    meal_type VARCHAR(100),

    FOREIGN KEY (provider_id)
    REFERENCES providers(provider_id)
);

CREATE TABLE claims (
    claim_id INT PRIMARY KEY,
    food_id INT,
    receiver_id INT,
    status VARCHAR(50),
    timestamp VARCHAR,

    FOREIGN KEY (food_id)
    REFERENCES food_listings(food_id),

    FOREIGN KEY (receiver_id)
    REFERENCES receivers(receiver_id)
);

SELECT COUNT(*) FROM providers;
SELECT COUNT(*) FROM receivers;
SELECT COUNT(*) FROM food_listings;
SELECT COUNT(*) FROM claims;

SELECT *
FROM food_listings
LIMIT 5;

SELECT *
FROM claims
LIMIT 5;

SELECT location,
       SUM(quantity) AS total_food
FROM food_listings
GROUP BY location
ORDER BY total_food DESC
LIMIT 10;

-- Providers by City

SELECT city, COUNT(*) AS total_providers
FROM providers
GROUP BY city
ORDER BY total_providers DESC;

-- Receivers by City

SELECT city, COUNT(*) AS total_receivers
FROM receivers
GROUP BY city
ORDER BY total_receivers DESC;

-- Top Food Availability City

SELECT location,
       SUM(quantity) AS total_food
FROM food_listings
GROUP BY location
ORDER BY total_food DESC
LIMIT 10;

-- Total Food Quantity

SELECT SUM(quantity) AS total_food_quantity
FROM food_listings;

-- Food Type Distribution 

SELECT food_type,
       COUNT(*) AS total_items
FROM food_listings
GROUP BY food_type;

-- Meal Type Distribution

SELECT meal_type,
       SUM(quantity) AS total_quantity
FROM food_listings
GROUP BY meal_type
ORDER BY total_quantity DESC;

-- Provider Type Analysis

SELECT provider_type,
       SUM(quantity) AS total_quantity
FROM food_listings
GROUP BY provider_type
ORDER BY total_quantity DESC;

-- Most Contributor Provider

SELECT provider_id,
       SUM(quantity) AS total_donated
FROM food_listings
GROUP BY provider_id
ORDER BY total_donated DESC
LIMIT 10;

-- Claim Status Distribution

SELECT status,
       COUNT(*) AS total_claims
FROM claims
GROUP BY status;

-- Claim Completion Rate

SELECT * 
FROM claims
LIMIT 5;

SELECT ROUND(
    100.0 *
    SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END)
    / COUNT(*),
    2
) AS completion_rate
FROM claims;

-- Top Receivers

SELECT receiver_id,
       COUNT(*) AS total_claims
FROM claims
GROUP BY receiver_id
ORDER BY total_claims DESC
LIMIT 10;

-- Most Claimed Food Items

SELECT f.food_name,
       COUNT(*) AS claims_count
FROM claims c
JOIN food_listings f
ON c.food_id = f.food_id
GROUP BY f.food_name
ORDER BY claims_count DESC;

-- Claims by Meal Type

SELECT f.meal_type,
       COUNT(*) AS total_claims
FROM claims c
JOIN food_listings f
ON c.food_id = f.food_id
GROUP BY f.meal_type
ORDER BY total_claims DESC;

-- Claims by Food Type

SELECT f.food_type,
       COUNT(*) AS total_claims
FROM claims c
JOIN food_listings f
ON c.food_id = f.food_id
GROUP BY f.food_type
ORDER BY total_claims DESC;

-- Provider with Most Successful Claims

SELECT f.provider_id,
       COUNT(*) AS completed_claims
FROM claims c
JOIN food_listings f
ON c.food_id = f.food_id
WHERE c.status = 'Completed'
GROUP BY f.provider_id
ORDER BY completed_claims DESC
LIMIT 10;

-- Average Quantity per Food Listing

SELECT ROUND(AVG(quantity),2) AS avg_quantity
FROM food_listings;

-- Top 10 Locations by Claims

SELECT f.location,
       COUNT(*) AS total_claims
FROM claims c
JOIN food_listings f
ON c.food_id = f.food_id
GROUP BY f.location
ORDER BY total_claims DESC
LIMIT 10;

SELECT current_database();

SELECT table_name
FROM information_schema.tables
WHERE table_schema='public';

