-- =============================================================================
-- Restore resource rows from surviving Supabase Storage files
-- 7 resources, linked to restored courses, status approved
-- Run in Supabase SQL Editor
-- =============================================================================

INSERT INTO resources (title, description, file_url, file_type, file_size, type, status, course_id, uploader_id, is_official, download_count, version, created_at, updated_at)
VALUES

-- 1. Application of Biological and Fisheries Attributes → FAQ 301 (Fisheries Biology)
(
  'Application of Biological and Fisheries Attributes',
  NULL,
  'https://oflxgcsaxzauivbywmwl.supabase.co/storage/v1/object/public/Resources/resources/c4db4aea-7281-4ca0-ae8e-66237851741e/1791803185278_Application_of_biological_and_fisheries_attributes.pdf',
  'pdf', 3075934, 'lecture_note', 'approved',
  'e8838136-8bb0-40ac-9bd2-a56bfcb93a8e',
  'c4db4aea-7281-4ca0-ae8e-66237851741e',
  FALSE, 0, 1,
  '2026-10-12T11:06:54Z', '2026-10-12T11:06:54Z'
),

-- 2. Development of Genetic Improvement in Fish → FAQ 327 (Genetics and Fish Breeding)
(
  'Development of Genetic Improvement in Fish',
  NULL,
  'https://oflxgcsaxzauivbywmwl.supabase.co/storage/v1/object/public/Resources/resources/e9de8f4d-e7de-4eed-ac14-2ea33ed2a4e9/1791639135044_Development_of_Genetic_Improvement_in_th.pdf',
  'pdf', 5534637, 'lecture_note', 'approved',
  'bfb70e61-04eb-4724-ba12-e11c670c8191',
  'e9de8f4d-e7de-4eed-ac14-2ea33ed2a4e9',
  FALSE, 0, 1,
  '2026-10-10T13:32:42Z', '2026-10-10T13:32:42Z'
),

-- 3. Selective Breeding in Aquaculture → FAQ 327 (Genetics and Fish Breeding)
(
  'Selective Breeding in Aquaculture',
  NULL,
  'https://oflxgcsaxzauivbywmwl.supabase.co/storage/v1/object/public/Resources/resources/c5d088d8-59e2-4c44-b80f-c4950a0333c0/1791639685427.pdf',
  'pdf', 2110101, 'lecture_note', 'approved',
  'bfb70e61-04eb-4724-ba12-e11c670c8191',
  'c5d088d8-59e2-4c44-b80f-c4950a0333c0',
  FALSE, 0, 1,
  '2026-10-10T13:42:09Z', '2026-10-10T13:42:09Z'
),

-- 5. Ichthyology (Systematics of Fish) → FAQ 303
(
  'Ichthyology — Systematics of Fish',
  NULL,
  'https://oflxgcsaxzauivbywmwl.supabase.co/storage/v1/object/public/Resources/resources/c5d088d8-59e2-4c44-b80f-c4950a0333c0/1793185521576.pdf',
  'pdf', 168816, 'lecture_note', 'approved',
  '37ec563f-1843-45bf-bfdd-8e9e85610b4c',
  'c5d088d8-59e2-4c44-b80f-c4950a0333c0',
  FALSE, 0, 1,
  '2026-10-28T11:05:23Z', '2026-10-28T11:05:23Z'
),

-- 6. Communication in English → GNS 111
(
  'Communication in English',
  NULL,
  'https://oflxgcsaxzauivbywmwl.supabase.co/storage/v1/object/public/Resources/resources/c4977d55-7184-45c4-bd4b-e8d6f4cb699f/1791803519510.pdf',
  'pdf', 242402, 'lecture_note', 'approved',
  'b1975332-6e1a-4149-9dd9-3633dff46cb3',
  'c4977d55-7184-45c4-bd4b-e8d6f4cb699f',
  FALSE, 0, 1,
  '2026-10-12T11:12:06Z', '2026-10-12T11:12:06Z'
),

-- 7. General Physics I → PHY 101
(
  'General Physics I',
  NULL,
  'https://oflxgcsaxzauivbywmwl.supabase.co/storage/v1/object/public/Resources/resources/c4977d55-7184-45c4-bd4b-e8d6f4cb699f/1791804295269.pdf',
  'pdf', 497258, 'lecture_note', 'approved',
  '7476c618-9f9b-4bfd-bf8c-4cab91246c55',
  'c4977d55-7184-45c4-bd4b-e8d6f4cb699f',
  FALSE, 0, 1,
  '2026-10-12T11:25:01Z', '2026-10-12T11:25:01Z'
),

-- 8. General Biology I → BIO 101
(
  'General Biology I',
  NULL,
  'https://oflxgcsaxzauivbywmwl.supabase.co/storage/v1/object/public/Resources/resources/c4977d55-7184-45c4-bd4b-e8d6f4cb699f/1791804382108.pdf',
  'pdf', 933568, 'lecture_note', 'approved',
  'e1910ac3-6f48-4708-b8d8-5012b6765a08',
  'c4977d55-7184-45c4-bd4b-e8d6f4cb699f',
  FALSE, 0, 1,
  '2026-10-12T11:26:26Z', '2026-10-12T11:26:26Z'
);

-- Verify
SELECT title, type, status FROM resources ORDER BY created_at;
