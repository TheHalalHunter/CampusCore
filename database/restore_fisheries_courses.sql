-- =============================================================================
-- Restore Fisheries & Aquaculture courses (all 5 years, 51 courses)
-- Safe: skips any course that already exists for this department by course_code
-- =============================================================================

DO $$
DECLARE dept_id UUID;
BEGIN
  SELECT id INTO dept_id FROM departments
  WHERE name = 'Fisheries & Aquaculture' LIMIT 1;

  IF dept_id IS NULL THEN
    RAISE EXCEPTION 'Department "Fisheries & Aquaculture" not found';
  END IF;

  -- ── 100L Semester 1 ────────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester)
  SELECT * FROM (VALUES
    ('Introduction to Fisheries and Aquaculture', 'AQU 101', dept_id, 2::smallint, '100L', 1::smallint),
    ('General Biology I',                          'BIO 101', dept_id, 3::smallint, '100L', 1::smallint),
    ('General Chemistry I',                        'CHM 101', dept_id, 3::smallint, '100L', 1::smallint),
    ('Use of English I',                           'GST 101', dept_id, 2::smallint, '100L', 1::smallint),
    ('Introduction to Computer Science',           'CSC 101', dept_id, 2::smallint, '100L', 1::smallint),
    ('Mathematics for Biological Sciences I',      'MTH 101', dept_id, 3::smallint, '100L', 1::smallint)
  ) AS v(title, course_code, department_id, credit_units, academic_level, semester)
  WHERE NOT EXISTS (
    SELECT 1 FROM courses c WHERE c.course_code = v.course_code AND c.department_id = dept_id
  );

  -- ── 100L Semester 2 ────────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester)
  SELECT * FROM (VALUES
    ('Introduction to Aquatic Biology',            'AQU 102', dept_id, 2::smallint, '100L', 2::smallint),
    ('General Biology II',                         'BIO 102', dept_id, 3::smallint, '100L', 2::smallint),
    ('General Chemistry II',                       'CHM 102', dept_id, 3::smallint, '100L', 2::smallint),
    ('Use of English II',                          'GST 102', dept_id, 2::smallint, '100L', 2::smallint),
    ('Mathematics for Biological Sciences II',     'MTH 102', dept_id, 3::smallint, '100L', 2::smallint)
  ) AS v(title, course_code, department_id, credit_units, academic_level, semester)
  WHERE NOT EXISTS (
    SELECT 1 FROM courses c WHERE c.course_code = v.course_code AND c.department_id = dept_id
  );

  -- ── 200L Semester 1 ────────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester)
  SELECT * FROM (VALUES
    ('Fish Nutrition and Feeding',                 'AQU 201', dept_id, 2::smallint, '200L', 1::smallint),
    ('Aquatic Ecology',                            'AQU 203', dept_id, 3::smallint, '200L', 1::smallint),
    ('Fish Anatomy and Physiology',                'AQU 205', dept_id, 3::smallint, '200L', 1::smallint),
    ('Principles of Genetics',                     'BIO 207', dept_id, 2::smallint, '200L', 1::smallint),
    ('Biostatistics',                              'STA 201', dept_id, 2::smallint, '200L', 1::smallint),
    ('Soil Science for Aquaculture',               'AQU 207', dept_id, 2::smallint, '200L', 1::smallint)
  ) AS v(title, course_code, department_id, credit_units, academic_level, semester)
  WHERE NOT EXISTS (
    SELECT 1 FROM courses c WHERE c.course_code = v.course_code AND c.department_id = dept_id
  );

  -- ── 200L Semester 2 ────────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester)
  SELECT * FROM (VALUES
    ('Fish Parasitology and Diseases',             'AQU 202', dept_id, 3::smallint, '200L', 2::smallint),
    ('Pond Management and Construction',           'AQU 204', dept_id, 2::smallint, '200L', 2::smallint),
    ('Aquaculture Technology',                     'AQU 206', dept_id, 3::smallint, '200L', 2::smallint),
    ('Water Quality Management',                   'AQU 208', dept_id, 2::smallint, '200L', 2::smallint),
    ('Microbiology for Aquaculture',               'BIO 204', dept_id, 2::smallint, '200L', 2::smallint)
  ) AS v(title, course_code, department_id, credit_units, academic_level, semester)
  WHERE NOT EXISTS (
    SELECT 1 FROM courses c WHERE c.course_code = v.course_code AND c.department_id = dept_id
  );

  -- ── 300L Semester 1 ────────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester)
  SELECT * FROM (VALUES
    ('Fish Processing and Preservation',           'AQU 301', dept_id, 3::smallint, '300L', 1::smallint),
    ('Genetics and Fish Breeding',                 'AQU 303', dept_id, 3::smallint, '300L', 1::smallint),
    ('Fisheries Management',                       'AQU 305', dept_id, 2::smallint, '300L', 1::smallint),
    ('Aquatic Toxicology',                         'AQU 307', dept_id, 2::smallint, '300L', 1::smallint),
    ('Research Methods in Fisheries',              'AQU 309', dept_id, 2::smallint, '300L', 1::smallint),
    ('Limnology',                                  'AQU 311', dept_id, 2::smallint, '300L', 1::smallint)
  ) AS v(title, course_code, department_id, credit_units, academic_level, semester)
  WHERE NOT EXISTS (
    SELECT 1 FROM courses c WHERE c.course_code = v.course_code AND c.department_id = dept_id
  );

  -- ── 300L Semester 2 ────────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester)
  SELECT * FROM (VALUES
    ('Crustacean and Molluscan Culture',           'AQU 302', dept_id, 3::smallint, '300L', 2::smallint),
    ('Fish Marketing and Economics',               'AQU 304', dept_id, 2::smallint, '300L', 2::smallint),
    ('Environmental Impact Assessment',            'AQU 306', dept_id, 2::smallint, '300L', 2::smallint),
    ('Ornamental Fish Culture',                    'AQU 308', dept_id, 2::smallint, '300L', 2::smallint),
    ('Industrial Training (SIWES)',                'AQU 310', dept_id, 6::smallint, '300L', 2::smallint)
  ) AS v(title, course_code, department_id, credit_units, academic_level, semester)
  WHERE NOT EXISTS (
    SELECT 1 FROM courses c WHERE c.course_code = v.course_code AND c.department_id = dept_id
  );

  -- ── 400L Semester 1 ────────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester)
  SELECT * FROM (VALUES
    ('Advanced Aquaculture Systems',               'AQU 401', dept_id, 3::smallint, '400L', 1::smallint),
    ('Fisheries Law and Policy',                   'AQU 403', dept_id, 2::smallint, '400L', 1::smallint),
    ('Fish Feed Formulation and Technology',       'AQU 405', dept_id, 3::smallint, '400L', 1::smallint),
    ('Marine Fisheries',                           'AQU 407', dept_id, 2::smallint, '400L', 1::smallint),
    ('Project Research I',                         'AQU 409', dept_id, 3::smallint, '400L', 1::smallint),
    ('Aquatic Pollution and Control',              'AQU 411', dept_id, 2::smallint, '400L', 1::smallint)
  ) AS v(title, course_code, department_id, credit_units, academic_level, semester)
  WHERE NOT EXISTS (
    SELECT 1 FROM courses c WHERE c.course_code = v.course_code AND c.department_id = dept_id
  );

  -- ── 400L Semester 2 ────────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester)
  SELECT * FROM (VALUES
    ('Recirculatory Aquaculture Systems',          'AQU 402', dept_id, 3::smallint, '400L', 2::smallint),
    ('Fisheries Extension and Development',        'AQU 404', dept_id, 2::smallint, '400L', 2::smallint),
    ('Post-Harvest Technology',                    'AQU 406', dept_id, 2::smallint, '400L', 2::smallint),
    ('Entrepreneurship in Aquaculture',            'AQU 408', dept_id, 2::smallint, '400L', 2::smallint),
    ('Industrial Training (SIWES) II',             'AQU 410', dept_id, 6::smallint, '400L', 2::smallint)
  ) AS v(title, course_code, department_id, credit_units, academic_level, semester)
  WHERE NOT EXISTS (
    SELECT 1 FROM courses c WHERE c.course_code = v.course_code AND c.department_id = dept_id
  );

  -- ── 500L Semester 1 ────────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester)
  SELECT * FROM (VALUES
    ('Advanced Fish Genetics and Biotechnology',   'AQU 501', dept_id, 3::smallint, '500L', 1::smallint),
    ('Integrated Aquaculture Systems',             'AQU 503', dept_id, 3::smallint, '500L', 1::smallint),
    ('Fisheries Economics and Management',         'AQU 505', dept_id, 2::smallint, '500L', 1::smallint),
    ('Climate Change and Aquatic Resources',       'AQU 507', dept_id, 2::smallint, '500L', 1::smallint),
    ('Final Year Project I',                       'AQU 509', dept_id, 4::smallint, '500L', 1::smallint),
    ('Fisheries Policy and International Law',     'AQU 511', dept_id, 2::smallint, '500L', 1::smallint)
  ) AS v(title, course_code, department_id, credit_units, academic_level, semester)
  WHERE NOT EXISTS (
    SELECT 1 FROM courses c WHERE c.course_code = v.course_code AND c.department_id = dept_id
  );

  -- ── 500L Semester 2 ────────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester)
  SELECT * FROM (VALUES
    ('Aquaculture Business Development',           'AQU 502', dept_id, 2::smallint, '500L', 2::smallint),
    ('Marine and Inland Capture Fisheries',        'AQU 504', dept_id, 3::smallint, '500L', 2::smallint),
    ('Fish Immunology and Vaccinology',            'AQU 506', dept_id, 2::smallint, '500L', 2::smallint),
    ('Professional Ethics in Fisheries',           'AQU 508', dept_id, 2::smallint, '500L', 2::smallint),
    ('Final Year Project II',                      'AQU 510', dept_id, 6::smallint, '500L', 2::smallint)
  ) AS v(title, course_code, department_id, credit_units, academic_level, semester)
  WHERE NOT EXISTS (
    SELECT 1 FROM courses c WHERE c.course_code = v.course_code AND c.department_id = dept_id
  );

  RAISE NOTICE 'Fisheries & Aquaculture courses restored successfully.';
END $$;
