-- =============================================================================
-- Real Fisheries & Aquaculture courses from LAUTECH curriculum
-- Removes LAUTECH- prefix from course codes
-- Run AFTER deleting existing courses
-- =============================================================================

DO $$
DECLARE dept_id UUID;
BEGIN
  SELECT id INTO dept_id FROM departments
  WHERE name = 'Fisheries & Aquaculture' LIMIT 1;

  IF dept_id IS NULL THEN
    RAISE EXCEPTION 'Department "Fisheries & Aquaculture" not found';
  END IF;

  -- ── 100L Harmattan Semester ────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester) VALUES
    ('Communication in English',                                        'GNS 111', dept_id, 2, '100L', 1),
    ('Introduction to Agriculture I',                                   'AGG 102', dept_id, 2, '100L', 1),
    ('General Biology I',                                               'BIO 101', dept_id, 2, '100L', 1),
    ('General Biology Practical I',                                     'BIO 107', dept_id, 1, '100L', 1),
    ('General Chemistry I',                                             'CHM 101', dept_id, 2, '100L', 1),
    ('General Chemistry Practical I',                                   'CHM 107', dept_id, 1, '100L', 1),
    ('Elementary Mathematics I',                                        'MTH 101', dept_id, 2, '100L', 1),
    ('General Physics I',                                               'PHY 101', dept_id, 2, '100L', 1),
    ('Introduction to Computing',                                       'COS 101', dept_id, 3, '100L', 1),
    ('Fundamentals of Drawing Science',                                 'FAA 101', dept_id, 2, '100L', 1),
    ('Introduction to Library',                                         'LIB 101', dept_id, 1, '100L', 1);

  -- ── 100L Rain Semester ────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester) VALUES
    ('Nigerian People and Culture',                                     'GNS 112', dept_id, 2, '100L', 2),
    ('Introduction to Agriculture II',                                  'AGG 112', dept_id, 1, '100L', 2),
    ('General Biology II',                                              'BIO 102', dept_id, 2, '100L', 2),
    ('General Biology Practical II',                                    'BIO 108', dept_id, 1, '100L', 2),
    ('General Chemistry II',                                            'CHM 102', dept_id, 2, '100L', 2),
    ('General Chemistry Practical II',                                  'CHM 108', dept_id, 1, '100L', 2),
    ('Elementary Mathematics II',                                       'MTH 102', dept_id, 2, '100L', 2),
    ('General Physics II',                                              'PHY 107', dept_id, 2, '100L', 2),
    ('Experimental Physics I',                                          'PHY 102', dept_id, 1, '100L', 2),
    ('Experimental Physics II',                                         'PHY 108', dept_id, 1, '100L', 2);

  -- ── 200L Harmattan Semester ───────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester) VALUES
    ('Principles of Crop and Production',                               'AGR 201', dept_id, 3, '200L', 1),
    ('Entrepreneurship Innovation',                                     'ENT 211', dept_id, 2, '200L', 1),
    ('Entrepreneurship in Fisheries and Aquaculture',                   'FAA 201', dept_id, 2, '200L', 1),
    ('Introduction to West African Fish and Fisheries',                 'FAQ 211', dept_id, 2, '200L', 1),
    ('Swimming Skills',                                                 'FAQ 213', dept_id, 1, '200L', 1),
    ('Introduction to Biological Productivity, Ecosystem Processes and Aquatic Soil', 'FAQ 215', dept_id, 3, '200L', 1),
    ('Introduction to Ecotourism and Hospitality Management',           'WEM 215', dept_id, 2, '200L', 1),
    ('Introduction to Renewable Produce and Utilization',               'FRM 221', dept_id, 2, '200L', 1);

  -- ── 200L Rain Semester ────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester) VALUES
    ('Introduction to Agricultural Economics, Extension and Rural Sociology', 'FAA 202', dept_id, 3, '200L', 2),
    ('Introduction to Animal Production, Fisheries, Aquaculture and Animal Production', 'AGR 204', dept_id, 2, '200L', 2),
    ('Principle of Family and Consumer Sciences, Food Science and Technology', 'AGR 206', dept_id, 2, '200L', 2),
    ('Philosophy, Logic and Human Existence',                           'GST 212', dept_id, 2, '200L', 2),
    ('Nigerian Water Resources',                                        'FAQ 218', dept_id, 2, '200L', 2),
    ('Ecotourism of Protected Area',                                    'WEM 220', dept_id, 3, '200L', 2);

  -- ── 300L Harmattan Semester ───────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester) VALUES
    ('Fisheries Biology',                                               'FAA 301', dept_id, 2, '300L', 1),
    ('Ichthyology (Systemics of Fish)',                                 'FAA 303', dept_id, 2, '300L', 1),
    ('Limnology',                                                       'FAA 305', dept_id, 2, '300L', 1),
    ('Fish Hydrobiology',                                               'FAA 307', dept_id, 2, '300L', 1),
    ('Principles of Aquaculture',                                       'FAQ 317', dept_id, 3, '300L', 1),
    ('Hatchery Management and Farming Techniques',                      'FAQ 321', dept_id, 2, '300L', 1),
    ('Elementary Seamanship and Navigation',                            'FAQ 323', dept_id, 2, '300L', 1),
    ('Fish Pond Construction and Maintenance',                          'FAQ 325', dept_id, 3, '300L', 1),
    ('Genetics and Fish Breeding',                                      'FAQ 327', dept_id, 3, '300L', 1);

  -- ── 300L Rain Semester ────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester) VALUES
    ('Fish Nutrition',                                                  'FAA 302', dept_id, 2, '300L', 2),
    ('Fish Gear Design and Production Technology',                      'FAA 304', dept_id, 2, '300L', 2),
    ('Fisheries and Ecology',                                           'FAA 306', dept_id, 2, '300L', 2),
    ('Fisheries Stock Assessment',                                      'FAA 308', dept_id, 3, '300L', 2),
    ('Fish Biochemistry',                                               'FAQ 310', dept_id, 3, '300L', 2),
    ('Introduction to Fisheries Business Management and Marketing',     'FAQ 312', dept_id, 2, '300L', 2),
    ('Peace and Conflict Resolution',                                   'ENT 312', dept_id, 2, '300L', 2),
    ('Introduction to Fisheries Biometrics',                            'FAQ 318', dept_id, 2, '300L', 2),
    ('Introduction to Oceanography and Fish Adaptation',                'FAQ 322', dept_id, 2, '300L', 2),
    ('Fish Physiology',                                                 'FAQ 324', dept_id, 2, '300L', 2),
    ('Fish Health Management',                                          'GST 312', dept_id, 2, '300L', 2);

  -- ── 400L Harmattan Semester ───────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester) VALUES
    ('Fishing Gear Design, Production, Use and Maintenance, Pond Construction and Management', 'FAA 403', dept_id, 2, '400L', 1),
    ('Fish Marketing, Management, Business and Accounting Practices',   'FAA 405', dept_id, 2, '400L', 1),
    ('Aquatic Environmental Survey, Climate Change in Fisheries and Aquaculture', 'FAA 407', dept_id, 2, '400L', 1),
    ('Industrial Work Experience Scheme (SIWES)',                       'FAA 499', dept_id, 15, '400L', 1);

  -- ── 400L Rain Semester ────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester) VALUES
    ('Fish Fry and Fingerlings Production, Hatchery Management, Fish Food Nutrition', 'FAA 404', dept_id, 2, '400L', 2),
    ('Information and Communication Technologies in Fisheries and Aquaculture', 'FAA 410', dept_id, 4, '400L', 2);

  -- ── 500L Harmattan Semester ───────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester) VALUES
    ('Integrated Fish Culture',                                         'FAA 511', dept_id, 2, '500L', 1),
    ('Production of other Marine Products',                             'FAA 513', dept_id, 2, '500L', 1),
    ('Fisheries Policy, Planning and Legislature',                      'FAA 515', dept_id, 2, '500L', 1),
    ('Production and Utilization of Sea Weed and Freshwater Plants',   'FAA 517', dept_id, 2, '500L', 1),
    ('Fish Processing, Handling, Utilization Technology and Quality Assurance Control', 'FAA 519', dept_id, 2, '500L', 1),
    ('Fisheries Environmental Impact Assessment',                       'FAA 521', dept_id, 2, '500L', 1),
    ('Fisheries Project and Seminar',                                   'FAA 527', dept_id, 4, '500L', 1),
    ('Final Year Project',                                              'FAA 599', dept_id, 18, '500L', 1);

  -- ── 500L Rain Semester ────────────────────────────────────────────────────
  INSERT INTO courses (title, course_code, department_id, credit_units, academic_level, semester) VALUES
    ('Aquarium Design',                                                 'FAA 510', dept_id, 2, '500L', 2),
    ('Ornamental Fisheries and Feeds and Feeding Stuffs',               'FAA 512', dept_id, 2, '500L', 2),
    ('Advanced Fish Nutrition and Feed Technology, Nigerian Research Methodologies', 'FAQ 514', dept_id, 2, '500L', 2),
    ('Water Quality Management and Administration in Fisheries and Aquaculture', 'FAQ 518', dept_id, 2, '500L', 2),
    ('Fisheries Economics',                                             'FAQ 524', dept_id, 2, '500L', 2),
    ('Fisheries Management and Conservation',                           'FAQ 526', dept_id, 2, '500L', 2),
    ('Fish Health Management',                                          'FAQ 528', dept_id, 2, '500L', 2);

  RAISE NOTICE 'Fisheries & Aquaculture real courses inserted successfully.';
END $$;
