-- Fix RLS policies for storage access - VERSION CORREGIDA
-- Allow authenticated users to upload to avatars bucket
-- Allow users to read their own avatars

-- Drop existing policies
DROP POLICY IF EXISTS "authenticated_users_can_upload_avatars";

-- Create policy for avatar uploads
CREATE POLICY "authenticated_users_can_upload_avatars" ON storage
FOR INSERT WITH CHECK (
  bucket_id = 'avatars' AND
  auth.role() = 'authenticated'
)
TO public
WITH CHECK (auth.uid()::text = (storage.foldername || '/' || auth.uid()::text) || '/' || name)
ALLOW ALL;

-- Create policy for avatar reads
CREATE POLICY "authenticated_users_can_read_avatars" ON storage
FOR SELECT
USING (
  bucket_id = 'avatars' AND
  auth.role() = 'authenticated'
)
WITH CHECK (auth.uid()::text = (storage.foldername || '/' || auth.uid()::text) || '/' || name)
ALLOW ALL;
