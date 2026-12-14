/*
# Allow signed-in users to post comments

1. Purpose
- Replace the comments INSERT policy that incorrectly blocked users after the trial window expired.
- A signed-in user may insert only a comment whose `user_id` matches their authenticated account.

2. Tables and columns
- No tables or columns are created or modified.
- The existing `public.comments.user_id` ownership column is used.

3. Security
- Replaces only the `insert_comments` policy on `public.comments`.
- Keeps the existing public SELECT policy unchanged.
- Does not grant anonymous users permission to post.
- Removes the subscription and trial-status requirement from comment insertion.

4. Important notes
- Comment posting still requires the signed-in user ID already supplied by the application.
- Existing comments and all other comment policies remain unchanged.
*/

DROP POLICY IF EXISTS "insert_comments" ON public.comments;

CREATE POLICY "insert_comments"
ON public.comments
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);
