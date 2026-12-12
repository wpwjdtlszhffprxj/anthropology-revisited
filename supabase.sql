create table public.reading_comments (
id uuid primary key default gen_random_uuid(),
day integer not null check(day between 1 and 33),
parent_id uuid,
nickname text not null check(char_length(nickname) between 1 and 40),
body text not null check(char_length(trim(body)) between 1 and 4000),
user_id uuid not null references auth.users(id) on delete cascade,
created_at timestamptz not null default now(),
unique(id,day),
foreign key(parent_id,day) references public.reading_comments(id,day) on delete cascade
);
alter table public.reading_comments enable row level security;
revoke all on public.reading_comments from anon,authenticated;
grant select on public.reading_comments to anon,authenticated;
grant insert(day,parent_id,nickname,body,user_id),update(body),delete on public.reading_comments to authenticated;
create policy "Public reading" on public.reading_comments for select to anon,authenticated using(true);
create policy "Own insert" on public.reading_comments for insert to authenticated with check(auth.uid()=user_id);
create policy "Own update" on public.reading_comments for update to authenticated using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy "Own delete" on public.reading_comments for delete to authenticated using(auth.uid()=user_id);
create index reading_comments_day on public.reading_comments(day,created_at);
