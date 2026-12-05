-- =============================================================================
-- Migration 008: Protect resources from accidental cascade delete
-- Changes resources.course_id FK from ON DELETE CASCADE to ON DELETE RESTRICT
-- This prevents deleting a course that still has resources attached.
-- =============================================================================

ALTER TABLE resources
  DROP CONSTRAINT resources_course_id_fkey;

ALTER TABLE resources
  ADD CONSTRAINT resources_course_id_fkey
  FOREIGN KEY (course_id)
  REFERENCES courses(id)
  ON DELETE RESTRICT;
