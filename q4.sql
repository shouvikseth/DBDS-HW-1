WITH medal_athletes AS (
  SELECT
    m.discipline,
    m.gender,
    a.height AS raw_height
  FROM medals m
  JOIN athletes a
    ON a.code = m.code
  WHERE m.event_type = 'ATH'
),
medal_heights AS (
  SELECT
    discipline,
    gender,
    CASE
      WHEN raw_height IS NULL OR TRIM(raw_height) = '' THEN NULL

      -- already numeric (e.g., "183" or "183.0")
      WHEN TRIM(raw_height) GLOB '[0-9]*' THEN CAST(TRIM(raw_height) AS REAL)

      -- format like "183 cm"
      WHEN lower(raw_height) LIKE '%cm%' THEN
        CAST(TRIM(REPLACE(REPLACE(lower(raw_height), 'cm', ''), ',', '')) AS REAL)

      -- format like "1.83 m"
      WHEN lower(raw_height) LIKE '%m%' AND instr(raw_height, '.') > 0 THEN
        CAST(TRIM(REPLACE(REPLACE(lower(raw_height), 'm', ''), ',', '')) AS REAL) * 100.0

      ELSE NULL
    END AS height_cm
  FROM medal_athletes
),
stats AS (
  SELECT
    discipline,
    gender,
    COUNT(*) AS medal_count,
    AVG(height_cm) AS avg_h,
    AVG(height_cm * height_cm) AS avg_h2
  FROM medal_heights
  WHERE height_cm IS NOT NULL
  GROUP BY discipline, gender
),
stats2 AS (
  SELECT
    discipline,
    gender,
    medal_count,
    avg_h,
    sqrt(avg_h2 - avg_h * avg_h) AS std_h
  FROM stats
),
in_range AS (
  SELECT
    mh.discipline,
    mh.gender,
    COUNT(*) AS in_range_medals
  FROM medal_heights mh
  JOIN stats2 s
    ON s.discipline = mh.discipline
   AND s.gender = mh.gender
  WHERE mh.height_cm IS NOT NULL
    AND mh.height_cm BETWEEN (s.avg_h - s.std_h) AND (s.avg_h + s.std_h)
  GROUP BY mh.discipline, mh.gender
)
SELECT
  s.discipline,
  s.gender,
  ROUND(s.avg_h, 1) AS avg_height_cm,
  s.medal_count,
  printf('%.1f-%.1f', (s.avg_h - s.std_h), (s.avg_h + s.std_h)) AS ideal_height_range,
  ROUND(100.0 * ir.in_range_medals / s.medal_count, 1) AS pct_in_ideal_range
FROM stats2 s
JOIN in_range ir
  ON ir.discipline = s.discipline
 AND ir.gender = s.gender
ORDER BY s.discipline, s.gender;