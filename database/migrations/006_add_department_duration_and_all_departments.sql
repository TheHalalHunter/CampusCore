-- Migration 006: department duration column + all LAUTECH departments
-- Applies to an existing CampusCore database (departments already exist).
-- Fresh installs get everything from schema.sql instead.

ALTER TABLE departments ADD COLUMN IF NOT EXISTS duration_years SMALLINT NOT NULL DEFAULT 5;

INSERT INTO departments (name, university_name, description, duration_years)
SELECT v.name, 'LAUTECH', v.faculty, v.years
FROM (VALUES
  ('Agricultural Economics',                       'Faculty of Agricultural Sciences, LAUTECH', 5),
  ('Agricultural Extension and Rural Development', 'Faculty of Agricultural Sciences, LAUTECH', 5),
  ('Animal Nutrition and Biotechnology',          'Faculty of Agricultural Sciences, LAUTECH', 5),
  ('Animal Production and Health',                'Faculty of Agricultural Sciences, LAUTECH', 5),
  ('Crop and Environmental Protection',           'Faculty of Agricultural Sciences, LAUTECH', 5),
  ('Crop Production & Soil Science',              'Faculty of Agricultural Sciences, LAUTECH', 5),
  ('Forest Resource Management',                   'Faculty of Renewable Natural Resources, LAUTECH', 5),
  ('Agricultural Engineering',                    'Faculty of Engineering and Technology, LAUTECH', 5),
  ('Chemical Engineering',                        'Faculty of Engineering and Technology, LAUTECH', 5),
  ('Civil Engineering',                            'Faculty of Engineering and Technology, LAUTECH', 5),
  ('Computer Engineering',                         'Faculty of Engineering and Technology, LAUTECH', 5),
  ('Electronic and Electrical Engineering',        'Faculty of Engineering and Technology, LAUTECH', 5),
  ('Food Engineering',                            'Faculty of Engineering and Technology, LAUTECH', 5),
  ('Mechanical Engineering',                       'Faculty of Engineering and Technology, LAUTECH', 5),
  ('Biochemistry',                                'Faculty of Pure and Applied Sciences, LAUTECH', 5),
  ('Earth Sciences',                               'Faculty of Pure and Applied Sciences, LAUTECH', 5),
  ('Pure and Applied Biology',                     'Faculty of Pure and Applied Sciences, LAUTECH', 5),
  ('Pure and Applied Chemistry',                  'Faculty of Pure and Applied Sciences, LAUTECH', 5),
  ('Pure and Applied Mathematics',                'Faculty of Pure and Applied Sciences, LAUTECH', 5),
  ('Pure and Applied Physics',                    'Faculty of Pure and Applied Sciences, LAUTECH', 5),
  ('Statistics',                                   'Faculty of Pure and Applied Sciences, LAUTECH', 5),
  ('Science Laboratory Technology',               'Faculty of Pure and Applied Sciences, LAUTECH', 4),
  ('Computer Science',                             'Faculty of Computing and Informatics, LAUTECH', 4),
  ('Cyber Security Science',                      'Faculty of Computing and Informatics, LAUTECH', 4),
  ('Information Systems',                         'Faculty of Computing and Informatics, LAUTECH', 4),
  ('Architecture',                                'Faculty of Environmental Sciences, LAUTECH', 5),
  ('Building',                                     'Faculty of Environmental Sciences, LAUTECH', 4),
  ('Estate Management',                           'Faculty of Environmental Sciences, LAUTECH', 4),
  ('Fine and Applied Arts',                        'Faculty of Environmental Sciences, LAUTECH', 4),
  ('Surveying and Geoinformatics',                'Faculty of Environmental Sciences, LAUTECH', 4),
  ('Urban and Regional Planning',                 'Faculty of Environmental Sciences, LAUTECH', 4),
  ('Food Science',                                 'Faculty of Food and Consumer Sciences, LAUTECH', 4),
  ('Nutrition and Dietetics',                     'Faculty of Food and Consumer Sciences, LAUTECH', 4),
  ('Consumer and Home Economics',                 'Faculty of Food and Consumer Sciences, LAUTECH', 4),
  ('Hospitality and Tourism',                     'Faculty of Food and Consumer Sciences, LAUTECH', 4),
  ('Accounting',                                   'Faculty of Management Sciences, LAUTECH', 4),
  ('Business Management',                          'Faculty of Management Sciences, LAUTECH', 4),
  ('Marketing',                                    'Faculty of Management Sciences, LAUTECH', 4),
  ('Transport Management',                        'Faculty of Management Sciences, LAUTECH', 4),
  ('Economics',                                    'Faculty of Arts and Social Sciences, LAUTECH', 4),
  ('English and Literary Studies',                'Faculty of Arts and Social Sciences, LAUTECH', 4),
  ('History and International Studies',            'Faculty of Arts and Social Sciences, LAUTECH', 4),
  ('Philosophy',                                   'Faculty of Arts and Social Sciences, LAUTECH', 4),
  ('Political Science',                            'Faculty of Arts and Social Sciences, LAUTECH', 4),
  ('Psychology',                                   'Faculty of Arts and Social Sciences, LAUTECH', 4),
  ('Sociology',                                    'Faculty of Arts and Social Sciences, LAUTECH', 4),
  ('Library and Information Science',             'Faculty of Arts and Social Sciences, LAUTECH', 4),
  ('Mass Communication',                           'Faculty of Arts and Social Sciences, LAUTECH', 4),
  ('Linguistics and Nigerian Languages',          'Faculty of Arts and Social Sciences, LAUTECH', 4),
  ('Medicine and Surgery',                         'Faculty of Clinical Sciences, LAUTECH', 6),
  ('Nursing Science',                              'Faculty of Nursing Sciences, LAUTECH', 5),
  ('Medical Laboratory Science',                   'Faculty of Basic Medical Sciences, LAUTECH', 5),
  ('Anatomy',                                      'Faculty of Basic Medical Sciences, LAUTECH', 4),
  ('Physiology',                                  'Faculty of Basic Medical Sciences, LAUTECH', 4)
) AS v(name, faculty, years)
WHERE NOT EXISTS (SELECT 1 FROM departments WHERE name = v.name);

UPDATE departments SET duration_years = 5
WHERE name IN ('Fisheries & Aquaculture', 'Wildlife and Ecotourism Management')
  AND duration_years IS DISTINCT FROM 5;
