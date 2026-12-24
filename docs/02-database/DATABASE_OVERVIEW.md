# DATABASE_OVERVIEW.md

## 1. Status de acesso

- Project Ref informado: `acitnabhyppvdbqzvtqr`
- Região: `sa-east-1` (São Paulo)
- Chave pública disponível em variável `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`
- CLI Supabase: não encontrada no PATH do ambiente atual
- `supabase/config.toml`: não presente no workspace
- Sessão/autorização administrativa: divergente; ver abaixo

Há um relatório de sessão anterior (`docs/07-reports/GATE-0.md`) que teve acesso ao conector e registra o projeto como `ACTIVE_HEALTHY`, PostgreSQL 17.12, sem tabelas/views/buckets customizados no schema público ou Storage, sem `supabase_migrations`/migrations customizadas, com extensões `pgcrypto`, `uuid-ossp`, `pg_stat_statements`, `plpgsql` e `supabase_vault`, e com função `public.rls_auto_enable()` ligada a event trigger `ensure_rls`. O advisor de segurança apontou que essa função pode ser executada por `anon` e `authenticated`.

O usuário informa que duas contas conectadas não autorizaram o project ref. Por isso, o estado atual precisa ser confirmado em uma sessão autenticada. Não presumir que o banco está vazio nem que o relatório anterior está desatualizado.

Para auditar: instalar/autorizar o Supabase CLI, executar `supabase login`, vincular o projeto com `supabase link --project-ref acitnabhyppvdbqzvtqr` e realizar consultas somente leitura. Sem isso, seguir com modelagem local e relatório de bloqueio.

## 2. Princípios

- PostgreSQL é a fonte de verdade.
- Schemas por domínio; não expor schemas internos sem necessidade.
- RLS habilitado em tabelas expostas à aplicação.
- Grants explícitos para `anon`, `authenticated` e `service_role`.
- IDs estáveis (UUID) para entidades públicas/relacionais.
- Timestamps `timestamptz`; UTC no banco, exibição em fuso local quando necessário.
- Constraints, índices e testes refletem invariantes de negócio.
- Migrations pequenas, sequenciais e revisadas.
- Sem dados comerciais fictícios/seed real.

## 3. Schemas e prioridade

| Schema | Responsabilidade | Prioridade |
| --- | --- | --- |
| `core` | Tenants, organizações, unidades, configurações | Alta |
| `people` | Pessoas, perfis, contatos, endereços, vínculos | Alta |
| `iam` | Usuários de aplicação, roles, permissões, regras, atribuições | Alta |
| `dispatcher` | Contextos de atuação e vínculos de contexto | Alta |
| `audit` | Eventos de auditoria | Alta |
| `cms` | Páginas, seções, menus, conteúdo/SEO | Média (fase posterior) |
| `catalog` | Categorias, produtos, serviços, variações | Média (fase posterior) |
| `commerce` | Carrinhos, pedidos, pagamentos, envios | Média (fase posterior) |
| `media` | Arquivos/metadados | Média (pode iniciar junto com CMS) |
| `integrations` | Marketplaces/pagamento/frete/WhatsApp | Baixa/média (fase posterior) |

## 4. Convenções

- Nomes de tabela no plural `snake_case` (`people`, `organizations`, `units`, `roles`, `permissions`).
- Colunas: `snake_case`; timestamps `created_at`, `updated_at`, `deleted_at` quando houver soft delete.
- Chaves: `id uuid` com `gen_random_uuid()` (extensão `pgcrypto`/UUID nativo conforme versão).
- Chaves estrangeiras com `on delete` explícito (`cascade`, `restrict`, `set null`).
- Status com `text` + `check` ou enums? Iniciar com `text` + check para flexibilidade; documentar valores.
- Booleanos: `boolean`.
- JSON: `jsonb` para settings/metadata não estruturada; validar na aplicação.
- Não usar e-mail/CPF como PK; e-mail pode ter índice/unique quando faz sentido.
- Auditoria append-only; sem update/delete para papéis de aplicação.

## 5. Extensões prováveis

- `pgcrypto` para `gen_random_uuid()`/criptografia, conforme disponibilidade.
- `pg_trgm` para busca textual, quando necessário.
- `citext` opcional para e-mail, ou normalização para lowercase + índice.
- `pgvector` apenas se busca semântica for exigida; não incluir sem justificativa.
- Extensões devem ser avaliadas por ambiente e permissão; não instalar à toa.

## 6. RLS/grants

- Habilitar RLS em todas as tabelas de domínio expostos.
- `anon`: somente leitura de conteúdo publicado, quando houver.
- `authenticated`: acesso conforme contexto/permissão.
- `service_role`: somente servidor/administração técnica; nunca no cliente.
- Funções auxiliares de autorização em schema privado, `security definer` apenas com `search_path` fixo e sem exposição desnecessária.
- Evitar recursão de policies; documentar dependências.
- Testes de SELECT/INSERT/UPDATE/DELETE, `WITH CHECK`, anon, autenticado, outro tenant, contexto expirado, IDOR.

## 7. Migrations

- Ordem: extensões/prerequisitos → core → people → iam → dispatcher → audit → RLS/functions → CMS → catalog → commerce.
- Migration local revisada antes de qualquer remoto.
- Sem `DROP`/`TRUNCATE`/reset sem autorização específica.
- Backup antes de mudanças de produção, quando autorizado.
- Separar schema (DDL) de dados (seed/migration de dados).
- Gerar tipos TypeScript após migrations, quando aplicável.

## 8. Documentos relacionados

- `SCHEMA_CONTRACTS.md` — contratos iniciais.
- `DATA_DICTIONARY.md` — significado, privacidade e retenção.
- `MIGRATION_POLICY.md` — regras de migration.
- `../03-security/RLS_POLICY_DESIGN.md` — desenho de acesso.
- `../03-security/PERMISSION_MATRIX.md` — matriz de permissões.