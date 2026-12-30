# TASK 01 — Auditoria e consolidação da fundação New Wave

**Data:** 2026-12-30
**Escopo:** auditoria somente leitura do repositório e da documentação, sem alterações de código, migrations, Supabase remoto, branches, commits ou pushes.
**Regra:** não inventar migrations, não tratar o rascunho SQL como oficial e não presumir estado remoto.

## 1. Estado real do repositório

- Branch: `main`, em `4224d3a` (`feat: add Ollama local integration and project setup docs`).
- `origin/main` está sincronizado com `main`.
- Branches locais: `main`.
- Branches remotas: `origin/main` e `origin/docs/contracts-v0.3-working`.
- Worktrees: `main` em `4224d3a`; worktree detached em `f38c05e`.
- Stashes: nenhum.
- Working tree: limpo em rastreados; alterações não rastreadas listadas na seção 3.
- O worktree detached não contém migrations SQL.
- Não foi executada auditoria remota no Supabase nesta sessão. O estado remoto não foi confirmado; não presumir vazio nem com migrations.

### Alterações não rastreadas atuais

- `.claudio/memory.contract.json`
- `chacker bouler 24h.pdf`
- `docs/01-architecture/CHECK_BOULER_24H/CHECK_BOULER_24H.pdf`
- `docs/02-database/MIGRATION_DRAFT_001_CORE_PEOPLE_CMS.sql`

Nenhum desses arquivos foi comitado, aplicado ou usado como migration oficial.

## 2. Inventário de migrations e SQL

### Arquivos SQL existentes

| Caminho | Status | Tamanho | SHA-256 | Conteúdo |
| --- | --- | ---: | --- | --- |
| `docs/02-database/MIGRATION_DRAFT_001_CORE_PEOPLE_CMS.sql` | Não rastreado, não aplicado | 11.624 bytes | `E303A4542851566A4EF5B587007937456E20ADDC446FA53A00EAB88CF5594886` | Rascunho conceitual com 15 tabelas de `core`, `people` e `cms`, constraints, índices, RLS habilitado sem policies, sem funções, triggers, seeds ou grants executáveis. Não é migration oficial. |

Não há SQL em `supabase/migrations/`, `supabase/seed/` ou `supabase/tests/`. Não há SQL ignorado encontrado pela busca de `.sql`.

### Migrations planejadas e ausentes

O histórico confirma um planejamento de oito migrations, não a existência dos arquivos:

| ID | Objetivo planejado | Status |
| --- | --- | --- |
| `000001` | Extensions and prerequisites | Ausente |
| `000002` | CORE | Ausente |
| `000003` | PEOPLE | Ausente |
| `000004` | IAM / RBAC | Ausente |
| `000005` | Dispatcher | Ausente |
| `000006` | Audit | Ausente |
| `000007` | RLS | Ausente |
| `000008` | Initial functions | Ausente |

Os 13 testes SQL de segurança também estão ausentes. Não há `supabase/tests/`. Não há arquivos de correções P0 verificáveis nesta cópia.

## 3. Configuração e ambientes

- `supabase/config.jsonc` existe localmente e não foi versionado no commit atual; não foi lido para exibir valores.
- Não existe `supabase/seed.sql`.
- Não existe `supabase/tests/`.
- Não existe `docs/contracts/`.
- `.env`, `.env.local`, `env.download` e `env.example` existem ou são referências de ambiente, mas seus valores não foram lidos nem exibidos. Nenhum segredo foi usado nesta auditoria.
- `supabase/README.md` registra que `config.jsonc` declara seed habilitado em `./seed.sql`, que não existe, e Auth/signup habilitados para ambiente local. Não executar `supabase start` nem `db reset` antes de revisar.

## 4. Documentação encontrada

### `docs/00-project`

- `LEGACY_INVENTORY.md`
- `PROJECT_CHARTER.md`
- `ROADMAP.md`
- `SCOPE.md`

### `docs/01-architecture`

- `ADR/README.md`
- `CONTRACTS_V0.2.md`
- `CORE_PEOPLE_IAM.md`
- `DISPATCHER_CONTRACT.md`
- `DOMAIN_BOUNDARIES.md`
- `MULTITENANCY.md`
- `PEOPLE_CORE_CONTRACT.md`
- `SYSTEM_ARCHITECTURE.md`
- `CHECK_BOULER_24H/CHECK_BOULER_24H.pdf` (não rastreado, cópia do PDF encontrado)

