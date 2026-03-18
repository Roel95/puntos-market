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

-- Create function to notify avatar changes
CREATE OR REPLACE FUNCTION notify_avatar_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  -- Notify about avatar URL change
  PERFORM pg_notify(
    'avatar_updated',
    json_build_object(
      'user_id' => NEW.id,
      'avatar_url' => NEW.avatar_url
    )
  );
  RETURN NEW;
END;
$$;

-- Create trigger to automatically notify on avatar updates
CREATE TRIGGER avatar_update_trigger
AFTER UPDATE ON profiles
FOR EACH ROW
WHEN (OLD.avatar_url IS DISTINCT FROM NEW.avatar_url)
EXECUTE FUNCTION notify_avatar_change();
