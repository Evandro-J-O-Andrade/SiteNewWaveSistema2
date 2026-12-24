# New Wave Sistemas Digitais

Repositório da New Wave Sistemas Digitais. O site HTML publicado continua preservado na raiz e em `html/`, `css/`, `js/` e `img/`. A nova aplicação Next.js fica em `src/` e ainda é uma fundação local; não substituiu o site publicado.

## Requisitos

- Node.js `>=22.12.0`
- npm

No PowerShell do Windows, use `npm.cmd` se a política de execução bloquear `npm.ps1`.

## Desenvolvimento local

```powershell
npm.cmd install
npm.cmd run dev
```

A nova aplicação de desenvolvimento abre em `http://localhost:3000`. Os arquivos estáticos antigos continuam no repositório, sem serem importados para a nova aplicação.

## Verificações

```powershell
npm.cmd run lint
npm.cmd run typecheck
npm.cmd run test
npm.cmd run build
```

Para executar os testes de navegador, use `npm.cmd run test:e2e`. O Playwright pode solicitar a instalação local de um navegador caso ainda não esteja disponível.

## Ambiente Supabase

Os clientes de navegador e servidor usam estas variáveis locais:

- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`

Defina-as em `.env.local` quando receber os valores. Arquivos `.env*`, `env`, `env.download` e `env.example` são ignorados pelo Git, inclusive em subpastas; fontes como `env.ts` continuam versionáveis. Não compartilhe nem versione chaves privadas ou `service_role`.

A autenticação administrativa, atualização de sessão, schemas, policies e migrations dependem da aprovação dos gates de banco e segurança. Nenhuma migration remota foi aplicada.

## Documentação de arquitetura

- [Carta do projeto](docs/00-project/PROJECT_CHARTER.md)
- [Escopo](docs/00-project/SCOPE.md)
- [Roteiro](docs/00-project/ROADMAP.md)
- [Inventário do legado](docs/00-project/LEGACY_INVENTORY.md)
- [Relatório do GATE 0](docs/07-reports/GATE-0.md)
- [Política de migrations](docs/02-database/MIGRATION_POLICY.md)
