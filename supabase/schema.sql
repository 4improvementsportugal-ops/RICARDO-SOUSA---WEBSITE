-- Backoffice do site Ricardo Sousa · esquema completo do Supabase
-- Como usar: Supabase → SQL Editor → colar tudo → Run. Executar uma só vez, num projeto novo.
-- ANTES de executar, confirme o email do admin na última secção (tabela admins).

-- ========== Admin ==========
create table public.admins (
  email text primary key check (email = lower(email))
);
alter table public.admins enable row level security;  -- sem políticas: ninguém lê via API

create or replace function public.is_admin()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.admins
    where email = lower(coalesce(auth.jwt() ->> 'email', ''))
  ) and coalesce(auth.jwt() ->> 'aud', '') = 'authenticated';
$$;
revoke all on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

-- ========== Tabelas ==========
create table public.imoveis (
  id uuid primary key default gen_random_uuid(),
  titulo text not null check (char_length(titulo) between 3 and 160),
  tipo text not null check (tipo in ('Moradia','Apartamento','Terreno','Quinta','Prédio','Loja','Outro')),
  operacao text not null default 'Venda' check (operacao in ('Venda','Arrendamento')),
  localidade text not null check (char_length(localidade) between 2 and 120),
  preco numeric(12,2) check (preco is null or preco >= 0),
  url text check (url is null or url ~* '^https?://'),
  foto_path text,
  ativo boolean not null default true,
  ordem integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.testemunhos (
  id uuid primary key default gen_random_uuid(),
  texto text not null check (char_length(texto) between 10 and 1000),
  nome text not null check (char_length(nome) between 2 and 120),
  localidade text check (localidade is null or char_length(localidade) <= 120),
  ativo boolean not null default true,
  ordem integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.set_updated_at()
returns trigger language plpgsql set search_path = '' as $$
begin new.updated_at = now(); return new; end $$;
create trigger imoveis_updated before update on public.imoveis for each row execute function public.set_updated_at();
create trigger testemunhos_updated before update on public.testemunhos for each row execute function public.set_updated_at();

-- ========== Segurança (RLS) ==========
alter table public.imoveis enable row level security;
alter table public.testemunhos enable row level security;

-- visitantes: só leem o que está visível
create policy "anon le imoveis ativos" on public.imoveis for select to anon using (ativo);
create policy "anon le testemunhos ativos" on public.testemunhos for select to anon using (ativo);
-- admin: lê tudo e escreve
create policy "admin le todos imoveis" on public.imoveis for select to authenticated using (ativo or (select public.is_admin()));
create policy "admin insere imoveis" on public.imoveis for insert to authenticated with check ((select public.is_admin()));
create policy "admin altera imoveis" on public.imoveis for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "admin apaga imoveis" on public.imoveis for delete to authenticated using ((select public.is_admin()));
create policy "admin le todos testemunhos" on public.testemunhos for select to authenticated using (ativo or (select public.is_admin()));
create policy "admin insere testemunhos" on public.testemunhos for insert to authenticated with check ((select public.is_admin()));
create policy "admin altera testemunhos" on public.testemunhos for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));
create policy "admin apaga testemunhos" on public.testemunhos for delete to authenticated using ((select public.is_admin()));

-- ========== Fotos (Storage) ==========
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('imoveis', 'imoveis', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

create policy "admin envia fotos" on storage.objects for insert to authenticated with check (bucket_id = 'imoveis' and (select public.is_admin()));
create policy "admin altera fotos" on storage.objects for update to authenticated using (bucket_id = 'imoveis' and (select public.is_admin())) with check (bucket_id = 'imoveis' and (select public.is_admin()));
create policy "admin apaga fotos" on storage.objects for delete to authenticated using (bucket_id = 'imoveis' and (select public.is_admin()));

-- ========== Dados iniciais ==========
insert into public.imoveis (titulo, tipo, operacao, localidade, preco, url, ordem) values
 ('Quinta com moradia T7, Santo Amaro, Midões', 'Quinta',  'Venda', 'Tábua, Coimbra',               575000, 'https://www.wise.pt/agentes/ricardo-sousa/76', 1),
 ('Moradia em Sandomil, Seia',                  'Moradia', 'Venda', 'Seia, Guarda',                 350000, 'https://www.wise.pt/agentes/ricardo-sousa/76', 2),
 ('Moradia em remodelação, Nogueira do Cravo',  'Moradia', 'Venda', 'Oliveira do Hospital, Coimbra', 248500, 'https://www.wise.pt/agentes/ricardo-sousa/76', 3),
 ('Moradia em Oliveira do Hospital',            'Moradia', 'Venda', 'Oliveira do Hospital, Coimbra', 165000, 'https://www.wise.pt/agentes/ricardo-sousa/76', 4);

-- Email com permissão de admin (em minúsculas). Tem de ser o mesmo do utilizador criado em Authentication → Users.
insert into public.admins (email) values ('ricardosousa@wise.pt');
