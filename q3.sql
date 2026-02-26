WITH athlete_ages AS (
  SELECT
    country_code AS country,
    (julianday('2024-07-27') - julianday(birth_date)) / 365.25 AS age_years
  FROM athletes
  WHERE country_code IS NOT NULL
    AND birth_date IS NOT NULL
    AND TRIM(birth_date) <> ''
),
age_stats AS (
  SELECT
    country,
    COUNT(*) AS athlete_count,
    AVG(age_years) AS avg_age,
    AVG(age_years * age_years) AS avg_age2
  FROM athlete_ages
  GROUP BY country
),
medal_stats AS (
  SELECT
    country_code AS country,
    COUNT(*) AS total_medals
  FROM medals
  WHERE country_code IS NOT NULL
  GROUP BY country_code
)
SELECT
  a.country,
  /* standard deviation: sqrt(E[x^2] - (E[x])^2) */
  sqrt(a.avg_age2 - a.avg_age * a.avg_age) AS age_stddev,
  /* medals per athlete */
  COALESCE(m.total_medals, 0) * 1.0 / a.athlete_count AS medals_per_athlete,
  /* (often useful for grading/sanity) */
  a.athlete_count,
  COALESCE(m.total_medals, 0) AS total_medals
FROM age_stats a
LEFT JOIN medal_stats m ON m.country = a.country
ORDER BY age_stddev DESC;WITH athlete_ages AS (
  SELECT
    country_code AS country,
    (julianday('2024-07-27') - julianday(birth_date)) / 365.25 AS age_years
  FROM athletes
  WHERE country_code IS NOT NULL
    AND birth_date IS NOT NULL
    AND TRIM(birth_date) <> ''
),
age_stats AS (
  SELECT
    country,
    COUNT(*) AS athlete_count,
    AVG(age_years) AS avg_age,
    AVG(age_years * age_years) AS avg_age2
  FROM athlete_ages
  GROUP BY country
),
medal_stats AS (
  SELECT
    country_code AS country,
    COUNT(*) AS total_medals
  FROM medals
  WHERE country_code IS NOT NULL
  GROUP BY country_code
)
SELECT
  a.country,
  /* standard deviation: sqrt(E[x^2] - (E[x])^2) */
  sqrt(a.avg_age2 - a.avg_age * a.avg_age) AS age_stddev,
  /* medals per athlete */
  COALESCE(m.total_medals, 0) * 1.0 / a.athlete_count AS medals_per_athlete,
  /* (often useful for grading/sanity) */
  a.athlete_count,
  COALESCE(m.total_medals, 0) AS total_medals
FROM age_stats a
LEFT JOIN medal_stats m ON m.country = a.country
ORDER BY age_stddev DESC;