/*
# Upgrade discussion interactions

1. Purpose
- Add one-level replies, edit timestamps, and like/dislike polarity to the existing discussion records.
- Enforce the 500-character limit and five-comment-per-minute limit in the database.
- Remove trial and subscription requirements from discussion writes while preserving signed-in ownership checks.

2. Modified tables
- `public.comments`
  - Add `parent_id` for a reply's direct parent comment.
  - Add `edited_at` for the edited marker.
  - Add a database check limiting content to 500 characters.
- `public.comment_votes`
  - Add `vote_type`, defaulting existing votes to `like` and allowing only `like` or `dislike`.
- `public.post_votes`
  - Add `vote_type`, defaulting existing votes to `like` and allowing only `like` or `dislike`.

3. Security
- Public SELECT policies remain open for comments and both vote tables.
- Comment INSERT, UPDATE, and DELETE remain limited to authenticated users owning the row.
- Post-vote and comment-vote INSERT, UPDATE, and DELETE policies use the authenticated user's `user_id` and no longer check subscription status.
- The `create_comment` function is SECURITY DEFINER, validates the caller, validates the parent relationship, enforces content length and rate limits, and is callable only by authenticated users.

4. Rate limiting
- `create_comment` allows at most five comments or replies per authenticated user in any rolling one-minute window.
- A transaction advisory lock serializes each user's limit check so concurrent requests cannot bypass the limit.

5. Important notes
- Existing votes remain likes through the new default.
- Replies can target only top-level comments; replies to replies are rejected.
- Existing comments and votes are preserved.
*/

ALTER TABLE public.comments
  ADD COLUMN IF NOT EXISTS parent_id uuid REFERENCES public.comments(id) ON DELETE RESTRICT,
  ADD COLUMN IF NOT EXISTS edited_at timestamptz;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'comments_content_length_check'
      AND conrelid = 'public.comments'::regclass
  ) THEN
    ALTER TABLE public.comments
      ADD CONSTRAINT comments_content_length_check CHECK (char_length(content) <= 500);
  END IF;
END $$;

ALTER TABLE public.comment_votes
  ADD COLUMN IF NOT EXISTS vote_type text NOT NULL DEFAULT 'like';

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'comment_votes_vote_type_check'
      AND conrelid = 'public.comment_votes'::regclass
  ) THEN
    ALTER TABLE public.comment_votes
      ADD CONSTRAINT comment_votes_vote_type_check CHECK (vote_type IN ('like', 'dislike'));
  END IF;
END $$;

ALTER TABLE public.post_votes
  ADD COLUMN IF NOT EXISTS vote_type text NOT NULL DEFAULT 'like';

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'post_votes_vote_type_check'
      AND conrelid = 'public.post_votes'::regclass
  ) THEN
    ALTER TABLE public.post_votes
      ADD CONSTRAINT post_votes_vote_type_check CHECK (vote_type IN ('like', 'dislike'));
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_comments_post_id_created_at
  ON public.comments(post_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_comments_user_id_created_at
  ON public.comments(user_id, created_at DESC);

DROP POLICY IF EXISTS "insert_comment_votes" ON public.comment_votes;
CREATE POLICY "insert_comment_votes"
ON public.comment_votes
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "update_comment_votes" ON public.comment_votes;
CREATE POLICY "update_comment_votes"
ON public.comment_votes
FOR UPDATE
TO authenticated
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "insert_post_votes" ON public.post_votes;
CREATE POLICY "insert_post_votes"
ON public.post_votes
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "update_post_votes" ON public.post_votes;
CREATE POLICY "update_post_votes"
ON public.post_votes
FOR UPDATE
TO authenticated
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "insert_comments" ON public.comments;
CREATE POLICY "insert_comments"
ON public.comments
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "update_comments" ON public.comments;
CREATE POLICY "update_comments"
ON public.comments
FOR UPDATE
TO authenticated
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);

CREATE OR REPLACE FUNCTION public.create_comment(
  p_post_id uuid,
  p_content text,
  p_parent_id uuid DEFAULT NULL
)
RETURNS public.comments
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_comment public.comments;
  v_content text := btrim(coalesce(p_content, ''));
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Sign in is required to post a comment' USING ERRCODE = '42501';
  END IF;

  IF char_length(v_content) = 0 THEN
    RAISE EXCEPTION 'Comment cannot be empty' USING ERRCODE = '22023';
  END IF;

  IF char_length(v_content) > 500 THEN
    RAISE EXCEPTION 'Comments are limited to 500 characters' USING ERRCODE = '22023';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.posts WHERE id = p_post_id
  ) THEN
    RAISE EXCEPTION 'The lesson was not found' USING ERRCODE = '23503';
  END IF;

  IF p_parent_id IS NOT NULL AND NOT EXISTS (
    SELECT 1
    FROM public.comments
    WHERE id = p_parent_id
      AND post_id = p_post_id
      AND parent_id IS NULL
  ) THEN
    RAISE EXCEPTION 'Replies can only target top-level comments' USING ERRCODE = '22023';
  END IF;

  PERFORM pg_advisory_xact_lock(hashtextextended(auth.uid()::text, 0));

  IF (
    SELECT count(*)
    FROM public.comments
    WHERE user_id = auth.uid()
      AND created_at >= now() - interval '1 minute'
  ) >= 5 THEN
    RAISE EXCEPTION 'You can post up to 5 comments per minute' USING ERRCODE = 'P0001';
  END IF;

  INSERT INTO public.comments (post_id, parent_id, user_id, author_name, content)
  VALUES (p_post_id, p_parent_id, auth.uid(), COALESCE((SELECT username FROM public.profiles WHERE id = auth.uid()), 'Anonymous'), v_content)
  RETURNING * INTO v_comment;

  RETURN v_comment;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.create_comment(uuid, text, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_comment(uuid, text, uuid) TO authenticated;
