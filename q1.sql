WITH sport_counts AS (
  SELECT
    country_code AS country,
    discipline,
    COUNT(*) AS medals_in_sport
  FROM medals
  GROUP BY country_code, discipline
),
country_summary AS (
  SELECT
    country,
    COUNT(*) AS total_sports,
    SUM(medals_in_sport) AS total_medals
  FROM sport_counts
  GROUP BY country
)
SELECT
  cs.country,
  cs.total_sports,
  cs.total_medals,
  GROUP_CONCAT(sc.discipline || ': ' || sc.medals_in_sport, ', ') AS medal_distribution
FROM country_summary cs
JOIN sport_counts sc ON sc.country = cs.country
GROUP BY cs.country
ORDER BY cs.total_sports DESC, cs.total_medals DESC
LIMIT 10;