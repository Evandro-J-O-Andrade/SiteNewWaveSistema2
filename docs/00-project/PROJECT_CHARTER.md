# PROJECT_CHARTER.md

## Projeto

- **Nome lógico:** New Wave Sistemas Digitais — plataforma institucional e comercial
- **Repositório de trabalho:** `Evandro-J-O-Andrade/SiteNewWaveSistema2`
- **Branch:** `main`
- **Status:** GATE 0 documentado; aplicação do GATE 0.1 revalidada localmente, com configuração Supabase local pendente de revisão; contratos v0.2 permanecem `AJUSTAR`, sem aprovação formal
- **Data:** 24/12/2026

## Propósito

Substituir o site estático atual por uma plataforma profissional, segura, database-driven e preparada para:

- apresentar institucionalmente a New Wave Sistemas Digitais;
- permitir administração de conteúdo sem alterar código;
- apresentar serviços, soluções, portfólio e conteúdo;
- evoluir para catálogo e vendas online;
- sustentar produtos e sistemas futuros da marca;
- servir de referência técnica para projetos de clientes, sem misturar dados.

## Promessa

A New Wave deixará de apresentar uma estrutura antiga e passará a demonstrar, com o próprio site, a capacidade de construir sistemas digitais modernos, acessíveis, rápidos e organizados.

## Objetivos

1. Preservar o legado e o patrimônio visual/comercial da marca.
2. Criar uma fundação técnica segura, com PostgreSQL como fonte de verdade.
3. Implementar autenticação, perfis, papéis, permissões e contexto de atuação reais.
4. Construir CMS database-driven para páginas, seções, mídia, menus e SEO.
5. Preparar catálogo e e-commerce sem inventar operações comerciais não definidas.
6. Entregar SEO técnico, performance, acessibilidade e PWA.
7. Documentar decisões, contratos, migrações e riscos.
8. Evoluir em gates controlados, com testes e validação antes de cada etapa.

## Não objetivos inicialmente

- Não construir um SaaS multi-tenant para outros clientes antes de validar a operação da New Wave.
- Não integrar Shopee ou Mercado Livre por API sem conexão real, contrato e validação.
- Não implementar pagamento fictício ou checkout simulado.
- Não criar dashboard com dados fictícios.
- Não migrar dados antigos para o banco sem auditoria e origem comprovada.
- Não apagar ou sobrescrever o legado.
- Não executar migrations remotas, deploys ou alterações destrutivas sem autorização explícita.

## Princípios arquiteturais

- O banco é a fonte de verdade.
- A interface nunca simula dados, permissões, usuários, tenants ou funcionalidades.
- Não usar `localStorage` como fonte de verdade de dados, sessão, identidade, tenant ou permissão.
- Preferir TypeScript, Next.js, React e Supabase como base inicial.
- Separar legado, documentação, banco, aplicação e testes.
- Aplicar autorização no servidor e no banco, não apenas no frontend.
- Usar RLS como camada efetiva de isolamento e autorização.
- Prefirir soluções pequenas, testáveis e extensíveis.
- Manter textos e documentação em português brasileiro.

## Escopo resumido

- Auditoria do repositório, do legado e do banco (quando houver acesso).
- Contrato arquitetural e modelo de domínios.
- Fundação `core`, `people`, `iam`, `dispatcher` e `audit`.
- CMS institucional e painel administrativo.
- Catálogo e e-commerce em fase posterior, conforme operacional definido.
- SEO técnico, metadata, sitemap, robots, manifest, JSON-LD e performance.
- Testes unitários, integração, RLS, RBAC, isolamento, E2E e acessibilidade.

## Critérios de sucesso

- Fundação documentada e versionada.
- Migrations locais revisadas, sem aplicação remota autorizada.
- Políticas de acesso e RLS definidas e testadas em casos negativos.
- Site público consumindo conteúdo real do banco.
- Administração com permissões reais.
- Build, typecheck, lint e testes críticos passando.
- Legado preservado e rastreável.
- Decisões registradas em ADRs e relatórios de gate.

## Restrições e dependências

- O estado remoto do Supabase não foi revalidado nesta etapa. Relatórios anteriores divergem; consulte `docs/02-database/DATABASE_OVERVIEW.md` sem tratar observações históricas como evidência atual.
- Um relatório histórico registrou `public.rls_auto_enable()` e o event trigger `ensure_rls`, com observação sobre privilégios de `anon` e `authenticated`; isso ainda requer confirmação remota. Nenhuma alteração de privilégio foi feita.
- Supabase CLI 3.8.0 está instalado como dependência local e `supabase/config.jsonc` existe. Não há `config.toml` nem `seed.sql`; a configuração local de Auth/signup precisa de revisão. Não iniciar/resetar o Supabase nem criar/aplicar migrations antes de resolver essas pendências e aprovar os contratos.
- A chave publishable não substitui credenciais administrativas.
- Não usar `service_role` no frontend.
- Domínio próprio ainda não configurado.
- Hospedagem atual: Netlify; Cloudflare pode ser usado para DNS/proxy.
- Pagamentos, frete, tributos e integrações com marketplaces dependem de contas e contratos.
- Dados pessoais devem seguir boas práticas de LGPD: minimização, finalidade, segurança e retenção definida.

## Fundação técnica local

- Next.js App Router, React, TypeScript strict e Tailwind CSS estão configurados sob `src/`.
- O site HTML antigo permanece em seus caminhos atuais e não foi movido nem substituído.
- Lint, typecheck, testes unitários, formatação, E2E e build local passaram na revalidação registrada em `docs/07-reports/GATE-0.1.md`.
- Os helpers Supabase foram preservados; o helper `proxy.pending.ts` não é um entrypoint automático do Next.js. Autenticação automática ainda não foi aprovada nem ativada.
- Nenhum deploy, commit ou alteração remota foi feito.

## Governança

- Trabalhar em gates.
- Não commits, pushes, deploys ou migrations remotas sem autorização.
- Não alterar produção sem autorização.
- Registrar evidências, decisões, riscos e pendências em `docs/07-reports/`.
- O responsável valida o contrato antes da implementação estrutural.
