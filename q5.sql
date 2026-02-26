/* q5.sql: medal concentration per country (top-10 athletes share) */
WITH
-- medals per winner (winner can be an athlete or a team code)
winner_medals AS (
  SELECT
    country AS country,
    code    AS winner_code,
    name    AS winner_name,
    COUNT(*) AS medal_count
  FROM medals
  WHERE country IS NOT NULL
    AND code IS NOT NULL
  GROUP BY country, code, name
),

-- totals per country
country_totals AS (
  SELECT
    country,
    SUM(medal_count) AS total_medals,
    COUNT(*) AS unique_medalists
  FROM winner_medals
  GROUP BY country
),

-- rank winners inside each country by medal_count
ranked AS (
  SELECT
    wm.*,
    ROW_NUMBER() OVER (PARTITION BY country ORDER BY medal_count DESC, winner_name ASC) AS rn
  FROM winner_medals wm
),

-- sum medals of top-10 winners per country
top10 AS (
  SELECT
    country,
    SUM(medal_count) AS top10_medals
  FROM ranked
  WHERE rn <= 10
  GROUP BY country
),

-- most decorated single winner per country
most_decorated AS (
  SELECT
    country,
    winner_name AS most_decorated_athlete,
    medal_count
  FROM ranked
  WHERE rn = 1
)

SELECT
  ct.country,
  ct.total_medals,
  ct.unique_medalists,
  /* share of medals held by top-10 winners (rounded 1 decimal + percent) */
  ROUND(100.0 * t10.top10_medals / ct.total_medals, 1) || '%' AS top_10_athletes_share,
  md.most_decorated_athlete,
  md.medal_count
FROM country_totals ct
JOIN top10 t10 ON t10.country = ct.country
JOIN most_decorated md ON md.country = ct.country
ORDER BY (1.0 * t10.top10_medals / ct.total_medals) DESC,
         ct.total_medals DESC;