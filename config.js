/*
  ==========================================================================
  Lions Club Brigade — Site Configuration
  ==========================================================================
  This is the ONLY file you need to edit to connect the site to your own
  free Supabase project (database + login system).

  How to get these two values:
  1. Go to https://supabase.com and create a free account + new project.
  2. In your project, go to: Project Settings → API
  3. Copy the "Project URL" and paste it below as SUPABASE_URL.
  4. Copy the "anon public" key and paste it below as SUPABASE_ANON_KEY.

  These are safe to be public in front-end code — Supabase's Row Level
  Security (RLS) rules (see supabase-schema.sql) control who can actually
  read or write data, not this key.
  ==========================================================================
*/

const SUPABASE_URL = "https://lphsdblnoponppadmtge.supabase.co";
const SUPABASE_ANON_KEY = "sb_publishable_LympwNCv8VHYViLuTc8VUA_q51ThJjT";

// This creates one shared connection object used by every page.
const supabaseClient = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
