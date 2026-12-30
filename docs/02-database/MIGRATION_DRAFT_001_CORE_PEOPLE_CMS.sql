-- DRAFT PARA REVISÃO — NÃO APLICADO
-- Arquivo: docs/02-database/MIGRATION_DRAFT_001_CORE_PEOPLE_CMS.sql
--
-- Estado atual: não há arquivos SQL de migration em supabase/migrations; apenas READMEs.
-- Este rascunho propõe o primeiro esqueleto para revisão. Nenhuma migration foi aplicada.
--
-- Premissas e limites:
-- - "Todas as páginas" é tratado como páginas de conteúdo/marketing: home, sobre, produtos,
--   serviços, vendas/ofertas, contato e páginas legais/termos, quando existentes.
-- - Rotas transacionais (carrinho, checkout, login, conta, pedidos) continuam como rotas
--   da aplicação; elas não devem depender de edição pelo CMS.
-- - O CMS será multi-tenant por enquanto, com tenant_id obrigatório. A representação de
--   plataforma/global sem tenant permanece pendente na v0.2/v0.3.
-- - Ciclo de vida e regras de exclusão ainda estão em revisão. Este rascunho usa
--   restrição (restrict) em vínculos históricos para evitar perda acidental de dados.
-- - Não há policies de RLS nesta fase: habilita RLS e nega acesso até decisão de IAM/
--   Dispatcher e revisão de grants/exposure. Isso é intencional e conservador.
-- - Não há seed, dados fictícios nem inserções.
--
-- Próximos passos após revisão:
-- 1. Aprovar escopo de páginas, tenant e ciclo de vida.
-- 2. Revisar este SQL, criar migration sequencial oficial e testar em banco local.
-- 3. Só então considerar políticas de leitura/escrita e GATE 1 remoto.

create schema if not exists core;
create schema if not exists people;
create schema if not exists cms;

-- ============================================================================
-- core
-- ============================================================================

