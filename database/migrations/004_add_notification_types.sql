-- =============================================================================
-- CampusCore Migration 004 — Add new notification types for FCM push
-- Run this in Supabase SQL editor
-- =============================================================================

-- New notification types: connection_accepted, exam_lock
ALTER TYPE notification_type ADD VALUE IF NOT EXISTS 'connection_accepted';
ALTER TYPE notification_type ADD VALUE IF NOT EXISTS 'exam_lock';

-- Update schema.sql enum definition for fresh installs (documentation copy):
-- CREATE TYPE notification_type AS ENUM (..., 'connection_accepted', 'exam_lock');
