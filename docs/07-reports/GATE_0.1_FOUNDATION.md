# GATE_0.1_FOUNDATION.md

> **Snapshot histórico:** este relatório registra o estado da fundação em uma execução anterior. Desde então, o entrypoint foi desativado: `src/proxy.ts` não existe e o helper está em `src/lib/supabase/proxy.pending.ts`. Para o estado local revalidado, pendências atuais e decisões de gate, consulte [`GATE-0.1.md`](./GATE-0.1.md). As afirmações abaixo sobre `.env.local`, proxy ativo e validações são registros históricos, não uma verificação desta revisão.

## Metadados

- Data: 24/12/2026
- Projeto: New Wave Sistemas Digitais
- Escopo: fundação técnica local, dependências oficiais, clientes Supabase, tema e validação
- Rodou somente no ambiente local; sem migrations remotas, `db push`, `db reset`, deploy ou alterações no banco.

## 1. Estado inicial

- Repositório: `Evandro-J-O-Andrade/SiteNewWaveSistema2`, branch `main`.
- Existia um scaffold Next.js já preparado por etapa anterior: `package.json`, `src/app`, `src/lib/supabase`, configs de build/testes e `node_modules`.
- Não havia `middleware.ts`/`proxy.ts`, validação Zod de env nem `.env.local`.
- O site legado estático permanece na raiz, preservado.
- Supabase CLI não estava instalado e não havia login/link configurado no terminal.

## 2. Instalação controlada

- Adicionado `supabase@^3.8.0` em `devDependencies` para auditoria/local CLI.
- `npm.cmd install -D supabase@3.8.0` concluiu com 0 vulnerabilidades.
- Foram exibidos avisos de peer dependency do `eslint-config-next` com ESLint 10; o lint/build passaram. Registrar para revisão no próximo gate.
- Não foram instaladas bibliotecas redundantes nem atualizadas dependências runtime sem necessidade.
- `package-lock.json` atualizado.

## 3. Fundação técnica

### Ambiente

- Node.js: `v26.14.0`
- npm: `11.21.3` (usado via `npm.cmd` por política de execução do PowerShell)
- Supabase CLI: `3.8.0`
- Next.js: `16.5.3`
- React: `19.3.1`
- TypeScript: `6.0.3`

### Arquivos

- `.env.local` criado a partir de `.env` (valores conferem com o project ref informado). Ignorado pelo git.
- `.env.example` permanece com placeholders.
- `src/lib/supabase/env.ts`: validação Zod de `NEXT_PUBLIC_SUPABASE_URL` e `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`, com erro descritivo.
- `src/lib/supabase/server.ts`: cliente servidor com `setAll` para escrita de cookies em Server Actions/Route Handlers, com fallback para Server Component.
- `src/lib/supabase/middleware.ts`: lógica de refresh de sessão.
- `src/proxy.ts`: proxy Next.js 16 (antes middleware) para refresh de sessão. Runtime Node.js; a convenção `middleware` é depreciada.
- `src/lib/supabase/env.test.ts`: testes de env válida e inválida.

### Decisão Next.js 16

O build inicial alertou que `middleware` foi depreciado em favor de `proxy`. Migrou-se para `src/proxy.ts` e export `proxy`, mantendo o matchers e a lógica de cookies. O build passou sem alerta de depreciação.

## 4. Validação

Comandos executados:

- `npm.cmd run typecheck` — passou.
- `npm.cmd run lint` — passou.
- `npm.cmd test` — 2 arquivos, 3 testes passaram.
- `npm.cmd run build` — build production passou.

Build gerou:

- Rotas: `/` estática e `/_not-found`.
- `Proxy (Middleware)` ativo.
- Sem alerta de depreciação de middleware.

## 5. Supabase CLI e vínculo

- `npx supabase init` criou `supabase/config.jsonc` e `supabase/.gitignore` (CLI 3.8.0 usa `config.jsonc`).
- `supabase link --project-ref acitnabhyppvdbqzvtqr` falhou com `AccessTokenRequiredError`.
- Não há `SUPABASE_ACCESS_TOKEN` no ambiente nem sessão de login no terminal.
- Não foram executadas migrations, `db push`, `db reset` ou alterações remotas.
- O estado do banco remoto continua não confirmado nesta etapa.

Para liberar a auditoria de banco, o responsável deve executar, no terminal:

```bash
supabase login
supabase link --project-ref acitnabhyppvdbqzvtqr
```

Alternativamente, fornecer um access token por variável de ambiente segura, sem colar credenciais no chat.

## 6. Legado

- Arquivos legado preservados.
- Nenhuma migration remota ou alteração de dados.
- Há alterações de configuração/workspace fora do legado (`.vscode/settings.json`, `README.md`) não commitadas; não foram usadas para mascarar mudanças de legado.
- O snapshot `legacy/site-antigo/` ainda não foi criado; a raiz permanece como referência/publicação atual até cutover autorizado.

## 7. Pendências

1. Autenticar o Supabase CLI e vincular o project ref.
2. Executar a auditoria somente leitura de schemas, RLS, Auth, Storage e migrations.
3. Revisar os avisos de peer dependency do ESLint.
4. Aprovar o GATE 0.1 e seguir para o GATE 1/contrato de banco.
5. Definir catálogo comercial, pagamento, frete/fiscal e domínio/hospedagem.