create table core.tenants (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  status text not null default 'active'
    check (status in ('active', 'inactive', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table core.organizations (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references core.tenants(id) on delete restrict,
  slug text not null,
  name text not null,
  status text not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index organizations_tenant_slug_unique
  on core.organizations (tenant_id, slug);

create table core.units (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references core.organizations(id) on delete restrict,
  slug text not null,
  name text not null,
  status text not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index units_organization_slug_unique
  on core.units (organization_id, slug);

-- Permite vínculo composto unit→organização em people.organization_links.
alter table core.units
  add constraint units_organization_id_id_key unique (organization_id, id);

create table core.tenant_settings (
  tenant_id uuid not null references core.tenants(id) on delete cascade,
  key text not null,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (tenant_id, key)
);

create table core.organization_settings (
  organization_id uuid not null references core.organizations(id) on delete cascade,
  key text not null,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (organization_id, key)
);

-- ============================================================================
-- people
-- ============================================================================

create table people.people (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  primary_email text,
  primary_phone text,
  status text not null default 'active'
    check (status in ('active', 'inactive', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index people_primary_email_lower_idx
  on people.people (lower(primary_email));
create index people_primary_phone_idx on people.people (primary_phone);
create index people_created_at_idx on people.people (created_at desc);

create table people.profiles (
  id uuid primary key default gen_random_uuid(),
  person_id uuid not null unique references people.people(id) on delete cascade,
  display_name text,
  locale text not null default 'pt-BR',
  timezone text not null default 'America/Sao_Paulo',
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table people.contacts (
  id uuid primary key default gen_random_uuid(),
  person_id uuid not null references people.people(id) on delete cascade,
  type text not null
    check (type in ('email', 'phone', 'whatsapp', 'other')),
  value text not null,
  is_primary boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index contacts_person_type_value_unique
  on people.contacts (person_id, type, value);

create unique index contacts_one_primary_per_type
  on people.contacts (person_id, type)
  where is_primary;

create table people.addresses (
  id uuid primary key default gen_random_uuid(),
  person_id uuid not null references people.people(id) on delete cascade,
  line1 text,
  line2 text,
  district text,
  city text not null,
  state text not null,
  postal_code text not null,
  country text not null default 'BR',
  is_primary boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index addresses_one_primary_per_person
  on people.addresses (person_id)
  where is_primary;

create table people.organization_links (
  id uuid primary key default gen_random_uuid(),
  person_id uuid not null references people.people(id) on delete restrict,
  organization_id uuid not null references core.organizations(id) on delete restrict,
  unit_id uuid,
  status text not null default 'active'
    check (status in ('active', 'inactive', 'pending')),
  valid_from timestamptz,
  valid_to timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (valid_to is null or valid_from is null or valid_to > valid_from)
);

create index organization_links_person_org_idx
  on people.organization_links (person_id, organization_id);
create index organization_links_org_unit_idx
  on people.organization_links (organization_id, unit_id);

-- Impede unit de outra organização no vínculo. Com unit_id nulo, a FK composta
-- não é avaliada (MATCH SIMPLE); a organização continua validada separadamente.
alter table people.organization_links
  add constraint organization_links_unit_in_organization
  foreign key (organization_id, unit_id)
  references core.units (organization_id, id)
  on delete set null;

-- ============================================================================
-- cms — conteúdo de páginas
-- ============================================================================

create table cms.pages (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references core.tenants(id) on delete restrict,
  slug text not null,
  title text not null,
  description text,
  status text not null default 'draft'
    check (status in ('draft', 'in_review', 'published', 'archived')),
  meta_title text,
  meta_description text,
  og_image_url text,
  canonical_url text,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  check (status <> 'published' or published_at is not null)
);

create unique index pages_tenant_slug_unique
  on cms.pages (tenant_id, lower(slug))
  where deleted_at is null;

create index pages_public_idx
  on cms.pages (tenant_id, status, published_at desc)
  where deleted_at is null and status = 'published';

create table cms.page_blocks (
  id uuid primary key default gen_random_uuid(),
  page_id uuid not null references cms.pages(id) on delete restrict,
  block_type text not null,
  block_key text not null,
  position integer not null default 0,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (page_id, block_key)
);

create index page_blocks_page_position_idx
  on cms.page_blocks (page_id, position);

create table cms.media (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references core.tenants(id) on delete restrict,
  bucket text not null,
  object_path text not null,
  mime_type text,
  byte_size bigint check (byte_size is null or byte_size >= 0),
  alt_text text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (bucket, object_path)
);

create table cms.menus (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references core.tenants(id) on delete restrict,
  location text not null
    check (location in ('header', 'footer', 'aside')),
  name text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, location, name)
);

create table cms.nav_items (
  id uuid primary key default gen_random_uuid(),
  menu_id uuid not null references cms.menus(id) on delete restrict,
  parent_id uuid references cms.nav_items(id) on delete restrict,
  label text not null,
  target_page_id uuid references cms.pages(id) on delete restrict,
  target_url text,
  position integer not null default 0,
  status text not null default 'active'
    check (status in ('active', 'inactive')),
  open_in_new_tab boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (target_page_id is not null or target_url is not null)
);

create index nav_items_menu_position_idx
  on cms.nav_items (menu_id, position);

-- ============================================================================
-- RLS
-- ============================================================================
-- Nenhuma policy é criada nesta fase. O padrão será negar acesso até IAM/
-- Dispatcher e revisão de grants/exposure. Não incluir core/people/cms no
-- exposure da API sem revisão separada.

alter table core.tenants enable row level security;
alter table core.organizations enable row level security;
alter table core.units enable row level security;
alter table core.tenant_settings enable row level security;
alter table core.organization_settings enable row level security;

alter table people.people enable row level security;
alter table people.profiles enable row level security;
alter table people.contacts enable row level security;
alter table people.addresses enable row level security;
alter table people.organization_links enable row level security;

alter table cms.pages enable row level security;
alter table cms.page_blocks enable row level security;
alter table cms.media enable row level security;
alter table cms.menus enable row level security;
alter table cms.nav_items enable row level security;
