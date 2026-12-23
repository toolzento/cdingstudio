-- CODINGMEAL Complete Single-File Supabase Setup
-- Project URL: https://jshdjibwwtzdbbeevhqh.supabase.co
-- Initial Admin Email: sahil.hussain.div@gmail.com
-- Run this entire script once in Supabase SQL Editor.

-- ==========================================
-- PART 1: SCHEMA & TABLES
-- ==========================================
-- CODINGMEAL Complete Database Schema
-- Migration 001: Tables, Indexes, and Constraints

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Profiles
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL DEFAULT '',
  email TEXT NOT NULL UNIQUE,
  username TEXT NOT NULL UNIQUE,
  role TEXT NOT NULL DEFAULT 'student' CHECK (role IN ('student', 'teacher', 'admin')),
  level INTEGER NOT NULL DEFAULT 1 CHECK (level >= 1),
  points INTEGER NOT NULL DEFAULT 0 CHECK (points >= 0),
  total_xp INTEGER NOT NULL DEFAULT 0 CHECK (total_xp >= 0),
  streak INTEGER NOT NULL DEFAULT 0 CHECK (streak >= 0),
  last_login DATE,
  last_activity_date DATE,
  avatar_url TEXT DEFAULT '',
  bio TEXT DEFAULT '',
  skills TEXT[] NOT NULL DEFAULT '{}',
  banned BOOLEAN NOT NULL DEFAULT FALSE,
  leaderboard_opt_in BOOLEAN NOT NULL DEFAULT TRUE,
  profile_public BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Safely backfill columns if an earlier profiles table already existed
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS name TEXT NOT NULL DEFAULT '';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS email TEXT;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS username TEXT;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS role TEXT NOT NULL DEFAULT 'student';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS total_xp INTEGER NOT NULL DEFAULT 0;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS points INTEGER NOT NULL DEFAULT 0;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS level INTEGER NOT NULL DEFAULT 1;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS streak INTEGER NOT NULL DEFAULT 0;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS last_login DATE;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS last_activity_date DATE;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS avatar_url TEXT DEFAULT '';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS bio TEXT DEFAULT '';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS skills TEXT[] NOT NULL DEFAULT '{}';
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS banned BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS leaderboard_opt_in BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS profile_public BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT NOW();
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

CREATE INDEX IF NOT EXISTS idx_profiles_username ON public.profiles(username);
CREATE INDEX IF NOT EXISTS idx_profiles_role ON public.profiles(role);
CREATE INDEX IF NOT EXISTS idx_profiles_total_xp ON public.profiles(total_xp DESC);

-- 2. Courses
CREATE TABLE IF NOT EXISTS public.courses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  description TEXT NOT NULL DEFAULT '',
  subject TEXT NOT NULL DEFAULT 'General',
  level TEXT NOT NULL DEFAULT 'Beginner' CHECK (level IN ('Beginner', 'Intermediate', 'Advanced')),
  thumbnail_url TEXT DEFAULT '',
  duration TEXT NOT NULL DEFAULT '2 hours',
  learning_outcomes TEXT[] NOT NULL DEFAULT '{}',
  published BOOLEAN NOT NULL DEFAULT FALSE,
  featured BOOLEAN NOT NULL DEFAULT FALSE,
  created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.courses ADD COLUMN IF NOT EXISTS description TEXT NOT NULL DEFAULT '';
ALTER TABLE public.courses ADD COLUMN IF NOT EXISTS subject TEXT NOT NULL DEFAULT 'General';
ALTER TABLE public.courses ADD COLUMN IF NOT EXISTS level TEXT NOT NULL DEFAULT 'Beginner';
ALTER TABLE public.courses ADD COLUMN IF NOT EXISTS thumbnail_url TEXT DEFAULT '';
ALTER TABLE public.courses ADD COLUMN IF NOT EXISTS duration TEXT NOT NULL DEFAULT '2 hours';
ALTER TABLE public.courses ADD COLUMN IF NOT EXISTS learning_outcomes TEXT[] NOT NULL DEFAULT '{}';
ALTER TABLE public.courses ADD COLUMN IF NOT EXISTS published BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE public.courses ADD COLUMN IF NOT EXISTS featured BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE public.courses ADD COLUMN IF NOT EXISTS created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL;
ALTER TABLE public.courses ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

CREATE INDEX IF NOT EXISTS idx_courses_slug ON public.courses(slug);
CREATE INDEX IF NOT EXISTS idx_courses_published ON public.courses(published);
CREATE INDEX IF NOT EXISTS idx_courses_subject ON public.courses(subject);

-- 3. Lessons
CREATE TABLE IF NOT EXISTS public.lessons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  slug TEXT NOT NULL,
  text_content TEXT NOT NULL DEFAULT '',
  video_url TEXT DEFAULT '',
  game_type TEXT NOT NULL DEFAULT 'quiz' CHECK (game_type IN ('quiz', 'code', 'reading')),
  game_config JSONB NOT NULL DEFAULT '{}'::jsonb,
  order_index INTEGER NOT NULL DEFAULT 1,
  points INTEGER NOT NULL DEFAULT 25 CHECK (points >= 0),
  published BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (course_id, slug)
);

ALTER TABLE public.lessons ADD COLUMN IF NOT EXISTS text_content TEXT NOT NULL DEFAULT '';
ALTER TABLE public.lessons ADD COLUMN IF NOT EXISTS video_url TEXT DEFAULT '';
ALTER TABLE public.lessons ADD COLUMN IF NOT EXISTS game_type TEXT NOT NULL DEFAULT 'quiz';
ALTER TABLE public.lessons ADD COLUMN IF NOT EXISTS game_config JSONB NOT NULL DEFAULT '{}'::jsonb;
ALTER TABLE public.lessons ADD COLUMN IF NOT EXISTS order_index INTEGER NOT NULL DEFAULT 1;
ALTER TABLE public.lessons ADD COLUMN IF NOT EXISTS points INTEGER NOT NULL DEFAULT 25;
ALTER TABLE public.lessons ADD COLUMN IF NOT EXISTS published BOOLEAN NOT NULL DEFAULT TRUE;

CREATE INDEX IF NOT EXISTS idx_lessons_course_order ON public.lessons(course_id, order_index);

-- 4. Progress
CREATE TABLE IF NOT EXISTS public.progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  lesson_id UUID NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
  completed BOOLEAN NOT NULL DEFAULT FALSE,
  score INTEGER NOT NULL DEFAULT 0 CHECK (score >= 0 AND score <= 100),
  attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts >= 0),
  completed_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, lesson_id)
);

CREATE INDEX IF NOT EXISTS idx_progress_user ON public.progress(user_id);

-- 5. Enrollments
CREATE TABLE IF NOT EXISTS public.enrollments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
  enrolled_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completion_percentage INTEGER NOT NULL DEFAULT 0 CHECK (completion_percentage >= 0 AND completion_percentage <= 100),
  completed_at TIMESTAMPTZ,
  UNIQUE (user_id, course_id)
);

CREATE INDEX IF NOT EXISTS idx_enrollments_user ON public.enrollments(user_id);
CREATE INDEX IF NOT EXISTS idx_enrollments_course ON public.enrollments(course_id);

-- 6. Points Log (Idempotent reward ledger)
CREATE TABLE IF NOT EXISTS public.points_log (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  activity TEXT NOT NULL,
  points INTEGER NOT NULL,
  reference_id TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_points_log_user_date ON public.points_log(user_id, created_at DESC);
CREATE UNIQUE INDEX IF NOT EXISTS idx_points_log_idempotent
  ON public.points_log(user_id, activity, reference_id)
  WHERE reference_id IS NOT NULL;

-- 7. Events
CREATE TABLE IF NOT EXISTS public.events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  description TEXT NOT NULL DEFAULT '',
  type TEXT NOT NULL DEFAULT 'hackathon' CHECK (type IN ('hackathon', 'challenge', 'workshop', 'contest')),
  mode TEXT NOT NULL DEFAULT 'online' CHECK (mode IN ('online', 'offline', 'hybrid')),
  banner_url TEXT DEFAULT '',
  start_date TIMESTAMPTZ NOT NULL,
  end_date TIMESTAMPTZ NOT NULL,
  reward_points INTEGER NOT NULL DEFAULT 100 CHECK (reward_points >= 0),
  published BOOLEAN NOT NULL DEFAULT TRUE,
  created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.events ADD COLUMN IF NOT EXISTS mode TEXT NOT NULL DEFAULT 'online';
ALTER TABLE public.events ADD COLUMN IF NOT EXISTS banner_url TEXT DEFAULT '';
ALTER TABLE public.events ADD COLUMN IF NOT EXISTS reward_points INTEGER NOT NULL DEFAULT 100;
ALTER TABLE public.events ADD COLUMN IF NOT EXISTS published BOOLEAN NOT NULL DEFAULT TRUE;

-- 8. Event Registrations & Submissions
CREATE TABLE IF NOT EXISTS public.event_registrations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES public.events(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  registered_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (event_id, user_id)
);

CREATE TABLE IF NOT EXISTS public.event_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES public.events(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  submission_url TEXT NOT NULL,
  notes TEXT DEFAULT '',
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'winner')),
  score INTEGER DEFAULT 0 CHECK (score >= 0 AND score <= 100),
  is_winner BOOLEAN NOT NULL DEFAULT FALSE,
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (event_id, user_id)
);

-- 9. Badges & 10. User Badges
CREATE TABLE IF NOT EXISTS public.badges (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL UNIQUE,
  slug TEXT NOT NULL UNIQUE,
  description TEXT NOT NULL DEFAULT '',
  icon TEXT NOT NULL DEFAULT 'Award',
  criteria_type TEXT NOT NULL DEFAULT 'manual',
  criteria_value TEXT NOT NULL DEFAULT '1',
  xp_bonus INTEGER NOT NULL DEFAULT 25 CHECK (xp_bonus >= 0),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.user_badges (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  badge_id UUID NOT NULL REFERENCES public.badges(id) ON DELETE CASCADE,
  awarded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, badge_id)
);

-- 11. Learning Paths & 12. Learning Path Courses
CREATE TABLE IF NOT EXISTS public.learning_paths (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  description TEXT NOT NULL DEFAULT '',
  introduction TEXT NOT NULL DEFAULT '',
  estimated_duration TEXT NOT NULL DEFAULT '4 weeks',
  skills_gained TEXT[] NOT NULL DEFAULT '{}',
  project_milestone TEXT NOT NULL DEFAULT '',
  certificate_title TEXT NOT NULL DEFAULT '',
  published BOOLEAN NOT NULL DEFAULT TRUE,
  order_index INTEGER NOT NULL DEFAULT 1,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.learning_path_courses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  learning_path_id UUID NOT NULL REFERENCES public.learning_paths(id) ON DELETE CASCADE,
  course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
  order_index INTEGER NOT NULL DEFAULT 1,
  milestone_title TEXT NOT NULL DEFAULT '',
  UNIQUE (learning_path_id, course_id)
);

