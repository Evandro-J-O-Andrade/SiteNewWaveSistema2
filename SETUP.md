# Setup — SiteNewWaveSistema2 (reprodução em outro PC)

## 1. Pré-requisitos

- Windows 10/11 (PowerShell 5.1+)
- Node.js >= 22.12.0 (https://nodejs.org)
- Git (https://git-scm.com)
- VS Code (https://code.visualstudio.com)
- Ollama (instalação local, gratuita): https://ollama.com
- Supabase CLI (opcional, para dev local): https://supabase.com/docs/guides/cli

## 2. Clonar o repositório

```powershell
git clone <URL_DO_REPOSITORIO> SiteNewWaveSistema2
cd SiteNewWaveSistema2
```

## 3. Instalar dependências Node

```powershell
npm install
```

## 4. Habilitar execução do npm.ps1 (se bloqueado)

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
```

## 5. Configurar Ollama (IA local, sem token)

### Instalar Ollama
```powershell
irm https://ollama.com/install.ps1 | iex
```

### Adicionar ao PATH (se necessário)
```powershell
$env:PATH += ";" + "$env:LOCALAPPDATA\Programs\Ollama"
```

### Iniciar servidor
```powershell
ollama serve
```

### Baixar modelo
```powershell
ollama pull llama3.2:3b
```

O servidor roda em `http://localhost:11434`.

## 6. Configurar ambiente (.env.local)

Crie `D:\SiteNewWaveSistema2\.env.local` com:

```
# Ollama local não requer chave.
# Supabase (preencher quando configurado):
NEXT_PUBLIC_SUPABASE_URL=
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=
```

O `.gitignore` já ignora `.env*`.

## 7. Configurar Supabase (quando for usar)

- Revisar `supabase/config.jsonc` (gitignored) antes de `supabase start`.
- Migrations e seeds ainda não existem; criar conforme GATE 1–4.

## 8. Extensões VS Code recomendadas

Arquivo `.vscode/extensions.json` já lista:
- `dbaeumer.vscode-eslint` (ESLint)
- `esbenp.prettier-vscode` (Prettier)
- `bradlc.vscode-tailwindcss` (Tailwind IntelliSense)
- `eamodio.gitlens` (GitLens)
- `rangav.vscode-thunder-client` (Thunder Client)
- `ritwickdey.liveserver` (Live Server)
- `continued.continue` (Continue — IA local via Ollama, sem token)

Instale via aba Extensions no VS Code (clicar em "Install" em cada uma).

## 9. Configurações do projeto (já commitadas/localmente)

- `.vscode/settings.json`: Prettier default formatter, format on save, ESLint validate, Tailwind class regex.
- `eslint.config.mjs`: next core-web-vitals + typescript.
- `prettier.config.mjs`: semi, singleQuote, trailingComma all, plugin tailwind.
- `tsconfig.json`: strict, paths `@/*` → `./src/*`.
- `next.config.ts`: reactStrictMode, turbopack.

## 10. Rodar o projeto

```powershell
npm run dev
```

Acesse `http://localhost:3000`.

## 11. Testar rota Ollama local

```powershell
node -e "fetch('http://localhost:3000/api/ollama',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({message:'Olá'})}).then(r=>r.json()).then(d=>console.log(JSON.stringify(d)))"
```

## 12. Comandos úteis

```powershell
npm run lint        # ESLint
npm run typecheck   # tsc --noEmit
npm run test        # Vitest
npm run test:e2e    # Playwright
npm run format      # Prettier write
```

## 13. Skills / Agentes Kilo

As configurações do Kilo ficam em `.kilo/` (commands, agents, skills) e `AGENTS.md`. Para reproduzir em outro PC, copie também:
- `.kilo/`
- `AGENTS.md`
- `kilo.json` (se existir)

## 14. Legado

A pasta `legacy/` e os arquivos da raiz (`html/`, `js/`, `img/`, `index.html`) são históricos. Não importar para `src/`. Ver `docs/00-project/LEGACY_INVENTORY.md`.

## 15. Documentação do projeto

Ver `docs/` para detalhes de arquitetura, segurança, database e gates (0–6).
