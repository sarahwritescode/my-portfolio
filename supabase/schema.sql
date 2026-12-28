-- =============================================================================
-- Portfolio database schema
-- Run this once in Supabase: Dashboard -> SQL Editor -> New query -> paste -> Run
-- Safe to re-run: every statement is idempotent.
-- =============================================================================

-- ---------- Tables -----------------------------------------------------------

create table if not exists public.projects (
  id               uuid primary key default gen_random_uuid(),
  slug             text not null unique,
  title            text not null,
  description      text not null default '',
  long_description text not null default '',
  image_url        text not null default '',
  technologies     text[] not null default '{}',
  demo_url         text not null default '',
  github_url       text not null default '',
  position         integer not null default 0,
  published        boolean not null default true,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

create table if not exists public.skill_groups (
  id          uuid primary key default gen_random_uuid(),
  title       text not null,
  description text not null default '',
  position    integer not null default 0
);

create table if not exists public.skills (
  id       uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.skill_groups (id) on delete cascade,
  name     text not null,
  icon     text not null default '',   -- icon key, e.g. "SiReact" or "Smartphone"
  position integer not null default 0
);

-- Single-row-per-topic settings: profile, links, seo, resume ...
create table if not exists public.site_settings (
  key        text primary key,
  value      jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- Keep updated_at fresh
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists projects_set_updated_at on public.projects;
create trigger projects_set_updated_at
  before update on public.projects
  for each row execute function public.set_updated_at();

drop trigger if exists site_settings_set_updated_at on public.site_settings;
create trigger site_settings_set_updated_at
  before update on public.site_settings
  for each row execute function public.set_updated_at();

-- ---------- Row Level Security ----------------------------------------------
-- Visitors (anon) can only READ. Only a logged-in user can write.
-- Sign-ups are disabled in the dashboard, so the only logged-in user is you.

alter table public.projects      enable row level security;
alter table public.skill_groups  enable row level security;
alter table public.skills        enable row level security;
alter table public.site_settings enable row level security;

drop policy if exists "public read published projects" on public.projects;
create policy "public read published projects" on public.projects
  for select using (published = true or auth.role() = 'authenticated');

drop policy if exists "admin write projects" on public.projects;
create policy "admin write projects" on public.projects
  for all to authenticated using (true) with check (true);

drop policy if exists "public read skill_groups" on public.skill_groups;
create policy "public read skill_groups" on public.skill_groups
  for select using (true);

drop policy if exists "admin write skill_groups" on public.skill_groups;
create policy "admin write skill_groups" on public.skill_groups
  for all to authenticated using (true) with check (true);

drop policy if exists "public read skills" on public.skills;
create policy "public read skills" on public.skills
  for select using (true);

drop policy if exists "admin write skills" on public.skills;
create policy "admin write skills" on public.skills
  for all to authenticated using (true) with check (true);

drop policy if exists "public read site_settings" on public.site_settings;
create policy "public read site_settings" on public.site_settings
  for select using (true);

drop policy if exists "admin write site_settings" on public.site_settings;
create policy "admin write site_settings" on public.site_settings
  for all to authenticated using (true) with check (true);

-- ---------- Storage (screenshots, profile photo, resume) ---------------------

insert into storage.buckets (id, name, public)
values ('portfolio', 'portfolio', true)
on conflict (id) do nothing;

drop policy if exists "public read portfolio files" on storage.objects;
create policy "public read portfolio files" on storage.objects
  for select using (bucket_id = 'portfolio');

drop policy if exists "admin upload portfolio files" on storage.objects;
create policy "admin upload portfolio files" on storage.objects
  for insert to authenticated with check (bucket_id = 'portfolio');

drop policy if exists "admin update portfolio files" on storage.objects;
create policy "admin update portfolio files" on storage.objects
  for update to authenticated using (bucket_id = 'portfolio');

drop policy if exists "admin delete portfolio files" on storage.objects;
create policy "admin delete portfolio files" on storage.objects
  for delete to authenticated using (bucket_id = 'portfolio');

-- ---------- Seed: your current content --------------------------------------
-- Only inserts when the table is empty, so re-running never duplicates.

insert into public.projects
  (slug, title, description, image_url, technologies, demo_url, github_url, position)
select * from (values
  ('bazardor', 'BazarDor',
   'A market-price web application for browsing everyday products and categories.',
   '/bazardor.png', array['Next.js','TypeScript','Tailwind CSS'],
   'https://assignment-07-bazar-dor-seven.vercel.app/',
   'https://github.com/sarahwritescode/assignment-07-bazar-dor.git', 0),
  ('fitlog', 'FitLog',
   'A fitness tracking application designed to help users manage their fitness activities.',
   '/fitlog.png', array['Next.js','TypeScript','Tailwind CSS'],
   'https://my-a6-fit-log.vercel.app/',
   'https://github.com/sarahwritescode/my-a6-fit-log.git', 1),
  ('devstack', 'DevStack',
   'Explore frontend, backend, database, and tooling options for web development projects.',
   '/devstack.png', array['Next.js','TypeScript','Tailwind CSS'],
   'https://exquisite-douhua-8a1479.netlify.app/',
   'https://github.com/Sara-saku/A05-DevStack.git', 2)
) as v(slug, title, description, image_url, technologies, demo_url, github_url, position)
where not exists (select 1 from public.projects);

do $$
declare
  g_front uuid; g_style uuid; g_tools uuid; g_dev uuid;
begin
  if exists (select 1 from public.skill_groups) then
    return;
  end if;

  insert into public.skill_groups (title, description, position) values
    ('Frontend Technologies', 'The core technologies I use to build websites.', 0)
    returning id into g_front;
  insert into public.skill_groups (title, description, position) values
    ('Styling & UI', 'Creating clean, responsive user interfaces.', 1)
    returning id into g_style;
  insert into public.skill_groups (title, description, position) values
    ('Tools & Platforms', 'Tools I use during development and deployment.', 2)
    returning id into g_tools;
  insert into public.skill_groups (title, description, position) values
    ('Development Skills', 'Practical skills for building functional applications.', 3)
    returning id into g_dev;

  insert into public.skills (group_id, name, icon, position) values
    (g_front, 'HTML5', 'SiHtml5', 0),
    (g_front, 'CSS3', 'SiCss', 1),
    (g_front, 'JavaScript', 'SiJavascript', 2),
    (g_front, 'TypeScript', 'SiTypescript', 3),
    (g_front, 'React.js', 'SiReact', 4),
    (g_front, 'Next.js', 'SiNextdotjs', 5),
    (g_style, 'Tailwind CSS', 'SiTailwindcss', 0),
    (g_style, 'DaisyUI', 'SiDaisyui', 1),
    (g_style, 'Responsive Design', 'Smartphone', 2),
    (g_style, 'UI Development', 'PanelsTopLeft', 3),
    (g_style, 'Component-Based UI', 'Workflow', 4),
    (g_style, 'Figma', 'SiFigma', 5),
    (g_tools, 'Git', 'SiGit', 0),
    (g_tools, 'GitHub', 'SiGithub', 1),
    (g_tools, 'Vercel', 'SiVercel', 2),
    (g_tools, 'Postman', 'SiPostman', 3),
    (g_dev, 'REST API Integration', 'Plug', 0),
    (g_dev, 'Authentication', 'ShieldCheck', 1),
    (g_dev, 'MongoDB', 'SiMongodb', 2),
    (g_dev, 'Debugging', 'Bug', 3),
    (g_dev, 'Clean Code', 'Code2', 4),
    (g_dev, 'Database Basics', 'Database', 5);
end $$;

insert into public.site_settings (key, value) values
  ('links', jsonb_build_object(
     'github',   'https://github.com/sarahwritescode',
     'linkedin', 'https://www.linkedin.com/in/sarah-khatun/',
     'email',    'sarahkhatun582@gmail.com')),
  ('resume', jsonb_build_object(
     'url', '/resume.pdf',
     'filename', 'Sarah-Khatun-Resume.pdf')),
  ('seo', jsonb_build_object(
     'title', 'My Portfolio | Front-End Developer',
     'description', 'Explore my front-end development projects, skills, and work.'))
on conflict (key) do nothing;