-- 13. Projects & 14. Project Submissions
CREATE TABLE IF NOT EXISTS public.projects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  description TEXT NOT NULL DEFAULT '',
  difficulty TEXT NOT NULL DEFAULT 'Beginner' CHECK (difficulty IN ('Beginner', 'Intermediate', 'Advanced')),
  required_skills TEXT[] NOT NULL DEFAULT '{}',
  instructions TEXT NOT NULL DEFAULT '',
  starter_url TEXT DEFAULT '',
  xp_reward INTEGER NOT NULL DEFAULT 100 CHECK (xp_reward >= 0),
  published BOOLEAN NOT NULL DEFAULT TRUE,
  created_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.projects ADD COLUMN IF NOT EXISTS required_skills TEXT[] NOT NULL DEFAULT '{}';
ALTER TABLE public.projects ADD COLUMN IF NOT EXISTS starter_url TEXT DEFAULT '';
ALTER TABLE public.projects ADD COLUMN IF NOT EXISTS xp_reward INTEGER NOT NULL DEFAULT 100;
ALTER TABLE public.projects ADD COLUMN IF NOT EXISTS published BOOLEAN NOT NULL DEFAULT TRUE;

CREATE TABLE IF NOT EXISTS public.project_submissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES public.projects(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  submission_url TEXT NOT NULL,
  github_url TEXT DEFAULT '',
  demo_url TEXT DEFAULT '',
  notes TEXT DEFAULT '',
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  score INTEGER DEFAULT 0 CHECK (score >= 0 AND score <= 100),
  teacher_feedback TEXT DEFAULT '',
  reviewed_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  reviewed_at TIMESTAMPTZ
);

-- 15. Daily Quests & Weekly Missions + 16. Quest Completions
CREATE TABLE IF NOT EXISTS public.daily_quests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  quest_type TEXT NOT NULL,
  target_count INTEGER NOT NULL DEFAULT 1 CHECK (target_count >= 1),
  xp_reward INTEGER NOT NULL DEFAULT 25 CHECK (xp_reward >= 0),
  period_type TEXT NOT NULL DEFAULT 'daily' CHECK (period_type IN ('daily', 'weekly')),
  active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS public.quest_completions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  quest_id UUID NOT NULL REFERENCES public.daily_quests(id) ON DELETE CASCADE,
  period_key TEXT NOT NULL,
  progress_count INTEGER NOT NULL DEFAULT 0,
  completed BOOLEAN NOT NULL DEFAULT FALSE,
  completed_at TIMESTAMPTZ,
  UNIQUE (user_id, quest_id, period_key)
);

-- 17. Notifications
CREATE TABLE IF NOT EXISTS public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  message TEXT NOT NULL DEFAULT '',
  type TEXT NOT NULL DEFAULT 'info',
  link TEXT DEFAULT '',
  read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user ON public.notifications(user_id, created_at DESC);

-- 18. Bookmarks
CREATE TABLE IF NOT EXISTS public.bookmarks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  lesson_id UUID NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, lesson_id)
);

-- 19. Announcements
CREATE TABLE IF NOT EXISTS public.announcements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  target_role TEXT NOT NULL DEFAULT 'all' CHECK (target_role IN ('all', 'student', 'teacher')),
  author_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  pinned BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 20. Feedback
CREATE TABLE IF NOT EXISTS public.feedback (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  category TEXT NOT NULL DEFAULT 'general',
  subject TEXT NOT NULL,
  message TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'in_review', 'resolved')),
  admin_response TEXT DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 21. Audit Logs
CREATE TABLE IF NOT EXISTS public.audit_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  action TEXT NOT NULL,
  target_type TEXT NOT NULL,
  target_id TEXT DEFAULT '',
  details JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 22. User Settings
CREATE TABLE IF NOT EXISTS public.user_settings (
  user_id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  theme TEXT NOT NULL DEFAULT 'system' CHECK (theme IN ('light', 'dark', 'system')),
  language TEXT NOT NULL DEFAULT 'en',
  email_notifications BOOLEAN NOT NULL DEFAULT TRUE,
  quest_reminders BOOLEAN NOT NULL DEFAULT TRUE,
  daily_study_target_minutes INTEGER NOT NULL DEFAULT 30,
  learning_goal TEXT DEFAULT 'Build full-stack web applications',
  preferred_subjects TEXT[] NOT NULL DEFAULT ARRAY['HTML', 'CSS', 'JavaScript'],
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 23. Site Settings (Singleton)
CREATE TABLE IF NOT EXISTS public.site_settings (
  id INTEGER PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  site_name TEXT NOT NULL DEFAULT 'CODINGMEAL',
  tagline TEXT NOT NULL DEFAULT 'Learn. Practice. Earn. Grow.',
  logo_url TEXT DEFAULT '',
  default_lesson_xp INTEGER NOT NULL DEFAULT 25,
  daily_login_xp INTEGER NOT NULL DEFAULT 10,
  maintenance_mode BOOLEAN NOT NULL DEFAULT FALSE,
  allow_registration BOOLEAN NOT NULL DEFAULT TRUE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.site_settings ADD COLUMN IF NOT EXISTS site_name TEXT NOT NULL DEFAULT 'CODINGMEAL';
ALTER TABLE public.site_settings ADD COLUMN IF NOT EXISTS tagline TEXT NOT NULL DEFAULT 'Learn. Practice. Earn. Grow.';
ALTER TABLE public.site_settings ADD COLUMN IF NOT EXISTS logo_url TEXT DEFAULT '';
ALTER TABLE public.site_settings ADD COLUMN IF NOT EXISTS default_lesson_xp INTEGER NOT NULL DEFAULT 25;
ALTER TABLE public.site_settings ADD COLUMN IF NOT EXISTS daily_login_xp INTEGER NOT NULL DEFAULT 10;
ALTER TABLE public.site_settings ADD COLUMN IF NOT EXISTS maintenance_mode BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE public.site_settings ADD COLUMN IF NOT EXISTS allow_registration BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE public.site_settings ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

DO $$
DECLARE
  v_id_type TEXT;
BEGIN
  SELECT data_type INTO v_id_type
  FROM information_schema.columns
  WHERE table_schema = 'public' AND table_name = 'site_settings' AND column_name = 'id';

  IF NOT EXISTS (SELECT 1 FROM public.site_settings) THEN
    IF v_id_type IN ('integer', 'bigint', 'smallint') THEN
      EXECUTE 'INSERT INTO public.site_settings (id) VALUES (1) ON CONFLICT (id) DO NOTHING';
    ELSIF v_id_type = 'uuid' THEN
      EXECUTE 'INSERT INTO public.site_settings (id) VALUES (gen_random_uuid()) ON CONFLICT (id) DO NOTHING';
    END IF;
  END IF;
END $$;

-- 24. Community Discussions & Comments
CREATE TABLE IF NOT EXISTS public.discussions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id UUID REFERENCES public.courses(id) ON DELETE SET NULL,
  author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  category TEXT NOT NULL DEFAULT 'Question' CHECK (category IN ('Question', 'Showcase', 'Study Group', 'Career')),
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  upvotes INTEGER NOT NULL DEFAULT 0,
  is_resolved BOOLEAN NOT NULL DEFAULT FALSE,
  is_flagged BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.discussion_comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  discussion_id UUID NOT NULL REFERENCES public.discussions(id) ON DELETE CASCADE,
  author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  is_helpful BOOLEAN NOT NULL DEFAULT FALSE,
  is_flagged BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.discussion_upvotes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  discussion_id UUID NOT NULL REFERENCES public.discussions(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  UNIQUE (discussion_id, user_id)
);

-- 25. Playground Saves
CREATE TABLE IF NOT EXISTS public.playground_saves (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  challenge_id TEXT NOT NULL,
  language TEXT NOT NULL,
  code TEXT NOT NULL,
  passed BOOLEAN NOT NULL DEFAULT FALSE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, challenge_id)
);

-- 26. Leaderboard Snapshots
CREATE TABLE IF NOT EXISTS public.leaderboard_snapshots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  period_type TEXT NOT NULL CHECK (period_type IN ('weekly', 'monthly')),
  period_key TEXT NOT NULL,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  rank INTEGER NOT NULL,
  xp INTEGER NOT NULL,
  captured_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (period_type, period_key, user_id)
);

-- ==========================================
-- PART 2: RLS POLICIES, TRIGGERS, RPCs & STORAGE
-- ==========================================
-- CODINGMEAL Security, RLS Policies, Triggers & RPC Functions
-- Migration 002: Authorization, Gamification & Analytics

-- Helper: Compute level from total_xp
CREATE OR REPLACE FUNCTION public.calculate_level(xp INTEGER)
RETURNS INTEGER
LANGUAGE plpgsql
IMMUTABLE
AS $$
BEGIN
  IF xp >= 2000 THEN RETURN 6;
  ELSIF xp >= 1000 THEN RETURN 5;
  ELSIF xp >= 600 THEN RETURN 4;
  ELSIF xp >= 300 THEN RETURN 3;
  ELSIF xp >= 100 THEN RETURN 2;
  ELSE RETURN 1;
  END IF;
END;
$$;

-- Helper: Role checks (SECURITY DEFINER with fixed search_path)
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role = 'admin' AND banned = FALSE
  );
$$;

CREATE OR REPLACE FUNCTION public.is_teacher_or_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role IN ('teacher', 'admin') AND banned = FALSE
  );
$$;

CREATE OR REPLACE FUNCTION public.is_not_banned()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND banned = FALSE
  );
$$;

-- Trigger: Automatic profile + settings creation on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_username TEXT;
  v_base_username TEXT;
  v_role TEXT;
  v_name TEXT;
  v_counter INTEGER := 0;
BEGIN
  v_name := COALESCE(NULLIF(TRIM(NEW.raw_user_meta_data->>'name'), ''), split_part(NEW.email, '@', 1));
  v_base_username := regexp_replace(lower(COALESCE(NULLIF(TRIM(NEW.raw_user_meta_data->>'username'), ''), split_part(NEW.email, '@', 1))), '[^a-z0-9_]', '', 'g');
  IF length(v_base_username) < 3 THEN
    v_base_username := 'coder_' || substr(replace(NEW.id::text, '-', ''), 1, 6);
  END IF;

  v_username := v_base_username;
  WHILE EXISTS (SELECT 1 FROM public.profiles WHERE username = v_username) LOOP
    v_counter := v_counter + 1;
    v_username := v_base_username || '_' || v_counter::text;
  END LOOP;

  IF lower(NEW.email) = 'sahil.hussain.div@gmail.com' THEN
    v_role := 'admin';
  ELSE
    v_role := 'student';
  END IF;

  INSERT INTO public.profiles (id, name, email, username, role)
  VALUES (NEW.id, v_name, NEW.email, v_username, v_role)
  ON CONFLICT (id) DO NOTHING;

  INSERT INTO public.user_settings (user_id)
  VALUES (NEW.id)
  ON CONFLICT (user_id) DO NOTHING;

  INSERT INTO public.notifications (user_id, title, message, type, link)
  VALUES (
    NEW.id,
    'Welcome to CODINGMEAL',
    'Start your first course or explore the interactive coding playground to earn XP.',
    'welcome',
    '/courses'
  );

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Trigger: Prevent users from mutating privileged columns directly on profiles
CREATE OR REPLACE FUNCTION public.guard_profile_privileged_fields()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- Allow trusted SECURITY DEFINER functions (when session setting is active) or admins
  IF current_setting('codingmeal.bypass_profile_guard', true) = 'on' OR public.is_admin() THEN
    RETURN NEW;
  END IF;

  IF NEW.role IS DISTINCT FROM OLD.role
    OR NEW.points IS DISTINCT FROM OLD.points
    OR NEW.total_xp IS DISTINCT FROM OLD.total_xp
    OR NEW.level IS DISTINCT FROM OLD.level
    OR NEW.streak IS DISTINCT FROM OLD.streak
    OR NEW.banned IS DISTINCT FROM OLD.banned
    OR NEW.last_login IS DISTINCT FROM OLD.last_login
    OR NEW.last_activity_date IS DISTINCT FROM OLD.last_activity_date
    OR NEW.email IS DISTINCT FROM OLD.email THEN
    RAISE EXCEPTION 'Unauthorized modification of protected profile fields';
  END IF;

  NEW.updated_at := NOW();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_guard_profile_fields ON public.profiles;
