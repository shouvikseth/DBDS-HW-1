WITH gender_totals AS (
  SELECT
    country_code AS country,
    gender,
    COUNT(*) AS medals
  FROM medals
  WHERE gender IN ('M','W')
  GROUP BY country_code, gender
),
ranked AS (
  SELECT
    country,
    gender,
    medals,
    DENSE_RANK() OVER (PARTITION BY gender ORDER BY medals DESC) AS rnk
  FROM gender_totals
),
both_top10 AS (
  SELECT country
  FROM ranked
  WHERE rnk <= 10
  GROUP BY country
  HAVING COUNT(DISTINCT gender) = 2
),
country_totals AS (
  SELECT
    country,
    SUM(CASE WHEN gender='M' THEN medals ELSE 0 END) AS male_medals,
    SUM(CASE WHEN gender='W' THEN medals ELSE 0 END) AS female_medals,
    SUM(medals) AS total_medals
  FROM gender_totals
  WHERE country IN (SELECT country FROM both_top10)
  GROUP BY country
),
sport_counts AS (
  SELECT
    country_code AS country,
    gender,
    discipline,
    COUNT(*) AS medals_in_sport
  FROM medals
  WHERE gender IN ('M','W')
    AND country_code IN (SELECT country FROM both_top10)
  GROUP BY country_code, gender, discipline
),
male_dist AS (
  SELECT
    country,
    GROUP_CONCAT(discipline || ': ' || medals_in_sport, ', ') AS male_distribution
  FROM sport_counts
  WHERE gender = 'M'
  GROUP BY country
),
female_dist AS (
  SELECT
    country,
    GROUP_CONCAT(discipline || ': ' || medals_in_sport, ', ') AS female_distribution
  FROM sport_counts
  WHERE gender = 'W'
  GROUP BY country
)
SELECT
  ct.country,
  ct.male_medals,
  ct.female_medals,
  ct.total_medals,
  md.male_distribution,
  fd.female_distribution
FROM country_totals ct
LEFT JOIN male_dist md ON md.country = ct.country
LEFT JOIN female_dist fd ON fd.country = ct.country
ORDER BY ct.total_medals DESC;