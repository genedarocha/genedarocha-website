-- ==============================================================================
-- VOXSKILLS ACADEMY & LEARNING PORTAL - SUPABASE POSTGRESQL SCHEMA
-- ==============================================================================

-- 1. Enable UUID Extension
create extension if not exists "uuid-ossp";

-- 2. Products / Content Catalog (PDF Guides, Books, Courses, Interactive Labs)
create table if not exists public.products (
  id uuid primary key default uuid_generate_v4(),
  slug text unique not null,
  title text not null,
  tagline text,
  description text,
  product_type text not null check (product_type in ('pdf', 'book', 'course', 'lab', 'cheatsheet')),
  category text not null, -- 'ai_architecture', 'ai_agents', 'deepeval_testing', 'linux_devops', 'zero_trust'
  price numeric not null default 0,
  currency text default 'USD',
  cover_image_url text,
  preview_pdf_url text,      -- Public URL for free sample chapters
  download_file_url text,    -- Protected URL / Storage path to full PDF/ZIP
  features jsonb default '[]'::jsonb,
  is_published boolean default true,
  featured boolean default false,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 3. Course Modules (For structured video & lesson tracks)
create table if not exists public.course_modules (
  id uuid primary key default uuid_generate_v4(),
  product_id uuid references public.products(id) on delete cascade,
  title text not null,
  description text,
  sort_order int default 1,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 4. Course Lessons & Lab Exercises
create table if not exists public.course_lessons (
  id uuid primary key default uuid_generate_v4(),
  module_id uuid references public.course_modules(id) on delete cascade,
  title text not null,
  slug text not null,
  content_markdown text,     -- Step-by-step tutorial or lab notes
  video_embed_url text,      -- Video URL (Loom, YouTube Unlisted, Vimeo)
  code_snippet text,         -- Interactive code / command demo
  is_free_preview boolean default false,
  sort_order int default 1,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 5. Customer Purchases & Enrollments
create table if not exists public.user_purchases (
  id uuid primary key default uuid_generate_v4(),
  user_email text not null,
  user_id uuid references auth.users(id) on delete set null,
  product_id uuid references public.products(id) on delete restrict,
  amount_paid numeric not null,
  payment_provider text default 'stripe' check (payment_provider in ('stripe', 'lemonsqueezy', 'free')),
  transaction_id text,
  payment_status text default 'completed',
  download_count int default 0,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 6. Storage Buckets Configuration Note:
-- Create two Supabase Storage buckets:
-- A. 'public-previews' (Public read access for cover images & sample chapter PDFs)
-- B. 'protected-products' (Private read access, downloads generated via time-limited signed URLs)

-- 7. Seed Initial Catalog Data
insert into public.products (slug, title, tagline, description, product_type, category, price, features)
values 
  (
    'aeo-visibility-playbook-2026',
    'The 2026 AI Visibility & AEO Service Playbook',
    'Get cited in ChatGPT, Gemini, Claude & Perplexity',
    'The comprehensive 45-page field guide to structured data, FAQ readiness, and answer engine optimization.',
    'pdf',
    'AI Search & Visibility',
    19.00,
    '["45-Page Comprehensive PDF Field Manual", "Copy-Paste JSON-LD Entity Graph Templates", "AI Answer Readiness Checklist"]'::jsonb
  ),
  (
    'deepeval-ai-testing-field-manual',
    'DeepEval & Enterprise AI Testing Field Manual',
    'Eliminate hallucinations and test agent workflows before production',
    'The complete guide to RAG evaluation, multi-turn agent test suites, and CI/CD automated test pipelines.',
    'pdf',
    'AI Testing & QA',
    24.00,
    '["50-Page Testing & QA Blueprint (PDF)", "20+ Ready-to-use DeepEval PyTest test suites", "CI/CD Automated Guardrails Guide"]'::jsonb
  ),
  (
    'building-multi-agent-systems-mcp',
    'Building Enterprise Multi-Agent Systems with MCP',
    'The definitive guide to Model Context Protocol and Python agent engineering',
    'Comprehensive 220-page technical book with complete repository access to 8 production-grade agents.',
    'book',
    'Agent Architecture',
    39.00,
    '["220-Page eBook (PDF, ePub)", "Complete GitHub Repository with 8 Production Agents", "State Management & Tool Security"]'::jsonb
  ),
  (
    'voxskills-ai-systems-bootcamp',
    'VoxSkills: Production AI Systems Engineering Bootcamp',
    'The flagship masterclass for building autonomous enterprise systems',
    '6 modules and 28 video lessons covering architecture, tools, DeepEval testing, and scalable deployment.',
    'course',
    'Masterclasses',
    149.00,
    '["6 Modules, 28 Hands-On Video Lessons", "5 Capstone Projects with Full Codebase Access", "Direct Q&A & Certificate"]'::jsonb
  )
on conflict (slug) do nothing;
