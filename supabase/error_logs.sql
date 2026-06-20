-- -------------------------------------------------------------
-- جدول لاگ خطاها (برای دیباگ دقیق‌تر مشکلات تولید تصویر و سایر بخش‌ها)
-- این فایل را در Supabase → SQL Editor باز کن و Run بزن.
-- بعد از آن، خطاها در Table Editor → error_logs قابل مشاهده‌اند.
-- -------------------------------------------------------------
create table if not exists public.error_logs (
  id uuid primary key default gen_random_uuid(),
  scope text not null default 'general',   -- بخش مربوطه: generate / payment / auth / ...
  user_id uuid references auth.users(id) on delete set null,
  image_id uuid references public.images(id) on delete set null,
  message text,                            -- پیام کوتاه خطا
  detail jsonb,                            -- جزئیات کامل (کیفیت، استایل، stack و پاسخ خام مدل)
  created_at timestamptz not null default now()
);

create index if not exists idx_error_logs_created on public.error_logs(created_at desc);
create index if not exists idx_error_logs_scope on public.error_logs(scope, created_at desc);

alter table public.error_logs enable row level security;

-- کاربر فقط خطاهای خودش را ببیند
drop policy if exists "error_logs_select_own" on public.error_logs;
create policy "error_logs_select_own" on public.error_logs
  for select using (auth.uid() = user_id);

-- ادمین همه‌ی خطاها را ببیند (بر اساس profiles.is_admin)
drop policy if exists "error_logs_select_admin" on public.error_logs;
create policy "error_logs_select_admin" on public.error_logs
  for select using (
    exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin)
  );

-- نکته: درج رکورد توسط سرور با Service Role انجام می‌شود که RLS را دور می‌زند،
-- پس به سیاست INSERT جداگانه نیازی نیست.
