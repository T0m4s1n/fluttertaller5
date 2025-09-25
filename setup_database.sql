-- Simple Database Setup Script
-- Run this in your Supabase SQL Editor

-- Drop existing triggers and functions to avoid conflicts
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user();

-- Run the main schema
\i database_schema.sql
