# Projeto: SiteNewWaveSistema2

## Idioma

- Todas as respostas e conteúdos gerados devem estar em português brasileiro (pt-BR).
- Mantenha textos visuais, documentação, comentários para humanos e rascunhos em pt-BR.
- Não traduza caminhos, comandos, identificadores, APIs, dependências, nomes próprios ou termos técnicos consagrados.
- Se o usuário pedir outro idioma explicitamente, siga o pedido; caso contrário, use pt-BR.

## Projeto

Site institucional e plataforma comercial da New Wave Sistemas Digitais. O site atual é estático (HTML/CSS/JS). A meta é reconstruir com Next.js + TypeScript + Supabase, CMS database-driven, segurança/RLS, SEO e evolução para e-commerce, preservando o legado.

## Regras de legado

- `legacy/` é histórico e isolado; não participa do build.
- Preservar arquivos originais; não importar código antigo para `src/`.
- Não misturar migrations antigas com as novas.
- Não usar dados antigos como dados reais do banco.
- Migrar conteúdo/mídia só após validar utilidade, direitos e qualidade.
- Excluir legado somente após auditoria e autorização explícita.

## Arquitetura e segurança

- Banco é a fonte de verdade; não usar localStorage como fonte de dados/sessão/identidade/permissões.
- Não simular dados, permissões, tenants ou funcionalidades.
- Supabase/PostgreSQL com RLS; autorização no servidor/banco, não apenas no frontend.
- Não usar `service_role` no cliente; segredos no servidor.
- Não confiar em `tenant_id`, papel ou contexto vindos do cliente.
- Começar por `core`, `people`, `iam`, `dispatcher` e `audit`; CMS/catalog/commerce depois.
- Migrations pequenas, sequenciais e revisadas; sem remoto sem autorização.

## Gates e execução

- GATE 0: auditoria de repositório/legado/Supabase (leitura).
- GATE 1: contrato de banco/arquitetura.
- GATE 2: CORE + PEOPLE.
- GATE 3: IAM + RBAC + DISPATCHER.
- GATE 4: segurança/RLS/auditoria.
- GATE 5: CMS/frontend/design system.
- GATE 6: comércio/production.

Não commits, pushes, deploys, migrations remotas ou alterações de produção sem autorização. Não apagar legado. Não modificar testes para fazer pipeline passar.

## Estado atual

- Documentação de GATE 0 criada em `docs/`.
- Inventário do legado em `docs/00-project/LEGACY_INVENTORY.md`.
- Scaffold Next.js local criado em `src/`; migrations ainda não criadas nem aplicadas.
- `supabase/config.jsonc` existe localmente; `config.toml` e `seed.sql` não existem. O JSONC habilita Auth/signup local e referencia um seed ausente; não iniciar/resetar o Supabase local antes de revisão.
- O estado atual do Supabase remoto precisa ser reconfirmado em auditoria somente de leitura.
- Acesso administrativo ao Supabase ainda não confirmado.
- `AGENTS.md` e `.gitignore` estão não rastreados; convencionais do projeto ainda não foram commitados.

## Documentos

- `docs/00-project/PROJECT_CHARTER.md`
- `docs/00-project/SCOPE.md`
- `docs/00-project/ROADMAP.md`
- `docs/00-project/LEGACY_INVENTORY.md`
- `docs/01-architecture/`
- `docs/02-database/`
- `docs/03-security/`
- `docs/07-reports/GATE_0_AUDIT.md`

<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.

<!-- END:nextjs-agent-rules -->

<!-- BEGIN:nextjs-agent-upgrade -->

## Next.js upgrade reminders

Upgrade reminders emitted by this project's installed Next.js CLI during `next dev` or `next build` are part of the `experimental.agentUpgrade` workflow. Follow these reminders' instructions while respecting user instructions declining upgrades.

<!-- END:nextjs-agent-upgrade -->