CREATE TRIGGER trg_guard_profile_fields
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.guard_profile_privileged_fields();

-- Internal helper: Add XP idempotently and check badge milestones
CREATE OR REPLACE FUNCTION public.internal_grant_xp(
  p_user_id UUID,
  p_points INTEGER,
  p_activity TEXT,
  p_reference_id TEXT DEFAULT NULL
)
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_new_xp INTEGER;
  v_new_level INTEGER;
  v_inserted_id UUID;
BEGIN
  IF p_points = 0 THEN
    RETURN 0;
  END IF;

  IF p_reference_id IS NOT NULL THEN
    INSERT INTO public.points_log (user_id, activity, points, reference_id)
    VALUES (p_user_id, p_activity, p_points, p_reference_id)
    ON CONFLICT (user_id, activity, reference_id) WHERE reference_id IS NOT NULL DO NOTHING
    RETURNING id INTO v_inserted_id;

    IF v_inserted_id IS NULL THEN
      RETURN 0;
    END IF;
  ELSE
    INSERT INTO public.points_log (user_id, activity, points, reference_id)
    VALUES (p_user_id, p_activity, p_points, NULL);
  END IF;

  PERFORM set_config('codingmeal.bypass_profile_guard', 'on', true);

  UPDATE public.profiles
  SET
    points = GREATEST(0, points + p_points),
    total_xp = GREATEST(0, total_xp + p_points),
    level = public.calculate_level(GREATEST(0, total_xp + p_points)),
    updated_at = NOW()
  WHERE id = p_user_id
  RETURNING total_xp, level INTO v_new_xp, v_new_level;

  PERFORM set_config('codingmeal.bypass_profile_guard', 'off', true);

  RETURN p_points;
END;
$$;

-- Internal helper: Award eligible badges automatically
CREATE OR REPLACE FUNCTION public.check_and_award_badges(p_user_id UUID)
RETURNS TEXT[]
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_badge RECORD;
  v_awarded TEXT[] := '{}';
  v_lessons_done INTEGER;
  v_streak INTEGER;
  v_xp INTEGER;
  v_projects_done INTEGER;
  v_quiz_high INTEGER;
  v_html_done INTEGER;
  v_css_done INTEGER;
  v_js_done INTEGER;
  v_eligible BOOLEAN;
BEGIN
  SELECT COUNT(*) INTO v_lessons_done FROM public.progress WHERE user_id = p_user_id AND completed = TRUE;
  SELECT streak, total_xp INTO v_streak, v_xp FROM public.profiles WHERE id = p_user_id;
  SELECT COUNT(*) INTO v_projects_done FROM public.project_submissions WHERE user_id = p_user_id AND status = 'approved';
  SELECT COUNT(*) INTO v_quiz_high FROM public.progress WHERE user_id = p_user_id AND completed = TRUE AND score >= 90;

  SELECT COUNT(*) INTO v_html_done FROM public.enrollments e
  JOIN public.courses c ON c.id = e.course_id
  WHERE e.user_id = p_user_id AND c.subject = 'HTML' AND e.completion_percentage >= 100;

  SELECT COUNT(*) INTO v_css_done FROM public.enrollments e
  JOIN public.courses c ON c.id = e.course_id
  WHERE e.user_id = p_user_id AND c.subject = 'CSS' AND e.completion_percentage >= 100;

  SELECT COUNT(*) INTO v_js_done FROM public.enrollments e
  JOIN public.courses c ON c.id = e.course_id
  WHERE e.user_id = p_user_id AND c.subject = 'JavaScript' AND e.completion_percentage >= 100;

  FOR v_badge IN SELECT * FROM public.badges LOOP
    IF EXISTS (SELECT 1 FROM public.user_badges WHERE user_id = p_user_id AND badge_id = v_badge.id) THEN
      CONTINUE;
    END IF;

    v_eligible := FALSE;
    IF v_badge.criteria_type = 'lessons_completed' AND v_lessons_done >= v_badge.criteria_value::integer THEN
      v_eligible := TRUE;
    ELSIF v_badge.criteria_type = 'streak_days' AND v_streak >= v_badge.criteria_value::integer THEN
      v_eligible := TRUE;
    ELSIF v_badge.criteria_type = 'total_xp' AND v_xp >= v_badge.criteria_value::integer THEN
      v_eligible := TRUE;
    ELSIF v_badge.criteria_type = 'projects_approved' AND v_projects_done >= v_badge.criteria_value::integer THEN
      v_eligible := TRUE;
    ELSIF v_badge.criteria_type = 'quiz_excellence' AND v_quiz_high >= v_badge.criteria_value::integer THEN
      v_eligible := TRUE;
    ELSIF v_badge.criteria_type = 'course_subject_HTML' AND v_html_done >= 1 THEN
      v_eligible := TRUE;
    ELSIF v_badge.criteria_type = 'course_subject_CSS' AND v_css_done >= 1 THEN
      v_eligible := TRUE;
    ELSIF v_badge.criteria_type = 'course_subject_JavaScript' AND v_js_done >= 1 THEN
      v_eligible := TRUE;
    END IF;

    IF v_eligible THEN
      INSERT INTO public.user_badges (user_id, badge_id) VALUES (p_user_id, v_badge.id)
      ON CONFLICT DO NOTHING;

      IF v_badge.xp_bonus > 0 THEN
        PERFORM public.internal_grant_xp(p_user_id, v_badge.xp_bonus, 'badge_earned', 'badge_' || v_badge.id::text);
      END IF;

      INSERT INTO public.notifications (user_id, title, message, type, link)
      VALUES (
        p_user_id,
        'Badge Unlocked: ' || v_badge.name,
        v_badge.description || ' (+' || v_badge.xp_bonus || ' XP)',
        'badge',
        '/dashboard'
      );

      v_awarded := array_append(v_awarded, v_badge.name);
    END IF;
  END LOOP;

  RETURN v_awarded;
END;
$$;

-- RPC 1: Update Streak & Daily Login XP (called safely by authenticated user)
CREATE OR REPLACE FUNCTION public.update_streak()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_profile public.profiles%ROWTYPE;
  v_today DATE := CURRENT_DATE;
  v_daily_xp INTEGER := 10;
  v_awarded_xp INTEGER := 0;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT * INTO v_profile FROM public.profiles WHERE id = v_uid;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Profile not found';
  END IF;
  IF v_profile.banned THEN
    RAISE EXCEPTION 'Account is suspended';
  END IF;

  SELECT COALESCE(daily_login_xp, 10) INTO v_daily_xp FROM public.site_settings LIMIT 1;

  -- Daily login XP once per calendar day
  IF v_profile.last_login IS NULL OR v_profile.last_login < v_today THEN
    v_awarded_xp := public.internal_grant_xp(v_uid, v_daily_xp, 'daily_login', 'login_' || to_char(v_today, 'YYYY-MM-DD'));
    PERFORM set_config('codingmeal.bypass_profile_guard', 'on', true);
    UPDATE public.profiles SET last_login = v_today WHERE id = v_uid;
    PERFORM set_config('codingmeal.bypass_profile_guard', 'off', true);
  END IF;

  -- Streak reset check if user missed yesterday and had an active streak
  IF v_profile.last_activity_date IS NOT NULL AND v_profile.last_activity_date < (v_today - INTERVAL '1 day')::date AND v_profile.streak > 0 THEN
    PERFORM set_config('codingmeal.bypass_profile_guard', 'on', true);
    UPDATE public.profiles SET streak = 0 WHERE id = v_uid;
    PERFORM set_config('codingmeal.bypass_profile_guard', 'off', true);
  END IF;

  SELECT * INTO v_profile FROM public.profiles WHERE id = v_uid;

  RETURN jsonb_build_object(
    'streak', v_profile.streak,
    'daily_xp_awarded', v_awarded_xp,
    'total_xp', v_profile.total_xp,
    'level', v_profile.level
  );
END;
$$;

