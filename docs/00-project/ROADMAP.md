# ROADMAP.md

## Princípio

Executar em gates. Cada gate tem objetivo, entregas, evidências, critérios de saída e pendências. Não avançar sobre bloqueador crítico. Não executar ação remota destrutiva ou de produção sem autorização.

## Visão geral

| Gate | Foco                                        | Status                                                                                                       |
| ---- | ------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| 0    | Auditoria de repositório, legado e Supabase | Parcial: documentação concluída; estado do banco a confirmar (relatório paralelo + divergência de permissão) |
| 0.1  | Fundação técnica e dependências             | Aplicação revalidada localmente; configuração Supabase local pendente; aprovação formal pendente             |
| 0.2  | Contratos de autenticação e autorização     | `CONTRACTS_V0.2.md` consolidado, status `AJUSTAR`; aprovação pendente                                        |
| 1    | Contrato de banco e arquitetura detalhada   | Pendente                                                                                                     |
| 2    | CORE + PEOPLE                               | Pendente                                                                                                     |
| 3    | IAM + RBAC + DISPATCHER                     | Pendente                                                                                                     |
| 4    | Segurança, RLS e auditoria                  | Pendente                                                                                                     |
| 5    | CMS, frontend e design system               | Pendente                                                                                                     |
| 6    | Comércio e produção                         | Pendente                                                                                                     |

## GATE 0 — Inventário e auditoria

**Objetivo:** entender o presente sem destruir nada.

**Entregas:**

- `docs/00-project/PROJECT_CHARTER.md`
- `docs/00-project/SCOPE.md`
- `docs/00-project/ROADMAP.md`
- `docs/00-project/LEGACY_INVENTORY.md`
- `legacy/README.md`
- `docs/02-database/DATABASE_OVERVIEW.md`
- `docs/02-database/MIGRATION_POLICY.md`
- `docs/07-reports/GATE-0.md`

**Critérios de saída:**

- Repositório, branch, arquivos, dependências e estado do working tree mapeados.
- Legado inventariado sem alterações destrutivas.
- Banco mapeado somente se houver acesso autenticado; caso contrário, bloqueio registrado.
- Estado real do banco e política inicial de migrations documentados.
- Próximo gate definido.

**Resultado remoto (histórico):** relatórios anteriores registram o projeto como ativo e sem tabelas públicas, buckets ou migrations customizadas. O estado remoto não foi revalidado nesta etapa; nenhuma alteração remota foi feita. Consulte `docs/02-database/DATABASE_OVERVIEW.md` para divergências e pendências.

## GATE 0.1 — Fundação técnica local

**Objetivo:** preparar a aplicação nova e as ferramentas locais sem substituir o site publicado.

**Entregas:**

- Next.js App Router, React, TypeScript strict e Tailwind CSS.
- Tema claro/escuro, com preferência inicial pelo sistema e alternância manual.
- Clientes Supabase separados para navegador e servidor, sem credenciais incorporadas.
- Dependências e lockfile; scripts de lint, typecheck, testes unitários, E2E e build.
- O site e os ativos antigos continuam nos caminhos atuais, fora de `src/`.

**Critérios de saída:** lint, typecheck, testes e build locais aprovados; nenhuma migration ou publicação.

**Status:** lint, typecheck, testes, formatação, build e E2E da aplicação foram revalidados com sucesso. A configuração Supabase local ainda requer revisão: `config.jsonc` aponta para `seed.sql` ausente e declara Auth/signup local habilitados. Isso não constitui aprovação formal do gate; não iniciar/resetar serviços locais até resolver a configuração.

**Evidências:** `docs/07-reports/GATE-0.1.md`.

## GATE 0.2 — Contratos de autenticação e autorização

**Objetivo:** revisar a coerência entre autenticação, PEOPLE, CORE, IAM/RBAC, Dispatcher, RLS e auditoria antes de definir o contrato detalhado do banco.

