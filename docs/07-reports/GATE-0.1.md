# Relatório — GATE 0.1

- **Data:** 2026-12-24
- **Escopo:** fundação técnica local, sem substituir o site publicado ou alterar o Supabase.
- **Resultado:** scaffold criado e validado. Os helpers de sessão foram preservados para investigação, mas o entrypoint foi retirado da convenção reconhecida pelo Next.js e não é executado automaticamente.

## Stack instalada

| Área                    | Pacotes principais                                                                         | Versões instaladas                         |
| ----------------------- | ------------------------------------------------------------------------------------------ | ------------------------------------------ |
| Framework e interface   | `next`, `react`, `react-dom`                                                               | 16.5.3, 19.3.1, 19.3.1                     |
| Tipos e compilação      | `typescript`, `@types/node`, `@types/react`, `@types/react-dom`                            | 6.0.3, 26.6.12, 19.3.4, 19.3.0             |
| CSS e UI                | `tailwindcss`, `@tailwindcss/postcss`, `radix-ui`, `shadcn`, `lucide-react`, `next-themes` | 4.3.5, 4.3.5, 1.9.1, 4.24.1, 1.96.0, 0.4.6 |
| Supabase                | `@supabase/ssr`, `@supabase/supabase-js`                                                   | 0.12.7, 2.121.0                            |
| Formulários e validação | `react-hook-form`, `@hookform/resolvers`, `zod`                                            | 7.94.0, 7.0.27, 4.6.7                      |
| Dados e tabelas         | `@tanstack/react-query`, `@tanstack/react-table`                                           | 5.108.9, 9.3.7                             |
| Visualização e datas    | `recharts`, `date-fns`                                                                     | 3.11.3, 4.4.0                              |
| Testes                  | `vitest`, `@testing-library/react`, `@testing-library/jest-dom`, `@playwright/test`        | 5.1.2, 16.3.3, 8.0.0, 1.66.1               |
| Qualidade               | `eslint`, `eslint-config-next`, `prettier`, `prettier-plugin-tailwindcss`                  | 10.17.0, 16.5.3, 3.10.3, 0.8.1             |

O TypeScript 6.0.3 foi usado porque `eslint-config-next` 16.5.3 declara suporte a TypeScript `>=4.8.4 <6.1.0`. O lockfile registra a árvore resolvida. A instalação informou zero vulnerabilidades no audit.

## Estrutura e arquivos

- `src/app/`: App Router, layout, estilos base e página local de validação.
- `src/components/`: provedor e alternância de tema.
- `src/lib/supabase/`: clientes distintos de navegador e servidor e validação das variáveis de ambiente.
- `tests/e2e/`: smoke test do navegador e persistência do tema.
- `supabase/README.md`: registra que não há migrations locais nem config CLI nesta etapa.
- Configuração de Next, TypeScript strict, Tailwind 4/PostCSS, ESLint, Prettier, Vitest e Playwright.
- `package.json` e `package-lock.json`: scripts e dependências fixadas.

Na validação original, não foi criado `.env.example`: a regra solicitada ignora todos os arquivos `.env*`, `env` e `env.*`. Nesta revalidação, `.env.example` existe localmente, mas continua ignorado; seu conteúdo não foi lido, portanto não se afirma que seja um exemplo seguro. Os nomes necessários estão documentados no README; não compartilhar nem versionar arquivos de ambiente.

## Supabase e tema

