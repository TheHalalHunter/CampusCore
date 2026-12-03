-- =============================================================================
-- Fix duplicate Fisheries & Aquaculture courses on Supabase
-- Keeps the oldest row for each course_code and deletes the newer duplicates
-- =============================================================================

DELETE FROM courses
WHERE id IN (
  SELECT id FROM (
    SELECT
      id,
      ROW_NUMBER() OVER (
        PARTITION BY course_code, department_id
        ORDER BY created_at ASC
      ) AS rn
    FROM courses
    WHERE department_id = (
      SELECT id FROM departments WHERE name = 'Fisheries & Aquaculture'
    )
  ) ranked
  WHERE rn > 1
);

-- Confirm result
SELECT COUNT(*) AS total_courses_after_dedup
FROM courses
WHERE department_id = (
  SELECT id FROM departments WHERE name = 'Fisheries & Aquaculture'
);