**Estado:** os cinco contratos foram consolidados em `docs/01-architecture/CONTRACTS_V0.2.md`, mas o resultado permanece `AJUSTAR` e aguarda aprovação explícita. Decisões aprovadas, propostas, evidências confirmadas e pendências devem continuar distinguidas.

**Revisão:** [Relatório técnico item a item](../07-reports/CONTRACTS_V0.2_TECHNICAL_REVIEW.md). O relatório não substitui aprovação do responsável.

**Critérios de saída:** resolver os itens `AJUSTAR`/bloqueadores e obter aprovação do responsável. Até lá, não iniciar auditoria remota do GATE 1, migrations, integração automática de autenticação ou alteração do banco.

## GATE 1 — Contrato de banco e arquitetura detalhada

**Objetivo:** transformar a proposta em contrato verificável.

**Entregas:**

- ERD e data dictionary completos das tabelas prioritárias.
- Convenções de nomes, tipos, chaves, constraints, índices e timestamps.
- Política de migrations e de seed.
- Matriz de acesso por tabela e papel.
- Casos de teste de RLS/RBAC/isolamento.
- ADR das decisões-chave.

**Critérios de saída:** contrato revisado pelo responsável; migrations locais preparadas; nenhuma execução remota.

## GATE 2 — CORE + PEOPLE

**Objetivo:** criar o núcleo organizacional e o cadastro central de pessoas.

**Entregas:**

- Tabelas e constraints de tenants, organizações, unidades, pessoas, perfis e contatos.
- Funções/triggers de atualização de timestamps, quando justificados.
- RLS inicial e testes.
- Seed somente de dados de desenvolvimento, nunca dados comerciais fictícios.

**Critérios de saída:** integridade referencial, isolamento e testes passando; revisão local.

## GATE 3 — IAM + RBAC + DISPATCHER

**Objetivo:** construir identidade, autorização granular e contexto de atuação.

**Entregas:**

- Roles, permissões, regras, atribuições e escopos.
- Resolução de permissões no servidor/banco.
- Contextos de atuação e validação de vínculos.
- Testes de usuário sem vínculo, vínculo expirado, múltiplas unidades, acesso cruzado e permissão negada.

**Critérios de saída:** autorização efetiva no banco; casos negativos passando; sem confiança no frontend.

## GATE 4 — Segurança e auditoria

**Objetivo:** validar RLS, isolamento, auditoria e operação segura.

**Entregas:**

- Testes de IDOR, tenant cruzado, contexto expirado e princípio menor privilégio.
- Política de auditoria, retenção e acesso.
- Checklist de segurança e configuração de headers/CSP quando aplicável.
- Relatório de riscos e correções.

**Critérios de saída:** evidências de testes e riscos aceitos/registrados.

## GATE 5 — CMS, frontend e design system

**Objetivo:** construir o site e o painel sobre a fundação validada.

**Entregas:**

- Next.js + TypeScript + Tailwind, layout, design system, temas e componentes.
- Rotas públicas e admin consumindo o banco.
- Metadata, sitemap, robots, manifest e JSON-LD.
- Workflow editorial e permissões reais.
- Testes de build, lint, typecheck, E2E e acessibilidade.

**Critérios de saída:** build verde, conteúdo real publicado, permissões validadas, SEO/performance verificados.

## GATE 6 — Comércio e produção

**Objetivo:** evoluir para vendas online e publicar com segurança.

**Entregas:**

- Catálogo, carrinho, checkout, pagamentos, frete, pedidos e fiscal conforme definido.
- Integrações reais e testadas.
- Domínio/DNS, deploy, monitoramento, backup e rollback.
- Cutover controlado, mantendo legado/fallback.

**Critérios de saída:** operação validada, testes e monitoramento ativos, autorização de publicação.

## Regras de execução

- Não commits, pushes, deploys ou migrations remotas sem autorização.
- Não alterar produção sem autorização.
- Não apagar legado.
- Não criar dados comerciais fictícios.
- Não modificar testes para fazer pipeline passar.
- Documentar arquivos criados/alterados, decisões, evidências, testes, riscos e pendências.