### `docs/02-database`

- `DATA_DICTIONARY.md`
- `DATABASE_OVERVIEW.md`
- `MIGRATION_POLICY.md`
- `SCHEMA_CONTRACTS.md`
- `MIGRATION_DRAFT_001_CORE_PEOPLE_CMS.sql` (não rastreado)

### `docs/03-security`

- `AUTHENTICATION_CONTRACT.md`
- `IAM_RBAC_CONTRACT.md`
- `PERMISSION_MATRIX.md`
- `RBAC_MODEL.md`
- `RLS_POLICY_DESIGN.md`
- `RLS_SECURITY_CONTRACT.md`
- `SECURITY_CHECKLIST.md`

### `docs/07-reports`

- `CONTRACTS_V0.2_TECHNICAL_REVIEW.md`
- `GATE_0.1_FOUNDATION.md`
- `GATE_0_AUDIT.md`
- `GATE-0.1.md`
- `GATE-0.md`

### Áreas vazias ou apenas README

- `docs/04-frontend/README.md`
- `docs/05-integrations/README.md`
- `docs/06-operations/README.md`
- `docs/contracts/` não existe.

## 5. Cobertura por domínio

| Domínio | Contrato/documentação | SQL existente | Lacunas principais |
| --- | --- | --- | --- |
| CORE | `SCHEMA_CONTRACTS`, `CORE_PEOPLE_IAM`, `MULTITENANCY`, `DOMAIN_BOUNDARIES`, `SYSTEM_ARCHITECTURE` | Rascunho com `tenants`, `organizations`, `units`, `tenant_settings`, `organization_settings` | `platform_owners`, `platform_settings`, `modules`, `tenant_modules`; nenhuma migration oficial |
| PEOPLE | `PEOPLE_CORE_CONTRACT`, `SCHEMA_CONTRACTS`, `CORE_PEOPLE_IAM` | Rascunho com `people`, `profiles`, `contacts`, `addresses`, `organization_links` | `person_documents`; nenhuma migration oficial |
| IAM/RBAC | `IAM_RBAC_CONTRACT`, `RBAC_MODEL`, `PERMISSION_MATRIX`, `CONTRACTS_V0.2` | Nenhum SQL; schema documenta `app_users`, `roles`, `permissions`, `role_permissions`, `rules`, `role_rules`, `user_roles`, `user_permission_overrides` | `sessions`, `authentication_events`, `mfa_methods`, integração com `core.platform_owners`; nenhuma migration |
| CONTEXT | Discussão em `DISPATCHER_CONTRACT`, `MULTITENANCY`, `CONTRACTS_V0.2`; não há contrato dedicado | Schema documenta `dispatcher.contexts` e `dispatcher.user_contexts` | Schema `context`, `execution_contexts`, `active_contexts`, `context_switch_events`, `context_policies`; nenhuma migration |
| DISPATCHER | `DISPATCHER_CONTRACT`, `CONTRACTS_V0.2` | Schema documenta `dispatcher.contexts` e `dispatcher.user_contexts` | `routes`, `actions`, `resources`, `policies`, `module_registry`, `permission_cache`, `execution_logs`; nenhuma migration |
| AUDIT | `RLS_SECURITY_CONTRACT`, `SCHEMA_CONTRACTS` | Schema documenta `audit.events` | `event_types`, `security_events`, `access_logs`, `retention_policies`; nenhuma migration |
| CMS | Apenas rascunho SQL e contratos v0.2/revisão; sem contrato formal de CMS completo | Rascunho com `pages`, `page_blocks`, `media`, `menus`, `nav_items` | Versões, templates, navegação, mídia, banners, SEO, redirects, categorias, posts, revisões, publicações e traduções; nenhuma migration oficial |
| COMMERCE / SALES / PAYMENTS | Sem contrato/SQL encontrado | Nenhum | Catálogo, preços, estoque, carrinho, checkout, pedidos, pagamentos, reembolsos, conciliação |
| INTEGRATIONS / ANALYTICS | Sem contrato/SQL encontrado | Nenhum | APIs, webhooks, jobs, eventos, indicadores, relatórios |
| SUPPORT / CRM / BILLING / SHIPPING / SEARCH / OBSERVABILITY / COMPLIANCE / FEATURE_FLAGS | Sem contrato/SQL encontrado | Nenhum | Especificação por domínio |