- O cliente de navegador usa `createBrowserClient`; o servidor usa `createServerClient` e leitura de cookies no contexto server-side.
- As variáveis usadas são `NEXT_PUBLIC_SUPABASE_URL` e `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`. Se faltarem quando o cliente for chamado, o erro é explícito.
- Não foram adicionadas chaves ao código. O build detectou um arquivo `.env` local automaticamente; seu conteúdo não foi aberto, impresso ou copiado por esta tarefa, e não houve deploy.
- A autenticação administrativa e a autorização real ainda dependem do contrato IAM/RBAC. `getUser()` verifica uma sessão, mas não estabelece RBAC, tenant ou permissões.
- `next-themes` inicia conforme o sistema e permite alternância manual persistida. Light e Dark usam o mesmo conjunto de tokens.
- O pacote CLI shadcn e Radix foram instalados. A configuração do CLI exibiu seleção de preset visual; não foi escolhido preset nem gerado `components.json`, para não fixar uma direção visual sem aprovação. A configuração e os componentes serão definidos no gate de design system.
- `src/lib/supabase/middleware.ts` contém `updateSession()`, que chama `supabase.auth.getUser()` e renova cookies. `src/lib/supabase/proxy.pending.ts` contém o entrypoint que delegava a essa função.
- Por decisão do proprietário, ambos os arquivos foram preservados para investigação. O entrypoint foi colocado sob o nome `proxy.pending.ts`, que não é reconhecido pelo Next.js; não há `src/proxy.ts` ativo. A integração não foi aprovada como autenticação/autorização da aplicação.
- O build Next 16 foi concluído sem aviso de depreciação de `middleware` e sem executar a atualização de sessão. A ativação futura exige revisão do contrato de sessão/IAM e do escopo de autorização.

## Preservação e limites

- Nenhum arquivo de `html/`, `css/`, `js/` ou `img/` foi movido ou apagado. A página HTML publicada permanece separada da nova rota Next em `src/app/`.
- Os arquivos antigos não são importados para a aplicação nova.
- Não foi criado nem aplicado qualquer schema, policy, seed ou migration remota.
- Não houve deploy, commit ou push.
- Os testes E2E foram repetidos com o entrypoint inativo; os testes exercitaram apenas a página inicial e a preferência de tema. Nenhuma escrita em tabelas ou alteração de configuração Supabase foi feita nesta tarefa.
- Uma alteração em `.vscode/settings.json` apareceu durante a sessão; ela não foi feita por esta tarefa nem revertida.
- O cache TypeScript e saídas do Next/Playwright estão no `.gitignore`.

## Validação executada

| Comando                    | Resultado                                                                                         |
| -------------------------- | ------------------------------------------------------------------------------------------------- |
| `npm.cmd run lint`         | Aprovado                                                                                          |
| `npm.cmd run typecheck`    | Aprovado                                                                                          |
| `npm.cmd run test`         | Aprovado: 3 testes                                                                                |
| `npm.cmd run test:e2e`     | Aprovado: 2 testes Chromium, com o entrypoint de sessão inativo                                   |
| `npm.cmd run build`        | Aprovado: rotas `/` e `/_not-found` geradas estaticamente; sem aviso de depreciação do middleware |
| `npm.cmd run format:check` | Aprovado                                                                                          |
| `git check-ignore -v`      | `.env`, `.env.example`, `env.download` e `env.example` ignorados                                  |

O Playwright exigiu instalar Chromium localmente. O teste de desenvolvimento também exibiu um aviso Watchpack sobre `D:\BlueStacks_nxt`, mas concluiu com sucesso.

## Revalidação atual — 24/12/2026

Esta execução substitui qualquer inferência baseada somente nos resultados históricos acima.