-- RPC 2: Submit Lesson & Quiz (Server-authoritative scoring, streak increment, quest & badge progress)
CREATE OR REPLACE FUNCTION public.submit_lesson_completion(
  p_lesson_id UUID,
  p_answers JSONB DEFAULT '[]'::jsonb
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_lesson public.lessons%ROWTYPE;
  v_questions JSONB;
  v_total_q INTEGER := 0;
  v_correct_q INTEGER := 0;
  v_i INTEGER;
  v_score INTEGER := 100;
  v_passed BOOLEAN := TRUE;
  v_xp_earned INTEGER := 0;
  v_today DATE := CURRENT_DATE;
  v_last_act DATE;
  v_current_streak INTEGER;
  v_total_lessons INTEGER;
  v_completed_lessons INTEGER;
  v_pct INTEGER;
  v_new_badges TEXT[];
  v_quest RECORD;
  v_daily_key TEXT := to_char(CURRENT_DATE, 'YYYY-MM-DD');
  v_weekly_key TEXT := to_char(CURRENT_DATE, 'IYYY-"W"IW');
  v_q_key TEXT;
  v_q_progress INTEGER;
BEGIN
  IF v_uid IS NULL OR NOT public.is_not_banned() THEN
    RAISE EXCEPTION 'Unauthorized or suspended account';
  END IF;

  SELECT * INTO v_lesson FROM public.lessons WHERE id = p_lesson_id AND published = TRUE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Lesson not found';
  END IF;

  -- Ensure enrollment exists
  INSERT INTO public.enrollments (user_id, course_id)
  VALUES (v_uid, v_lesson.course_id)
  ON CONFLICT (user_id, course_id) DO NOTHING;

  -- Server-side quiz grading
  v_questions := COALESCE(v_lesson.game_config->'questions', '[]'::jsonb);
  v_total_q := jsonb_array_length(v_questions);

  IF v_total_q > 0 THEN
    FOR v_i IN 0..(v_total_q - 1) LOOP
      IF (p_answers->>v_i)::integer = (v_questions->v_i->>'correctIndex')::integer THEN
        v_correct_q := v_correct_q + 1;
      END IF;
    END LOOP;
    v_score := ROUND((v_correct_q::numeric / v_total_q::numeric) * 100)::integer;
    v_passed := v_score >= 60;
  ELSE
    v_score := 100;
    v_passed := TRUE;
  END IF;

  -- Upsert progress
  INSERT INTO public.progress (user_id, lesson_id, completed, score, attempts, completed_at, updated_at)
  VALUES (v_uid, p_lesson_id, v_passed, v_score, 1, CASE WHEN v_passed THEN NOW() ELSE NULL END, NOW())
  ON CONFLICT (user_id, lesson_id) DO UPDATE SET
    completed = public.progress.completed OR EXCLUDED.completed,
    score = GREATEST(public.progress.score, EXCLUDED.score),
    attempts = public.progress.attempts + 1,
    completed_at = COALESCE(public.progress.completed_at, EXCLUDED.completed_at),
    updated_at = NOW();

  IF v_passed THEN
    -- Award lesson XP idempotently
    v_xp_earned := public.internal_grant_xp(v_uid, v_lesson.points, 'lesson_completed', 'lesson_' || p_lesson_id::text);

    -- Update learning streak
    SELECT last_activity_date, streak INTO v_last_act, v_current_streak FROM public.profiles WHERE id = v_uid;
    IF v_last_act IS NULL OR v_last_act < v_today THEN
      IF v_last_act = (v_today - INTERVAL '1 day')::date THEN
        v_current_streak := v_current_streak + 1;
      ELSE
        v_current_streak := 1;
      END IF;
      PERFORM set_config('codingmeal.bypass_profile_guard', 'on', true);
      UPDATE public.profiles SET streak = v_current_streak, last_activity_date = v_today WHERE id = v_uid;
      PERFORM set_config('codingmeal.bypass_profile_guard', 'off', true);
    END IF;

    -- Recalculate enrollment completion percentage
    SELECT COUNT(*) INTO v_total_lessons FROM public.lessons WHERE course_id = v_lesson.course_id AND published = TRUE;
    SELECT COUNT(*) INTO v_completed_lessons
    FROM public.progress p
    JOIN public.lessons l ON l.id = p.lesson_id
    WHERE p.user_id = v_uid AND l.course_id = v_lesson.course_id AND p.completed = TRUE;

    v_pct := CASE WHEN v_total_lessons > 0 THEN ROUND((v_completed_lessons::numeric / v_total_lessons::numeric) * 100)::integer ELSE 0 END;

    UPDATE public.enrollments
    SET
      completion_percentage = v_pct,
      completed_at = CASE WHEN v_pct >= 100 AND completed_at IS NULL THEN NOW() ELSE completed_at END
    WHERE user_id = v_uid AND course_id = v_lesson.course_id;

    -- Update daily quests & weekly missions
    FOR v_quest IN SELECT * FROM public.daily_quests WHERE active = TRUE LOOP
      v_q_key := CASE WHEN v_quest.period_type = 'weekly' THEN v_weekly_key ELSE v_daily_key END;

      IF v_quest.quest_type = 'complete_lesson'
        OR (v_quest.quest_type = 'quiz_80' AND v_score >= 80)
        OR v_quest.quest_type = 'earn_xp' THEN

        INSERT INTO public.quest_completions (user_id, quest_id, period_key, progress_count, completed, completed_at)
        VALUES (
          v_uid,
          v_quest.id,
          v_q_key,
          CASE WHEN v_quest.quest_type = 'earn_xp' THEN GREATEST(v_xp_earned, 10) ELSE 1 END,
          CASE WHEN (CASE WHEN v_quest.quest_type = 'earn_xp' THEN GREATEST(v_xp_earned, 10) ELSE 1 END) >= v_quest.target_count THEN TRUE ELSE FALSE END,
          CASE WHEN (CASE WHEN v_quest.quest_type = 'earn_xp' THEN GREATEST(v_xp_earned, 10) ELSE 1 END) >= v_quest.target_count THEN NOW() ELSE NULL END
        )
        ON CONFLICT (user_id, quest_id, period_key) DO UPDATE SET
          progress_count = LEAST(
            v_quest.target_count,
            public.quest_completions.progress_count + CASE WHEN v_quest.quest_type = 'earn_xp' THEN GREATEST(v_xp_earned, 10) ELSE 1 END
          ),
          completed = CASE
            WHEN public.quest_completions.completed THEN TRUE
            WHEN (public.quest_completions.progress_count + CASE WHEN v_quest.quest_type = 'earn_xp' THEN GREATEST(v_xp_earned, 10) ELSE 1 END) >= v_quest.target_count THEN TRUE
            ELSE FALSE
          END,
          completed_at = COALESCE(
            public.quest_completions.completed_at,
            CASE WHEN (public.quest_completions.progress_count + CASE WHEN v_quest.quest_type = 'earn_xp' THEN GREATEST(v_xp_earned, 10) ELSE 1 END) >= v_quest.target_count THEN NOW() ELSE NULL END
          )
        RETURNING progress_count INTO v_q_progress;

        IF v_q_progress >= v_quest.target_count THEN
          PERFORM public.internal_grant_xp(
            v_uid,
            v_quest.xp_reward,
            'quest_completed',
            'quest_' || v_quest.id::text || '_' || v_q_key
          );
        END IF;
      END IF;
    END LOOP;

    -- Award eligible badges
    v_new_badges := public.check_and_award_badges(v_uid);
  ELSE
    v_new_badges := '{}';
  END IF;

  RETURN jsonb_build_object(
    'passed', v_passed,
    'score', v_score,
    'correct_count', v_correct_q,
    'total_questions', v_total_q,
    'xp_earned', v_xp_earned,
    'new_badges', COALESCE(v_new_badges, '{}')
  );
END;
$$;

-- RPC 3: Admin manual award/deduct points
CREATE OR REPLACE FUNCTION public.award_points(
  p_target_user_id UUID,
  p_points INTEGER,
  p_activity TEXT DEFAULT 'admin_adjustment',
  p_reference_id TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_granted INTEGER;
  v_new_xp INTEGER;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Only administrators can manually adjust points';
  END IF;

  v_granted := public.internal_grant_xp(p_target_user_id, p_points, p_activity, p_reference_id);
  SELECT total_xp INTO v_new_xp FROM public.profiles WHERE id = p_target_user_id;

  INSERT INTO public.audit_logs (actor_id, action, target_type, target_id, details)
  VALUES (
    auth.uid(),
    'adjust_points',
    'profile',
    p_target_user_id::text,
    jsonb_build_object('points', p_points, 'activity', p_activity)
  );

  INSERT INTO public.notifications (user_id, title, message, type, link)
  VALUES (
    p_target_user_id,
    CASE WHEN p_points >= 0 THEN 'Bonus XP Awarded' ELSE 'XP Adjustment' END,
    'An administrator adjusted your XP by ' || p_points || ' (' || p_activity || ').',
    'xp',
    '/dashboard'
  );

  RETURN jsonb_build_object('granted', v_granted, 'total_xp', v_new_xp);
END;
$$;

-- RPC 4: Admin update user role or ban status
CREATE OR REPLACE FUNCTION public.admin_update_user(
  p_user_id UUID,
  p_role TEXT DEFAULT NULL,
  p_banned BOOLEAN DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Admin access required';
  END IF;

  IF p_user_id = auth.uid() AND p_banned = TRUE THEN
    RAISE EXCEPTION 'Administrators cannot ban their own account';
  END IF;

  PERFORM set_config('codingmeal.bypass_profile_guard', 'on', true);

  UPDATE public.profiles
  SET
    role = COALESCE(p_role, role),
    banned = COALESCE(p_banned, banned),
    updated_at = NOW()
  WHERE id = p_user_id;

  PERFORM set_config('codingmeal.bypass_profile_guard', 'off', true);

  INSERT INTO public.audit_logs (actor_id, action, target_type, target_id, details)
  VALUES (
    auth.uid(),
    'update_user_access',
    'profile',
    p_user_id::text,
    jsonb_build_object('role', p_role, 'banned', p_banned)
  );

  RETURN jsonb_build_object('success', TRUE);
END;
$$;

-- RPC 5: Leaderboard by period (weekly, monthly, all_time)
CREATE OR REPLACE FUNCTION public.get_leaderboard(
  p_period TEXT DEFAULT 'all_time',
  p_limit INTEGER DEFAULT 50
)
RETURNS TABLE (
  user_id UUID,
  username TEXT,
  name TEXT,
  avatar_url TEXT,
  level INTEGER,
  xp BIGINT,
  streak INTEGER,
  badge_count BIGINT,
  rank BIGINT
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_since TIMESTAMPTZ;
BEGIN
  IF p_period = 'weekly' THEN
    v_since := date_trunc('week', NOW());
  ELSIF p_period = 'monthly' THEN
    v_since := date_trunc('month', NOW());
  ELSE
    v_since := NULL;
  END IF;

  IF v_since IS NULL THEN
    RETURN QUERY
    SELECT
      p.id AS user_id,
      p.username,
      p.name,
      p.avatar_url,
      p.level,
      p.total_xp::bigint AS xp,
      p.streak,
      (SELECT COUNT(*) FROM public.user_badges ub WHERE ub.user_id = p.id) AS badge_count,
      ROW_NUMBER() OVER (ORDER BY p.total_xp DESC, p.streak DESC, p.created_at ASC) AS rank
    FROM public.profiles p
    WHERE p.leaderboard_opt_in = TRUE AND p.banned = FALSE
    ORDER BY p.total_xp DESC, p.streak DESC, p.created_at ASC
    LIMIT p_limit;
  ELSE
    RETURN QUERY
    SELECT
      p.id AS user_id,
      p.username,
      p.name,
      p.avatar_url,
      p.level,
      COALESCE(SUM(pl.points), 0)::bigint AS xp,
      p.streak,
      (SELECT COUNT(*) FROM public.user_badges ub WHERE ub.user_id = p.id) AS badge_count,
      ROW_NUMBER() OVER (ORDER BY COALESCE(SUM(pl.points), 0) DESC, p.total_xp DESC) AS rank
    FROM public.profiles p
    LEFT JOIN public.points_log pl ON pl.user_id = p.id AND pl.created_at >= v_since
    WHERE p.leaderboard_opt_in = TRUE AND p.banned = FALSE
    GROUP BY p.id
    ORDER BY xp DESC, p.total_xp DESC
    LIMIT p_limit;
  END IF;
END;
$$;

-- RPC 6: Student Dashboard Stats
CREATE OR REPLACE FUNCTION public.get_dashboard_stats()
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_profile public.profiles%ROWTYPE;
  v_enrolled_count INTEGER;
  v_completed_lessons INTEGER;
  v_badges_count INTEGER;
  v_weekly_activity JSONB;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT * INTO v_profile FROM public.profiles WHERE id = v_uid;
  SELECT COUNT(*) INTO v_enrolled_count FROM public.enrollments WHERE user_id = v_uid;
  SELECT COUNT(*) INTO v_completed_lessons FROM public.progress WHERE user_id = v_uid AND completed = TRUE;
  SELECT COUNT(*) INTO v_badges_count FROM public.user_badges WHERE user_id = v_uid;

  SELECT COALESCE(jsonb_agg(row_to_json(d)), '[]'::jsonb) INTO v_weekly_activity
  FROM (
    SELECT
      to_char(gs::date, 'Dy') AS day,
      to_char(gs::date, 'YYYY-MM-DD') AS date,
      COALESCE((
        SELECT SUM(points) FROM public.points_log pl
        WHERE pl.user_id = v_uid AND pl.created_at::date = gs::date
      ), 0) AS xp
    FROM generate_series(CURRENT_DATE - INTERVAL '6 days', CURRENT_DATE, INTERVAL '1 day') AS gs
    ORDER BY gs::date
  ) d;

  RETURN jsonb_build_object(
    'total_xp', COALESCE(v_profile.total_xp, 0),
    'streak', COALESCE(v_profile.streak, 0),
    'level', COALESCE(v_profile.level, 1),
    'enrolled_courses', COALESCE(v_enrolled_count, 0),
    'completed_lessons', COALESCE(v_completed_lessons, 0),
    'earned_badges', COALESCE(v_badges_count, 0),
    'weekly_activity', v_weekly_activity
  );
END;
$$;

-- RPC 7: Public Platform Stats (Aggregate counts only, no PII)
CREATE OR REPLACE FUNCTION public.get_public_platform_stats()
RETURNS JSONB
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT jsonb_build_object(
    'student_count', (SELECT COUNT(*) FROM public.profiles WHERE banned = FALSE),
    'course_count', (SELECT COUNT(*) FROM public.courses WHERE published = TRUE),
    'completed_lessons_count', (SELECT COUNT(*) FROM public.progress WHERE completed = TRUE)
  );
$$;

-- RPC 8: Admin Analytics (Monthly registrations, popular courses, XP distribution)
CREATE OR REPLACE FUNCTION public.get_admin_analytics()
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_monthly JSONB;
  v_popular_courses JSONB;
  v_overview JSONB;
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Admin access required';
  END IF;

  SELECT jsonb_build_object(
    'total_users', (SELECT COUNT(*) FROM public.profiles),
    'active_students', (SELECT COUNT(*) FROM public.profiles WHERE role = 'student' AND banned = FALSE),
    'total_courses', (SELECT COUNT(*) FROM public.courses),
    'published_lessons', (SELECT COUNT(*) FROM public.lessons WHERE published = TRUE),
    'total_enrollments', (SELECT COUNT(*) FROM public.enrollments),
    'avg_completion', (SELECT COALESCE(ROUND(AVG(completion_percentage)), 0) FROM public.enrollments),
    'total_xp_awarded', (SELECT COALESCE(SUM(total_xp), 0) FROM public.profiles),
    'active_events', (SELECT COUNT(*) FROM public.events WHERE published = TRUE AND end_date >= NOW())
  ) INTO v_overview;

  SELECT COALESCE(jsonb_agg(row_to_json(m)), '[]'::jsonb) INTO v_monthly
  FROM (
    SELECT
      to_char(gs, 'Mon') AS month,
      (SELECT COUNT(*) FROM public.profiles p WHERE date_trunc('month', p.created_at) = gs) AS registrations,
      (SELECT COUNT(*) FROM public.enrollments e WHERE date_trunc('month', e.enrolled_at) = gs) AS enrollments
    FROM generate_series(date_trunc('month', NOW()) - INTERVAL '5 months', date_trunc('month', NOW()), INTERVAL '1 month') AS gs
    ORDER BY gs
  ) m;

  SELECT COALESCE(jsonb_agg(row_to_json(c)), '[]'::jsonb) INTO v_popular_courses
  FROM (
    SELECT
      co.title,
      co.subject,
      COUNT(e.id) AS enrollments,
      COALESCE(ROUND(AVG(e.completion_percentage)), 0) AS avg_completion
    FROM public.courses co
    LEFT JOIN public.enrollments e ON e.course_id = co.id
    GROUP BY co.id
    ORDER BY enrollments DESC
    LIMIT 6
  ) c;

  RETURN jsonb_build_object(
    'overview', v_overview,
    'monthly_trends', v_monthly,
    'popular_courses', v_popular_courses
  );
END;
$$;

-- RPC 9: Submit Playground Challenge
CREATE OR REPLACE FUNCTION public.submit_playground_challenge(
  p_challenge_id TEXT,
  p_language TEXT,
  p_code TEXT,
  p_passed BOOLEAN
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_xp INTEGER := 0;
BEGIN
  IF v_uid IS NULL OR NOT public.is_not_banned() THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  INSERT INTO public.playground_saves (user_id, challenge_id, language, code, passed, updated_at)
  VALUES (v_uid, p_challenge_id, p_language, p_code, p_passed, NOW())
  ON CONFLICT (user_id, challenge_id) DO UPDATE SET
    code = EXCLUDED.code,
    passed = public.playground_saves.passed OR EXCLUDED.passed,
    updated_at = NOW();

  IF p_passed THEN
    v_xp := public.internal_grant_xp(v_uid, 20, 'playground_challenge', 'challenge_' || p_challenge_id);
  END IF;

  RETURN jsonb_build_object('saved', TRUE, 'xp_earned', v_xp);
END;
$$;

-- RPC 10: Teacher/Admin Project Review
CREATE OR REPLACE FUNCTION public.review_project_submission(
  p_submission_id UUID,
  p_status TEXT,
  p_score INTEGER,
  p_feedback TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_sub public.project_submissions%ROWTYPE;
  v_proj public.projects%ROWTYPE;
  v_xp INTEGER := 0;
BEGIN
  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Teacher or Admin role required';
  END IF;

  SELECT * INTO v_sub FROM public.project_submissions WHERE id = p_submission_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Submission not found';
  END IF;
  SELECT * INTO v_proj FROM public.projects WHERE id = v_sub.project_id;

  UPDATE public.project_submissions
  SET
    status = p_status,
    score = p_score,
    teacher_feedback = p_feedback,
    reviewed_by = auth.uid(),
    reviewed_at = NOW()
  WHERE id = p_submission_id;

  IF p_status = 'approved' THEN
    v_xp := public.internal_grant_xp(v_sub.user_id, v_proj.xp_reward, 'project_approved', 'project_' || v_sub.project_id::text);
    PERFORM public.check_and_award_badges(v_sub.user_id);
  END IF;

  INSERT INTO public.notifications (user_id, title, message, type, link)
  VALUES (
    v_sub.user_id,
    'Project Review: ' || v_proj.title,
    'Status: ' || initcap(p_status) || ' (Score: ' || p_score || '/100). ' || COALESCE(p_feedback, ''),
    'feedback',
    '/projects'
  );

  RETURN jsonb_build_object('success', TRUE, 'xp_awarded', v_xp);
END;
$$;

-- RPC 11: Teacher/Admin Event Submission Review & Winner Declaration
CREATE OR REPLACE FUNCTION public.review_event_submission(
  p_submission_id UUID,
  p_status TEXT,
  p_score INTEGER,
  p_is_winner BOOLEAN DEFAULT FALSE
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_sub public.event_submissions%ROWTYPE;
  v_evt public.events%ROWTYPE;
  v_xp INTEGER := 0;
BEGIN
  IF NOT public.is_teacher_or_admin() THEN
    RAISE EXCEPTION 'Teacher or Admin role required';
  END IF;

  SELECT * INTO v_sub FROM public.event_submissions WHERE id = p_submission_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Submission not found';
  END IF;
  SELECT * INTO v_evt FROM public.events WHERE id = v_sub.event_id;

  UPDATE public.event_submissions
  SET
    status = CASE WHEN p_is_winner THEN 'winner' ELSE p_status END,
    score = p_score,
    is_winner = p_is_winner
  WHERE id = p_submission_id;

  IF p_is_winner OR p_status = 'approved' THEN
    v_xp := public.internal_grant_xp(
      v_sub.user_id,
      CASE WHEN p_is_winner THEN v_evt.reward_points ELSE ROUND(v_evt.reward_points * 0.4)::integer END,
      'event_reward',
      'event_' || v_sub.event_id::text
    );
  END IF;

  INSERT INTO public.notifications (user_id, title, message, type, link)
  VALUES (
    v_sub.user_id,
    'Event Results: ' || v_evt.title,
    CASE WHEN p_is_winner THEN 'Congratulations! You placed as a winner!' ELSE 'Your submission was reviewed (' || p_status || ').' END,
    'event',
    '/events'
  );

  RETURN jsonb_build_object('success', TRUE, 'xp_awarded', v_xp);
END;
$$;

-- RPC 12: Toggle Discussion Upvote
CREATE OR REPLACE FUNCTION public.toggle_discussion_upvote(p_discussion_id UUID)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_exists BOOLEAN;
BEGIN
  IF v_uid IS NULL OR NOT public.is_not_banned() THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  SELECT EXISTS(SELECT 1 FROM public.discussion_upvotes WHERE discussion_id = p_discussion_id AND user_id = v_uid) INTO v_exists;

  IF v_exists THEN
    DELETE FROM public.discussion_upvotes WHERE discussion_id = p_discussion_id AND user_id = v_uid;
    UPDATE public.discussions SET upvotes = GREATEST(0, upvotes - 1) WHERE id = p_discussion_id;
    RETURN FALSE;
  ELSE
    INSERT INTO public.discussion_upvotes (discussion_id, user_id) VALUES (p_discussion_id, v_uid);
    UPDATE public.discussions SET upvotes = upvotes + 1 WHERE id = p_discussion_id;
    RETURN TRUE;
  END IF;
END;
$$;

-- ==========================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ==========================================
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.enrollments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.points_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_registrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learning_paths ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learning_path_courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.project_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_quests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quest_completions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookmarks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.site_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.discussions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.discussion_comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.discussion_upvotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.playground_saves ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leaderboard_snapshots ENABLE ROW LEVEL SECURITY;

-- Profiles Policies
DROP POLICY IF EXISTS "Public profiles readable" ON public.profiles;
CREATE POLICY "Public profiles readable" ON public.profiles FOR SELECT
  USING (profile_public = TRUE OR auth.uid() = id OR public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Users update own profile" ON public.profiles;
CREATE POLICY "Users update own profile" ON public.profiles FOR UPDATE
  USING (auth.uid() = id OR public.is_admin())
  WITH CHECK (auth.uid() = id OR public.is_admin());

-- Courses & Lessons Policies
DROP POLICY IF EXISTS "Published courses readable" ON public.courses;
CREATE POLICY "Published courses readable" ON public.courses FOR SELECT
  USING (published = TRUE OR public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Teachers and admins insert courses" ON public.courses;
CREATE POLICY "Teachers and admins insert courses" ON public.courses FOR INSERT
  WITH CHECK (public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Teachers edit own or admins edit all courses" ON public.courses;
CREATE POLICY "Teachers edit own or admins edit all courses" ON public.courses FOR UPDATE
  USING (public.is_admin() OR (public.is_teacher_or_admin() AND created_by = auth.uid()));
DROP POLICY IF EXISTS "Admins delete courses" ON public.courses;
CREATE POLICY "Admins delete courses" ON public.courses FOR DELETE
  USING (public.is_admin() OR (public.is_teacher_or_admin() AND created_by = auth.uid()));

DROP POLICY IF EXISTS "Published lessons readable" ON public.lessons;
CREATE POLICY "Published lessons readable" ON public.lessons FOR SELECT
  USING (
    (published = TRUE AND EXISTS (SELECT 1 FROM public.courses c WHERE c.id = course_id AND c.published = TRUE))
    OR public.is_teacher_or_admin()
  );
DROP POLICY IF EXISTS "Teachers and admins manage lessons" ON public.lessons;
CREATE POLICY "Teachers and admins manage lessons" ON public.lessons FOR ALL
  USING (public.is_teacher_or_admin())
  WITH CHECK (public.is_teacher_or_admin());

-- Progress & Enrollments Policies
DROP POLICY IF EXISTS "Users read own progress" ON public.progress;
CREATE POLICY "Users read own progress" ON public.progress FOR SELECT
  USING (auth.uid() = user_id OR public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Users read own enrollments" ON public.enrollments;
CREATE POLICY "Users read own enrollments" ON public.enrollments FOR SELECT
  USING (auth.uid() = user_id OR public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Users enroll themselves" ON public.enrollments;
CREATE POLICY "Users enroll themselves" ON public.enrollments FOR INSERT
  WITH CHECK (auth.uid() = user_id AND public.is_not_banned());

-- Points Log
DROP POLICY IF EXISTS "Users read own points log" ON public.points_log;
CREATE POLICY "Users read own points log" ON public.points_log FOR SELECT
  USING (auth.uid() = user_id OR public.is_admin());

-- Events, Registrations & Submissions
DROP POLICY IF EXISTS "Published events readable" ON public.events;
CREATE POLICY "Published events readable" ON public.events FOR SELECT
  USING (published = TRUE OR public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Teachers and admins manage events" ON public.events;
CREATE POLICY "Teachers and admins manage events" ON public.events FOR ALL
  USING (public.is_teacher_or_admin())
  WITH CHECK (public.is_teacher_or_admin());

DROP POLICY IF EXISTS "Users read own event registrations" ON public.event_registrations;
CREATE POLICY "Users read own event registrations" ON public.event_registrations FOR SELECT
  USING (auth.uid() = user_id OR public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Users register for events" ON public.event_registrations;
CREATE POLICY "Users register for events" ON public.event_registrations FOR INSERT
  WITH CHECK (auth.uid() = user_id AND public.is_not_banned());

DROP POLICY IF EXISTS "Read own or winner event submissions" ON public.event_submissions;
CREATE POLICY "Read own or winner event submissions" ON public.event_submissions FOR SELECT
  USING (auth.uid() = user_id OR is_winner = TRUE OR public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Users submit event work" ON public.event_submissions;
CREATE POLICY "Users submit event work" ON public.event_submissions FOR INSERT
  WITH CHECK (auth.uid() = user_id AND public.is_not_banned());

-- Badges & User Badges
DROP POLICY IF EXISTS "Badges publicly readable" ON public.badges;
CREATE POLICY "Badges publicly readable" ON public.badges FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Admins manage badges" ON public.badges;
CREATE POLICY "Admins manage badges" ON public.badges FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "User badges publicly readable" ON public.user_badges;
CREATE POLICY "User badges publicly readable" ON public.user_badges FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Admins manage user badges" ON public.user_badges;
CREATE POLICY "Admins manage user badges" ON public.user_badges FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Learning Paths
DROP POLICY IF EXISTS "Published paths readable" ON public.learning_paths;
CREATE POLICY "Published paths readable" ON public.learning_paths FOR SELECT
  USING (published = TRUE OR public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Admins manage paths" ON public.learning_paths;
CREATE POLICY "Admins manage paths" ON public.learning_paths FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Path courses readable" ON public.learning_path_courses;
CREATE POLICY "Path courses readable" ON public.learning_path_courses FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Admins manage path courses" ON public.learning_path_courses;
CREATE POLICY "Admins manage path courses" ON public.learning_path_courses FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- Projects & Submissions
DROP POLICY IF EXISTS "Published projects readable" ON public.projects;
CREATE POLICY "Published projects readable" ON public.projects FOR SELECT
  USING (published = TRUE OR public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Teachers and admins manage projects" ON public.projects;
CREATE POLICY "Teachers and admins manage projects" ON public.projects FOR ALL
  USING (public.is_teacher_or_admin()) WITH CHECK (public.is_teacher_or_admin());

DROP POLICY IF EXISTS "Read own or approved project submissions" ON public.project_submissions;
CREATE POLICY "Read own or approved project submissions" ON public.project_submissions FOR SELECT
  USING (auth.uid() = user_id OR status = 'approved' OR public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Users submit projects" ON public.project_submissions;
CREATE POLICY "Users submit projects" ON public.project_submissions FOR INSERT
  WITH CHECK (auth.uid() = user_id AND public.is_not_banned());

-- Quests & Completions
DROP POLICY IF EXISTS "Quests readable" ON public.daily_quests;
CREATE POLICY "Quests readable" ON public.daily_quests FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Admins manage quests" ON public.daily_quests;
CREATE POLICY "Admins manage quests" ON public.daily_quests FOR ALL USING (public.is_admin()) WITH CHECK (public.is_admin());
DROP POLICY IF EXISTS "Users read own quest completions" ON public.quest_completions;
CREATE POLICY "Users read own quest completions" ON public.quest_completions FOR SELECT
  USING (auth.uid() = user_id);

-- Notifications & Bookmarks
DROP POLICY IF EXISTS "Users manage own notifications" ON public.notifications;
CREATE POLICY "Users manage own notifications" ON public.notifications FOR ALL
  USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
DROP POLICY IF EXISTS "Users manage own bookmarks" ON public.bookmarks;
CREATE POLICY "Users manage own bookmarks" ON public.bookmarks FOR ALL
  USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- Announcements
DROP POLICY IF EXISTS "Announcements readable" ON public.announcements;
CREATE POLICY "Announcements readable" ON public.announcements FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Teachers and admins post announcements" ON public.announcements;
CREATE POLICY "Teachers and admins post announcements" ON public.announcements FOR ALL
  USING (public.is_teacher_or_admin()) WITH CHECK (public.is_teacher_or_admin());

-- Feedback
DROP POLICY IF EXISTS "Users read own feedback" ON public.feedback;
CREATE POLICY "Users read own feedback" ON public.feedback FOR SELECT
  USING (auth.uid() = user_id OR public.is_admin());
DROP POLICY IF EXISTS "Users submit feedback" ON public.feedback;
CREATE POLICY "Users submit feedback" ON public.feedback FOR INSERT
  WITH CHECK (auth.uid() = user_id AND public.is_not_banned());
DROP POLICY IF EXISTS "Admins update feedback" ON public.feedback;
CREATE POLICY "Admins update feedback" ON public.feedback FOR UPDATE
  USING (public.is_admin());

-- Audit Logs (Admin only)
DROP POLICY IF EXISTS "Admins read audit logs" ON public.audit_logs;
CREATE POLICY "Admins read audit logs" ON public.audit_logs FOR SELECT USING (public.is_admin());

-- User Settings & Site Settings
DROP POLICY IF EXISTS "Users manage own settings" ON public.user_settings;
CREATE POLICY "Users manage own settings" ON public.user_settings FOR ALL
  USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
DROP POLICY IF EXISTS "Site settings readable" ON public.site_settings;
CREATE POLICY "Site settings readable" ON public.site_settings FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Admins update site settings" ON public.site_settings;
CREATE POLICY "Admins update site settings" ON public.site_settings FOR UPDATE USING (public.is_admin());

-- Community Discussions
DROP POLICY IF EXISTS "Discussions readable" ON public.discussions;
CREATE POLICY "Discussions readable" ON public.discussions FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Users create discussions" ON public.discussions;
CREATE POLICY "Users create discussions" ON public.discussions FOR INSERT
  WITH CHECK (auth.uid() = author_id AND public.is_not_banned());
DROP POLICY IF EXISTS "Authors or moderators update discussions" ON public.discussions;
CREATE POLICY "Authors or moderators update discussions" ON public.discussions FOR UPDATE
  USING (auth.uid() = author_id OR public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Authors or moderators delete discussions" ON public.discussions;
CREATE POLICY "Authors or moderators delete discussions" ON public.discussions FOR DELETE
  USING (auth.uid() = author_id OR public.is_teacher_or_admin());

DROP POLICY IF EXISTS "Comments readable" ON public.discussion_comments;
CREATE POLICY "Comments readable" ON public.discussion_comments FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Users create comments" ON public.discussion_comments;
CREATE POLICY "Users create comments" ON public.discussion_comments FOR INSERT
  WITH CHECK (auth.uid() = author_id AND public.is_not_banned());
DROP POLICY IF EXISTS "Moderators or authors update comments" ON public.discussion_comments;
CREATE POLICY "Moderators or authors update comments" ON public.discussion_comments FOR UPDATE
  USING (auth.uid() = author_id OR public.is_teacher_or_admin());
DROP POLICY IF EXISTS "Moderators or authors delete comments" ON public.discussion_comments;
CREATE POLICY "Moderators or authors delete comments" ON public.discussion_comments FOR DELETE
  USING (auth.uid() = author_id OR public.is_teacher_or_admin());

DROP POLICY IF EXISTS "Upvotes readable" ON public.discussion_upvotes;
CREATE POLICY "Upvotes readable" ON public.discussion_upvotes FOR SELECT USING (TRUE);
DROP POLICY IF EXISTS "Users manage own upvotes" ON public.discussion_upvotes;
CREATE POLICY "Users manage own upvotes" ON public.discussion_upvotes FOR ALL
  USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- Playground Saves & Snapshots
DROP POLICY IF EXISTS "Users manage own playground saves" ON public.playground_saves;
CREATE POLICY "Users manage own playground saves" ON public.playground_saves FOR ALL
  USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
DROP POLICY IF EXISTS "Snapshots readable" ON public.leaderboard_snapshots;
CREATE POLICY "Snapshots readable" ON public.leaderboard_snapshots FOR SELECT USING (TRUE);

-- Explicit Grants
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT ON public.courses, public.lessons, public.badges, public.user_badges, public.learning_paths, public.learning_path_courses, public.events, public.projects, public.announcements, public.site_settings, public.discussions, public.discussion_comments, public.daily_quests, public.leaderboard_snapshots TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.enrollments, public.progress, public.notifications, public.bookmarks, public.feedback, public.user_settings, public.event_registrations, public.event_submissions, public.project_submissions, public.discussions, public.discussion_comments, public.discussion_upvotes, public.playground_saves TO authenticated;
GRANT SELECT, UPDATE ON public.profiles TO authenticated;
GRANT SELECT ON public.points_log, public.quest_completions, public.audit_logs TO authenticated;
GRANT ALL ON public.courses, public.lessons, public.events, public.projects, public.badges, public.user_badges, public.learning_paths, public.learning_path_courses, public.daily_quests, public.announcements, public.site_settings TO authenticated;

-- Storage Bucket for Avatars & Course Thumbnails (run safely if storage schema exists)
INSERT INTO storage.buckets (id, name, public)
VALUES ('codingmeal-media', 'codingmeal-media', TRUE)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Public read codingmeal media" ON storage.objects;
CREATE POLICY "Public read codingmeal media" ON storage.objects FOR SELECT
  USING (bucket_id = 'codingmeal-media');
DROP POLICY IF EXISTS "Authenticated upload codingmeal media" ON storage.objects;
CREATE POLICY "Authenticated upload codingmeal media" ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'codingmeal-media' AND auth.uid() IS NOT NULL);
DROP POLICY IF EXISTS "Users update own media" ON storage.objects;
CREATE POLICY "Users update own media" ON storage.objects FOR UPDATE
  USING (bucket_id = 'codingmeal-media' AND auth.uid() = owner);

-- Helper RPC: Ensure authenticated user has a profile row and sync initial admin email
CREATE OR REPLACE FUNCTION public.ensure_my_profile()
RETURNS public.profiles
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_user RECORD;
  v_name TEXT;
  v_base_username TEXT;
  v_username TEXT;
  v_counter INTEGER := 0;
  v_role TEXT;
  v_profile public.profiles%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT id, email, raw_user_meta_data INTO v_user
  FROM auth.users
  WHERE id = v_uid;

  IF v_user.id IS NULL THEN
    RAISE EXCEPTION 'Auth user not found';
  END IF;

  PERFORM set_config('codingmeal.bypass_profile_guard', 'on', true);

  v_name := COALESCE(NULLIF(TRIM(v_user.raw_user_meta_data->>'name'), ''), split_part(v_user.email, '@', 1));
  v_base_username := regexp_replace(lower(COALESCE(NULLIF(TRIM(v_user.raw_user_meta_data->>'username'), ''), split_part(v_user.email, '@', 1))), '[^a-z0-9_]', '', 'g');
  IF length(v_base_username) < 3 THEN
    v_base_username := 'coder_' || substr(replace(v_user.id::text, '-', ''), 1, 6);
  END IF;

  v_username := v_base_username;
  WHILE EXISTS (SELECT 1 FROM public.profiles WHERE username = v_username AND id <> v_user.id) LOOP
    v_counter := v_counter + 1;
    v_username := v_base_username || '_' || v_counter::text;
  END LOOP;

  IF lower(v_user.email) = 'sahil.hussain.div@gmail.com' THEN
    v_role := 'admin';
  ELSE
    v_role := 'student';
  END IF;

  INSERT INTO public.profiles (id, name, email, username, role)
  VALUES (v_user.id, v_name, v_user.email, v_username, v_role)
  ON CONFLICT (id) DO UPDATE SET
    email = COALESCE(NULLIF(public.profiles.email, ''), EXCLUDED.email),
    name = COALESCE(NULLIF(public.profiles.name, ''), EXCLUDED.name),
    username = COALESCE(NULLIF(public.profiles.username, ''), EXCLUDED.username),
    role = CASE WHEN lower(v_user.email) = 'sahil.hussain.div@gmail.com' THEN 'admin' ELSE public.profiles.role END,
    banned = CASE WHEN lower(v_user.email) = 'sahil.hussain.div@gmail.com' THEN FALSE ELSE public.profiles.banned END,
    updated_at = NOW();

  INSERT INTO public.user_settings (user_id)
  VALUES (v_user.id)
  ON CONFLICT (user_id) DO NOTHING;

  SELECT * INTO v_profile FROM public.profiles WHERE id = v_user.id;
  RETURN v_profile;
END;
$$;

GRANT EXECUTE ON FUNCTION public.ensure_my_profile() TO authenticated;

-- Backfill profiles for any auth.users created before this schema was installed
-- and ensure sahil.hussain.div@gmail.com always holds the admin role
DO $$
DECLARE
  u RECORD;
  v_name TEXT;
  v_base_username TEXT;
  v_username TEXT;
  v_counter INTEGER;
  v_role TEXT;
BEGIN
  PERFORM set_config('codingmeal.bypass_profile_guard', 'on', true);

  FOR u IN SELECT id, email, raw_user_meta_data FROM auth.users LOOP
    v_name := COALESCE(NULLIF(TRIM(u.raw_user_meta_data->>'name'), ''), split_part(u.email, '@', 1));
    v_base_username := regexp_replace(lower(COALESCE(NULLIF(TRIM(u.raw_user_meta_data->>'username'), ''), split_part(u.email, '@', 1))), '[^a-z0-9_]', '', 'g');
    IF length(v_base_username) < 3 THEN
      v_base_username := 'coder_' || substr(replace(u.id::text, '-', ''), 1, 6);
    END IF;

    v_username := v_base_username;
    v_counter := 0;
    WHILE EXISTS (SELECT 1 FROM public.profiles WHERE username = v_username AND id <> u.id) LOOP
      v_counter := v_counter + 1;
      v_username := v_base_username || '_' || v_counter::text;
    END LOOP;

    IF lower(u.email) = 'sahil.hussain.div@gmail.com' THEN
      v_role := 'admin';
    ELSE
      v_role := 'student';
    END IF;

    INSERT INTO public.profiles (id, name, email, username, role)
    VALUES (u.id, v_name, u.email, v_username, v_role)
    ON CONFLICT (id) DO UPDATE SET
      email = COALESCE(NULLIF(public.profiles.email, ''), EXCLUDED.email),
      name = COALESCE(NULLIF(public.profiles.name, ''), EXCLUDED.name),
      username = COALESCE(NULLIF(public.profiles.username, ''), EXCLUDED.username),
      role = CASE WHEN lower(u.email) = 'sahil.hussain.div@gmail.com' THEN 'admin' ELSE public.profiles.role END,
      banned = CASE WHEN lower(u.email) = 'sahil.hussain.div@gmail.com' THEN FALSE ELSE public.profiles.banned END,
      updated_at = NOW();

    INSERT INTO public.user_settings (user_id)
    VALUES (u.id)
    ON CONFLICT (user_id) DO NOTHING;
  END LOOP;
END $$;

-- ==========================================
-- PART 3: SEED DATA
-- ==========================================
-- CODINGMEAL Demo Curriculum & Seed Data
-- Clearly labeled demonstration catalog for courses, lessons, quizzes, paths, projects, badges, quests, and events.
-- Does NOT create fake registered users or fake live user statistics.

-- 1. Badges
INSERT INTO public.badges (name, slug, description, icon, criteria_type, criteria_value, xp_bonus) VALUES
  ('First Steps', 'first-steps', 'Complete your very first coding lesson on CODINGMEAL.', 'Footprints', 'lessons_completed', '1', 25),
  ('HTML Hero', 'html-hero', 'Complete 100% of the HTML5 Foundations course.', 'FileCode2', 'course_subject_HTML', '1', 50),
  ('CSS Master', 'css-master', 'Complete 100% of the Modern CSS Mastery course.', 'Palette', 'course_subject_CSS', '1', 50),
  ('JavaScript Explorer', 'javascript-explorer', 'Complete 100% of the JavaScript Explorer course.', 'Terminal', 'course_subject_JavaScript', '1', 75),
  ('Quiz Champion', 'quiz-champion', 'Score 90% or higher on 3 lesson quizzes.', 'Trophy', 'quiz_excellence', '3', 60),
  ('Project Builder', 'project-builder', 'Have your first real-world project approved by a teacher.', 'Hammer', 'projects_approved', '1', 100),
  ('Seven Day Streak', 'seven-day-streak', 'Maintain a 7-day daily learning streak.', 'Flame', 'streak_days', '7', 120),
  ('Coding Legend', 'coding-legend', 'Reach 2,000 total XP and achieve Legend status.', 'Crown', 'total_xp', '2000', 150)
ON CONFLICT (slug) DO NOTHING;

-- 2. Daily Quests & Weekly Missions
INSERT INTO public.daily_quests (title, description, quest_type, target_count, xp_reward, period_type, active) VALUES
  ('Daily Lesson Sprint', 'Complete 1 lesson today to keep momentum.', 'complete_lesson', 1, 20, 'daily', TRUE),
  ('Sharp Mind', 'Score at least 80% on any lesson quiz today.', 'quiz_80', 1, 30, 'daily', TRUE),
  ('Weekly Deep Dive', 'Finish 5 lessons across any course this week.', 'complete_lesson', 5, 100, 'weekly', TRUE),
  ('Weekly XP Target', 'Earn 150 XP through lessons or challenges this week.', 'earn_xp', 150, 75, 'weekly', TRUE)
ON CONFLICT DO NOTHING;

-- 3. Beginner Starter Courses
INSERT INTO public.courses (id, title, slug, description, subject, level, thumbnail_url, duration, learning_outcomes, published, featured)
VALUES
  (
    '11111111-1111-4111-8111-111111111101',
    'HTML Basics for Beginners',
    'html5-semantic-foundations',
    'Start from zero. Learn how web pages work using simple headings, paragraphs, links, images, and forms.',
    'HTML',
    'Beginner',
    '/src/assets/images/course_html_foundations_1796197362888.jpg',
    '2 hours',
    ARRAY['Write your very first HTML page from scratch', 'Add headings, paragraphs, links, and images', 'Create clean, beginner-friendly web forms'],
    TRUE,
    TRUE
  ),
  (
    '11111111-1111-4111-8111-111111111102',
    'CSS Basics: Styling & Layouts',
    'modern-css-layout-mastery',
    'Make websites look clean and modern using easy colors, fonts, spacing, and Flexbox alignment.',
    'CSS',
    'Beginner',
    '/src/assets/images/course_css_mastery_1796197362933.jpg',
    '2.5 hours',
    ARRAY['Style text, colors, borders, and rounded cards', 'Understand padding, margin, and the CSS Box Model', 'Align navigation bars easily with Flexbox'],
    TRUE,
    TRUE
  ),
  (
    '11111111-1111-4111-8111-111111111103',
    'JavaScript Basics: Step by Step',
    'javascript-explorer',
    'Learn variables, simple conditions, loops, and button clicks to make your pages interactive.',
    'JavaScript',
    'Beginner',
    '/src/assets/images/course_js_explorer_1796197363267.jpg',
    '3 hours',
    ARRAY['Store text and numbers using let and const', 'Write easy reusable functions', 'Respond to button clicks on a web page'],
    TRUE,
    TRUE
  ),
  (
    '11111111-1111-4111-8111-111111111104',
    'Python Basics: Your First Code',
    'python-programming-data-logic',
    'Gentle introduction to Python syntax, printing messages, lists, loops, and simple functions.',
    'Python',
    'Beginner',
    '/src/assets/images/course_python_data_1796197363883.jpg',
    '3 hours',
    ARRAY['Print output and work with strings and numbers', 'Store items cleanly in Python lists', 'Write simple loops and helper functions'],
    TRUE,
    TRUE
  ),
  (
    '11111111-1111-4111-8111-111111111105',
    'Git & GitHub Basics',
    'git-github-basics',
    'Save your code safely, track changes with commits, and publish your projects on GitHub.',
    'Git',
    'Beginner',
    '/src/assets/images/hero_codingmeal_studio_1796197362058.jpg',
    '1.5 hours',
    ARRAY['Initialize a Git repository and save commits', 'Push code to GitHub cleanly', 'Work with branches without breaking main'],
    TRUE,
    FALSE
  ),
  (
    '11111111-1111-4111-8111-111111111106',
    'SQL Basics: Reading Data',
    'sql-basics-reading-data',
    'Learn how databases store tables and how to query them using simple SELECT, WHERE, and ORDER BY.',
    'SQL',
    'Beginner',
    '/src/assets/images/course_python_data_1796197363883.jpg',
    '2 hours',
    ARRAY['Understand rows, columns, and database tables', 'Read records with SELECT and filter with WHERE', 'Sort results cleanly with ORDER BY'],
    TRUE,
    FALSE
  )
ON CONFLICT (slug) DO NOTHING;

-- 4. Beginner Lessons & Quizzes
INSERT INTO public.lessons (course_id, title, slug, text_content, game_type, game_config, order_index, points, published) VALUES
  (
    '11111111-1111-4111-8111-111111111101',
    'Your First HTML Page',
    'your-first-html-page',
    E'### What is HTML?\n\nHTML stands for HyperText Markup Language. It gives every web page its structure using simple tags wrapped in angle brackets like `<h1>` and `<p>`.\n\n```html\n<h1>Hello, World!</h1>\n<p>This is my very first web page.</p>\n<button>Click Me</button>\n```',
    'quiz',
    '{"questions":[{"question":"Which HTML tag creates the largest main heading?","options":["<p>","<h1>","<h6>","<title>"],"correctIndex":1,"explanation":"<h1> defines the primary top-level heading visible on the page."},{"question":"Which tag is used for a regular paragraph of text?","options":["<para>","<text>","<p>","<div>"],"correctIndex":2,"explanation":"The <p> tag stands for paragraph."}]}'::jsonb,
    1,
    25,
    TRUE
  ),
  (
    '11111111-1111-4111-8111-111111111101',
    'Links, Images & Lists',
    'links-images-lists',
    E'### Connecting Pages and Media\n\nUse `<a href="...">` for links and `<img src="..." alt="..." />` for images.\n\n```html\n<a href="https://codingmeal.pages.dev">Visit CODINGMEAL</a>\n<ul>\n  <li>HTML</li>\n  <li>CSS</li>\n</ul>\n```',
    'quiz',
    '{"questions":[{"question":"Which attribute tells an <a> link where to go?","options":["src","href","alt","link"],"correctIndex":1,"explanation":"href specifies the destination URL of a link."}]}'::jsonb,
    2,
    25,
    TRUE
  ),
  (
    '11111111-1111-4111-8111-111111111102',
    'Colors, Fonts & Basic Selectors',
    'colors-fonts-selectors',
    E'### Styling Elements with CSS\n\nCSS controls how HTML looks. Pick an element or class, then set properties like `color`, `background-color`, and `font-size`.',
    'quiz',
    '{"questions":[{"question":"Which CSS property changes the text color of an element?","options":["text-color","font-color","color","background-color"],"correctIndex":2,"explanation":"Use color to style foreground text."}]}'::jsonb,
    1,
    25,
    TRUE
  ),
  (
    '11111111-1111-4111-8111-111111111102',
    'Easy Row Alignment with Flexbox',
    'flexbox-alignment-fundamentals',
    E'### Aligning Items in One Line\n\nAdd `display: flex` to line items up horizontally, then use `gap` and `align-items: center`.',
    'quiz',
    '{"questions":[{"question":"Which CSS declaration turns a container into a Flexbox layout?","options":["layout: flex","display: flex","position: flex","flex: true"],"correctIndex":1,"explanation":"display: flex enables Flexbox on the parent container."}]}'::jsonb,
    2,
    30,
    TRUE
  ),
  (
    '11111111-1111-4111-8111-111111111103',
    'Variables: let & const',
    'variables-let-const',
    E'### Storing Data in Memory\n\nUse `const` for values that stay the same, and `let` for values that change (like a score).',
    'quiz',
    '{"questions":[{"question":"Which keyword should you use when a variable value will NOT be reassigned?","options":["var","let","const","static"],"correctIndex":2,"explanation":"const prevents accidental reassignment and makes code clearer."}]}'::jsonb,
    1,
    25,
    TRUE
  ),
  (
    '11111111-1111-4111-8111-111111111104',
    'Printing & Variables in Python',
    'printing-variables-python',
    E'### Clean, Readable Syntax\n\nPython does not need semicolons or curly braces. Use `print()` to display output.',
    'quiz',
    '{"questions":[{"question":"Which built-in Python function displays text on the screen?","options":["echo()","console.log()","print()","write()"],"correctIndex":2,"explanation":"print() outputs values to the standard console."}]}'::jsonb,
    1,
    25,
    TRUE
  ),
  (
    '11111111-1111-4111-8111-111111111105',
    'First Commit & Push',
    'first-commit-and-push',
    E'### Saving Your Code History\n\nGit takes snapshots of your project called commits.\n\n```bash\ngit init\ngit add .\ngit commit -m "Initial project setup"\ngit push origin main\n```',
    'quiz',
    '{"questions":[{"question":"Which command saves staged changes into Git history?","options":["git save","git commit -m \"...\"","git upload","git store"],"correctIndex":1,"explanation":"git commit records your staged snapshot with a message."}]}'::jsonb,
    1,
    25,
    TRUE
  ),
  (
    '11111111-1111-4111-8111-111111111106',
    'SELECT & WHERE Basics',
    'select-where-basics',
    E'### Asking Questions to a Database\n\nUse `SELECT` to choose columns and `WHERE` to filter rows.\n\n```sql\nSELECT title, level FROM courses WHERE level = ''Beginner'';\n```',
    'quiz',
    '{"questions":[{"question":"Which SQL clause filters rows based on a condition?","options":["ORDER BY","WHERE","GROUP","FILTER"],"correctIndex":1,"explanation":"WHERE specifies the condition that rows must satisfy."}]}'::jsonb,
    1,
    25,
    TRUE
  )
ON CONFLICT (course_id, slug) DO NOTHING;

-- 5. Learning Paths
INSERT INTO public.learning_paths (id, title, slug, description, introduction, estimated_duration, skills_gained, project_milestone, certificate_title, published, order_index) VALUES
  (
    '22222222-2222-4222-8222-222222222201',
    'Frontend Developer',
    'frontend-developer',
    'Go from zero markup knowledge to building interactive, responsive web applications.',
    'This structured roadmap walks you through semantic HTML, modern responsive CSS layouts, and interactive JavaScript.',
    '4 weeks',
    ARRAY['Semantic HTML5', 'Flexbox & CSS Grid', 'Modern ES6+ JavaScript', 'DOM & Async APIs'],
    'Build and submit a responsive Personal Portfolio & Interactive Weather Dashboard.',
    'CODINGMEAL Certified Frontend Developer',
    TRUE,
    1
  ),
  (
    '22222222-2222-4222-8222-222222222202',
    'Python Developer',
    'python-developer',
    'Build strong programming fundamentals, data manipulation skills, and problem-solving speed.',
    'Designed for aspiring software engineers and analysts who want clean, idiomatic Python mastery.',
    '3 weeks',
    ARRAY['Python Syntax', 'Data Structures', 'Algorithms', 'Modular Architecture'],
    'Complete the CLI Task Manager & Data Analysis script project.',
    'CODINGMEAL Certified Python Developer',
    TRUE,
    2
  ),
  (
    '22222222-2222-4222-8222-222222222203',
    'Full Stack Developer',
    'full-stack-developer',
    'Combine frontend UI craftsmanship with backend APIs, relational databases, and deployment.',
    'Master end-to-end product engineering across HTML, CSS, JavaScript, and Python systems.',
    '8 weeks',
    ARRAY['UI Engineering', 'State Architecture', 'PostgreSQL & RLS', 'Production Deployment'],
    'Launch a full-stack application with authentication and database persistence.',
    'CODINGMEAL Certified Full Stack Engineer',
    TRUE,
    3
  )
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.learning_path_courses (learning_path_id, course_id, order_index, milestone_title) VALUES
  ('22222222-2222-4222-8222-222222222201', '11111111-1111-4111-8111-111111111101', 1, 'Milestone 1: Semantic Document Architecture'),
  ('22222222-2222-4222-8222-222222222201', '11111111-1111-4111-8111-111111111102', 2, 'Milestone 2: Responsive Visual Systems'),
  ('22222222-2222-4222-8222-222222222201', '11111111-1111-4111-8111-111111111103', 3, 'Milestone 3: Interactive Application Logic'),
  ('22222222-2222-4222-8222-222222222202', '11111111-1111-4111-8111-111111111104', 1, 'Milestone 1: Python Core & Data Structures'),
  ('22222222-2222-4222-8222-222222222203', '11111111-1111-4111-8111-111111111101', 1, 'Milestone 1: Web Foundations'),
  ('22222222-2222-4222-8222-222222222203', '11111111-1111-4111-8111-111111111103', 2, 'Milestone 2: Client & Async Engineering'),
  ('22222222-2222-4222-8222-222222222203', '11111111-1111-4111-8111-111111111104', 3, 'Milestone 3: Backend Logic & Data')
ON CONFLICT (learning_path_id, course_id) DO NOTHING;

-- 6. Demo Projects
INSERT INTO public.projects (title, slug, description, difficulty, required_skills, instructions, xp_reward, published) VALUES
  (
    '[Demo] Responsive Personal Portfolio',
    'personal-portfolio',
    'Design and deploy a clean developer portfolio showcasing your bio, skills, and project cards.',
    'Beginner',
    ARRAY['HTML5', 'CSS Grid', 'Responsive Design'],
    E'1. Create semantic header, about, projects, and contact sections.\n2. Use CSS Grid for the project showcase.\n3. Ensure mobile responsiveness and keyboard focus visibility.\n4. Submit your GitHub repository and live preview link.',
    100,
    TRUE
  ),
  (
    '[Demo] Interactive Scientific Calculator',
    'interactive-calculator',
    'Build a keyboard-accessible calculator supporting chained operations and calculation history.',
    'Beginner',
    ARRAY['HTML5', 'CSS Flexbox', 'JavaScript'],
    E'1. Implement addition, subtraction, multiplication, division, and clear.\n2. Support keyboard input (0-9, +, -, *, /, Enter, Escape).\n3. Display clean tabular numerals.',
    120,
    TRUE
  ),
  (
    '[Demo] Persistent Task & Habit Tracker',
    'todo-habit-app',
    'Create a clean task manager with filtering, completion streaks, and local persistence.',
    'Intermediate',
    ARRAY['JavaScript', 'DOM', 'LocalStorage'],
    E'1. Add, edit, toggle, and delete tasks.\n2. Filter by All, Active, and Completed.\n3. Persist state cleanly across reloads.',
    150,
    TRUE
  ),
  (
    '[Demo] Live Weather & Air Quality Dashboard',
    'weather-dashboard',
    'Fetch live meteorological forecasts and visualize hourly trends cleanly.',
    'Intermediate',
    ARRAY['JavaScript', 'Async/Await', 'REST APIs'],
    E'1. Integrate a public weather API.\n2. Show current conditions, 5-day outlook, and city search.\n3. Include loading and error states.',
    180,
    TRUE
  )
ON CONFLICT (slug) DO NOTHING;

-- 7. Demo Events
INSERT INTO public.events (title, slug, description, type, mode, banner_url, start_date, end_date, reward_points, published) VALUES
  (
    '[Demo] Winter Web Sprint 2026',
    'winter-web-sprint-2026',
    'Build an accessible micro-learning tool in 48 hours using HTML, CSS, and JavaScript.',
    'hackathon',
    'online',
    '/src/assets/images/event_hackathon_banner_1796197363734.jpg',
    NOW() - INTERVAL '2 days',
    NOW() + INTERVAL '12 days',
    250,
    TRUE
  ),
  (
    '[Demo] CSS Grid Architecture Challenge',
    'css-grid-architecture-challenge',
    'Recreate an editorial magazine layout using pure CSS Grid with zero JavaScript.',
    'challenge',
    'online',
    '/src/assets/images/course_css_mastery_1796197362933.jpg',
    NOW() + INTERVAL '5 days',
    NOW() + INTERVAL '19 days',
    150,
    TRUE
  ),
  (
    '[Demo] Autumn Python Algorithm Cup',
    'autumn-python-cup',
    'Timed algorithmic problem-solving contest covering graphs, strings, and dynamic programming.',
    'contest',
    'hybrid',
    '/src/assets/images/course_python_data_1796197363883.jpg',
    NOW() - INTERVAL '30 days',
    NOW() - INTERVAL '20 days',
    300,
    TRUE
  )
ON CONFLICT (slug) DO NOTHING;

-- 8. Demo Announcement
INSERT INTO public.announcements (title, content, target_role, pinned)
SELECT
  'Welcome to the CODINGMEAL Learning Platform',
  'Explore structured courses, earn daily streak XP, complete weekly missions, and share your projects in the Hub.',
  'all',
  TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.announcements);
