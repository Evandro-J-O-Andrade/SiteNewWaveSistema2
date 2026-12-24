# Relatório — GATE 0

- **Data:** 2026-12-24
- **Escopo:** auditoria local e leitura do projeto Supabase.
- **Resultado:** inventário local e auditoria remota somente leitura concluídos, sem alterações.

## Objetivo

Confirmar repositório, branch, histórico, estado do worktree, tecnologias, páginas, integrações e ativos sem alterar o site publicado ou presumir o estado do banco.

## Evidências locais

- `origin` aponta para `Evandro-J-O-Andrade/SiteNewWaveSistema2`; branch `main`, acompanhando `origin/main`.
- Commit atual: `00424ab Update README.md`. As referências de branch disponíveis são `main` e `origin/main`.
- Stack original rastreada: HTML, CSS e JavaScript. A fundação Next.js foi adicionada no GATE 0.1 e está descrita em `docs/07-reports/GATE-0.1.md`.
- `server.mjs` é um servidor Node mínimo de demonstração, não uma API de aplicação.
- Páginas existentes: home, sobre, produtos, serviços, vendas, contato e pedidos, além de páginas de verificação.
- Foram identificados endpoint Formspree em código, consulta ViaCEP, montagem local de carrinho/PDF, links de WhatsApp e referências de demonstração/clientes. Nenhuma integração de marketplace, pagamento ou persistência de pedidos foi encontrada.
- SEO atual requer revisão: sitemap com URLs não confirmadas, ausência de diretiva `Sitemap:` no robots, metadata/Schema.org de exemplo e links sociais placeholder.
- A curadoria dos ativos é necessária; o repositório contém conteúdo de demonstração e referências relacionadas a terceiros. O inventário detalhado está em `docs/00-project/LEGACY_INVENTORY.md`.
- Nenhum arquivo de ambiente foi aberto. Não há arquivos de ambiente rastreados no Git. O `.gitignore` cobre nomes `.env*`, `env` e `env.*`, inclusive em subpastas; a validação de `git check-ignore` confirmou os arquivos locais examinados como ignorados.
- `AGENTS.md` já estava não rastreado e não foi alterado; `.gitignore` foi criado localmente e ainda não está commitado.

## Verificação do Supabase

- O conector Supabase está conectado e o projeto `acitnabhyppvdbqzvtqr` foi confirmado como `ACTIVE_HEALTHY`, na região `sa-east-1`, com PostgreSQL 17.12.
- Não foram encontradas tabelas, views ou buckets customizados no schema público ou no Storage.
- Não foi encontrado o schema `supabase_migrations` nem migration customizada pelo aplicativo.
- Foram confirmadas extensões `pgcrypto`, `uuid-ossp`, `pg_stat_statements`, `plpgsql` e `supabase_vault`.
- Foi encontrada a função `public.rls_auto_enable()` ligada ao event trigger ativo `ensure_rls`, que ativa RLS em novas tabelas do schema público.
- O advisor de segurança informou que essa função pode ser executada pelos roles `anon` e `authenticated`; o advisor de performance não informou findings.
- Nenhuma migration, alteração remota, alteração de policy, mudança de privilégio ou configuração de produção foi feita.
- O inventário detalhado está em `docs/02-database/DATABASE_OVERVIEW.md`.

## Arquivos deste gate

- `docs/00-project/PROJECT_CHARTER.md`
- `docs/00-project/SCOPE.md`
- `docs/00-project/ROADMAP.md`
- `docs/00-project/LEGACY_INVENTORY.md`
- `legacy/README.md`
- `docs/07-reports/GATE-0.md`
- `docs/02-database/DATABASE_OVERVIEW.md`
- `docs/02-database/MIGRATION_POLICY.md`

## Validação do GATE 0

- `git check-ignore -v` confirmou que `.env`, `.env.example`, `env.download` e `env.example` são ignorados.
- A leitura do banco foi exclusivamente `SELECT`/inventário e consulta aos advisors.
- Não foram executados testes de aplicação durante este gate; a validação da nova aplicação está em `docs/07-reports/GATE-0.1.md`.

## Riscos e pendências

1. A conexão usada permite leitura, mas migrations e alterações estruturais continuam bloqueadas sem aprovação explícita.
2. O endpoint Formspree e qualquer fluxo de pedido não foram testados em produção.
3. Catálogo, preços, estoque, meios de pagamento, logística, emissão fiscal e entrega de produtos digitais precisam de definição comercial.
4. Ativos de terceiros, cases, imagens e dados de demonstração precisam ser isolados e validados antes de migração.
5. O `.gitignore` está criado localmente, mas ainda precisa ser incluído em um commit autorizado para que a regra exista no GitHub.

## Próximo gate recomendado

Revisar o inventário real do banco e o contrato arquitetural com o proprietário. Antes da primeira migration, definir e aprovar os domínios CORE e PEOPLE, os schemas, constraints, políticas RLS e privilégios. Não criar nem aplicar migrations até aprovação explícita.