- Ambiente: Node.js `v26.14.0`, npm `11.21.3`; o requisito declarado no `package.json` (`>=22.12.0`) é atendido.
- `npm.cmd ls --depth=0`: todas as dependências de primeiro nível declaradas estão instaladas e resolvidas.
- Lint, typecheck, testes unitários (3), `format:check` de código-fonte, build e E2E (2 testes Chromium) passaram novamente.
- O build gerou `/` e `/_not-found` estaticamente, sem detectar Proxy/Middleware ativo. O E2E em servidor local passou com aviso Watchpack `lstat 'D:\BlueStacks_nxt'`.
- `src/proxy.ts` continua ausente; `src/lib/supabase/proxy.pending.ts` e o helper de sessão continuam preservados.
- `tsconfig.json` exclui `legacy`; ESLint ignora `legacy`; a busca em `src/` e `tests/` não encontrou importações do legado. O build produziu somente as rotas da nova aplicação.
- `git ls-files` encontrou 89 arquivos rastreados sob `html/`, `css/`, `js/`, `img/` e `legacy/`. `git diff --ignore-space-at-eol` não mostrou diferenças de conteúdo em `pedido.json` e `server.mjs`; ambos ainda aparecem como modificados no status Git normal.
- `git check-ignore -v --no-index` confirmou exclusão de `.env`, `.env.local`, `.env.example`, `env.download`, `env.example` e `src/.env.local`, sem ler valores.
- `.env.example` existe localmente, mas está ignorado. O conteúdo não foi aberto; placeholders seguros não foram confirmados.
- `supabase/config.jsonc` existe. Não há `supabase/config.toml` nem `supabase/seed.sql`. O JSONC declara `db.seed.enabled: true` e referencia `./seed.sql`; a compatibilidade/configuração da CLI não foi exercitada e nenhum comando `supabase start`/`db reset` foi executado.
- O mesmo JSONC declara Auth e signup habilitados para o ambiente local. Isso não comprova serviço local iniciado nem altera Auth remoto; nenhum serviço Supabase local foi iniciado nesta revalidação.
- A faixa peer declarada por `eslint-config-next@16.5.3` aceita ESLint `>=9.0.0` e TypeScript `>=4.8.4 <6.1.0`; as versões instaladas (`eslint@10.17.0`, `typescript@6.0.3`) satisfazem essa faixa. `npm ls --depth=0` e lint passaram.
- A saída do build listou nomes de arquivos de ambiente detectados pelo Next.js; nenhum valor foi impresso ou inspecionado manualmente.

Esta revalidação cobre a fundação Next local; não comprova o estado atual do Supabase remoto, não escolhe um preset shadcn, não cria `components.json` e não aprova a integração de sessão.

## Fechamento do GATE 0.1

**Status local:** a fundação Next.js foi revalidada: lint, typecheck, testes unitários, `format:check`, build e E2E passaram; o build gerou somente `/` e `/_not-found`; `src/proxy.ts` não existe; `proxy.pending.ts` permanece inativo; `tsconfig.json` exclui `legacy`; ESLint ignora `legacy`; não há imports do legado em `src/` ou `tests/`. Não há migrations nem seed SQL. Porém, `supabase/config.jsonc` referencia um seed inexistente e declara Auth/signup locais habilitados. A configuração do banco local precisa ser resolvida antes de iniciar Supabase local ou executar reset.

**Decisão:** validação da aplicação Next local aprovada tecnicamente; preparação do banco Supabase local permanece pendente. Esta execução não aprovou formalmente o GATE 0.1 nem a v0.2.

**Pendências técnicas encontradas nesta revalidação:**

- `supabase/config.jsonc` aponta `./seed.sql`, mas não existe `supabase/seed.sql`; ajustar ou desabilitar o seed antes de iniciar/resetar banco local. Não criar seed fictício.
- `.env.example` existe, mas está ignorado para cumprir a regra de não versionar arquivos de ambiente. Não foi inspecionado; não remover a regra nem versioná-lo sem autorização explícita.
- O build e lint passaram com as versões instaladas e a faixa peer declarada por `eslint-config-next`; nenhum conflito de peer foi reproduzido por `npm ls`.
- `pedido.json` e `server.mjs` ainda aparecem modificados no status Git, mas `git diff --ignore-space-at-eol` não mostrou diferenças de conteúdo; não foram alterados nesta revalidação.

**Bloqueio do GATE 1:** a auditoria remota somente leitura depende de autenticação/vínculo do Supabase CLI. Sem isso, não executar `link`, `db push`, `db reset` nem consultas remotas. O mapa CORE/PEOPLE/IAM/Dispatcher/RLS permanece pendente de evidência remota e de fechamento do contrato v0.2.

## Pendências

1. Escolher um preset visual shadcn e aprovar tokens/componentes no gate de design.
2. Receber as chaves publicáveis do ambiente e configurá-las localmente em `.env.local`; não enviar segredos pelo chat.
3. Projetar e revisar a atualização de sessão/auth e autorização quando o contrato IAM/RBAC for aprovado; não ativar o entrypoint antes dessa revisão.
4. Definir o contrato de banco antes de criar `supabase/config.toml` ou migrations.
5. Confirmar a origem e revisar os dois arquivos preservados antes de qualquer integração futura.
6. Planejar o cutover da hospedagem com aprovação explícita; o Netlify atual não foi alterado.