## 6. Funções, triggers, RLS, grants e relacionamentos

- Não há SQL de funções, triggers, policies RLS ou grants.
- O rascunho SQL cria tabelas, constraints, índices e habilita RLS em 15 tabelas, mas não cria policies. O efeito é negação de acesso para papéis sujeitos a RLS.
- `SCHEMA_CONTRACTS` documenta tabelas, colunas, chaves, FKs, checks e índices, mas não é DDL executável.
- `RLS_POLICY_DESIGN` descreve funções auxiliares e princípios, não SQL executável aprovado.
- `SECURITY_CHECKLIST.md` está como checklist não atestado.
- Não há testes SQL, testes RLS ou suíte de 13 testes.
- Relacionamentos documentados: `core.tenants` → `organizations` → `units`; `people.people` → `profiles`, `contacts`, `addresses`, `organization_links`; `organization_links` liga pessoa a organização e opcionalmente a unidade; `cms.pages` → `page_blocks`; `cms.menus` → `nav_items`.
- O rascunho não modela `platform_owners`, `context`, `iam`, auditoria completa nem os domínios comerciais.
- A documentação reconhece pendências de `updated_at` automático, integridade cross-tenant de `nav_items`, associação de mídia, ciclo de vida e cardinalidade.

## 7. Riscos e divergências

1. Não há migrations ou testes SQL reproduzíveis; qualquer implementação feita de memória pode divergir do trabalho de casa.
2. O rascunho não é oficial e tem pendências de revisão: `updated_at` sem trigger, integridade cross-tenant de `nav_items`, associação de mídia, ausência de `platform_owners`, IAM/context e auditoria completa.
3. `supabase/config.jsonc` aponta para `./seed.sql` inexistente; não executar `supabase start`/`db reset` antes de revisar.
4. Estado remoto não auditado nesta sessão; não presumir vazio, com migrations aplicadas ou sem migrations.
5. Arquivos não rastreados e o PDF de CHECK BOULER 24H devem ser preservados; não apagar, substituir ou sobrescrever.
6. O rascunho SQL não deve virar migration oficial sem revisão, testes e consolidação com o trabalho de casa.

## 8. O que precisa ser recuperado do outro computador

Prioridade máxima:

- `supabase/migrations/` completo, incluindo alterações locais/untracked.
- `supabase/tests/` e os 13 testes SQL, se existirem.
- `docs/01-architecture/`, `docs/02-database/`, `docs/07-reports/` e `docs/contracts/` se existirem.
- Correções P0, histórico de aplicação remota, checksums e manifesto.
- Stashes/worktrees relevantes, se houver.

Formato aceito: repositório/branch/commit no GitHub, ZIP ou patch. Não incluir `.env`, senhas, tokens, `service_role` ou credenciais. Um manifesto com caminho, tamanho, SHA-256 e status (rastreado/local/ignorado) ajuda a comparar.

## 9. Plano de consolidação

1. Inventariar o trabalho de casa e o desta cópia.
2. Comparar por ID, conteúdo, SHA-256, dependências, objetos aplicados e histórico remoto.
3. Não escolher apenas pela numeração; resolver conflitos sem sobrescrever.
4. Migration aplicada não será reescrita arbitrariamente; divergências serão corrigidas por migrations corretivas, após análise.
5. Consolidar uma única sequência oficial na `main`, com manifesto e dependências.
6. Validar em PostgreSQL local do zero, executando os testes SQL/segurança quando recuperados.
7. Fazer auditoria remota somente leitura, com autenticação autorizada.
8. Preparar deploy somente após revisão e autorização explícita.
9. Não criar tabelas de e-commerce/CMS nem avançar em páginas antes da fundação validada.

## 10. Conclusão

Nesta cópia, **não há migrations SQL oficiais nem testes SQL**. Existe apenas um rascunho não aplicado. A arquitetura documental existe, mas a implementação do banco não está consolidada. O próximo marco é recuperar e comparar o trabalho de casa, fechar o contrato mestre e validar a sequência oficial localmente. Nada deve ser aplicado remotamente sem autorização.
