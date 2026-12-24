# GATE_0_AUDIT.md

> **Snapshot histórico do GATE 0:** este relatório descreve o repositório antes do scaffold Next.js do GATE 0.1. Não representa o estado local atual; consulte [`GATE-0.1.md`](./GATE-0.1.md) para a revalidação da aplicação. As observações sobre o Supabase remoto continuam históricas e não foram reconfirmadas nesta etapa.

## Metadados

- Data: 24/12/2026
- Projeto: New Wave Sistemas Digitais — reconstrução database-driven
- Escopo: repositório, legado, stack atual, conteúdo, SEO, formulários, integrações e acesso ao Supabase
- Tipo: auditoria de leitura, sem alterações de produção, migrations remotas, deploys ou exclusões

## 1. Resumo executivo

O repositório é um site estático em HTML/CSS/JS, sem `package.json`, Next.js, Supabase local, CMS ou banco. O legado contém conteúdo, imagens e referências úteis, mas também placeholders, metadados inconsistentes, sitemap com páginas inexistentes, `robots.txt` malformado e formulário sem backend próprio (usa Formspree no JS).

A arquitetura documental foi criada para sustentar a reconstrução database-driven: `core`, `people`, `iam`, `dispatcher` e `audit` prioritários; CMS/catalog/commerce posteriores. O legado permanece isolado.

A auditoria do Supabase é ambígua nesta sessão: não há CLI no PATH, não há `supabase/config.toml` e o usuário informa que duas contas não autorizaram o project ref. Por outro lado, existe `docs/07-reports/GATE-0.md` de uma sessão anterior com acesso ao conector, que registra projeto `ACTIVE_HEALTHY`, PostgreSQL 17.12 e schema público sem tabelas customizadas. Não se presume estado; é necessário confirmar em uma sessão autenticada.

## 2. Repositório

- Remote: `https://github.com/Evandro-J-O-Andrade/SiteNewWaveSistema2.git`
- Branch: `main`
- Último commit: `00424ab` — Update README.md — 2025-08-17
- Arquivos rastreados: 101
- Working tree: sem alterações rastreadas; `.gitignore` e `AGENTS.md` não rastreados
- `.env` não rastreado e ignorado; `env.download`/`env.example` ignorados por padrão `**/env.*`
- Stack: HTML5, CSS, JavaScript estáticos
- Sem build/lint/typecheck/testes configurados
- Outros repositórios: `NewWaveSistemas` (mais antigo) e `newwavesistemasdigital` (export Netlify, commit único) — não são a fonte de trabalho

## 3. Arquivos e ativos

- 10 HTML: 7 páginas de negócio (`index`, `sobre`, `produtos`, `servicos`, `vendas`, `contato`, `pedidos`) + `teste.html` + 2 arquivos de verificação do Google.
- 8 CSS, 7 JS, 67 imagens (~28,49 MB), 2 JSON (`pedido.json` e `.vscode/settings.json`), 1 XML, 1 TXT, 1 manifesto, 1 SVG, 1 ICO, 1 MJS.
- Tamanho total aproximado: 28,70 MB.
- Imagens muito pesadas: `bannerrede.png` e `2017-03-07 copy.png` (~2,92 MB cada), `favicon.svg` (~2,83 MB), `logoteste.png` (~2,79 MB), `logobanner2.png` (~2,19 MB), `ChatGPT Image...png` (~2,13 MB), `logobanner.png` (~2,01 MB), `tsunami2.png` (~1,64 MB), `tsunami.png` (~1,59 MB).
- Há duplicatas sugeridas por arquivos `copy` e tamanhos iguais.

## 4. Conteúdo/comercial

- Nome: New Wave Sistemas Digitais.
- Telefone: (11) 91066-9810.
- WhatsApp: `5511910669810` na maioria; `servicos.html` usa `SEUNUMEROAQUI`.
- E-mail: `evandro_j.o.a@hotmail.com`.
- Redes sociais com placeholders `SEUINSTAGRAM`, `SEUFACEBOOK`, `SEULINKEDIN`.
- Contato espalhado no HTML; precisa ser centralizado.

## 5. SEO/SEO técnico

- Títulos/descriptions existem, com inconsistências, títulos/H1 repetidos/genéricos.
- `sitemap.xml` inclui `/html/login.html` e `/html/minha-conta.html`, inexistentes.
- `robots.txt` tem URLs soltas após `Allow: /`, sem diretivas válidas; deve ser regerado.
- Open Graph/JSON-LD usam `https://www.seusite.com` como exemplo.
- `site.webmanifest` não lista ícones 192/512, apesar de existirem.
- Vários `alt` genéricos; menu usa `Home`.
- Sem canonical/hreflang consistente.

## 6. Formulários/integrações

- Formulário de contato: `action="#"`, `method="post"`, sem backend no HTML; `js/contato.js` envia via Formspree (`https://formspree.io/f/xrbglbod`) com validação simples de e-mail.
- Pedido: `pedido.json` + JS; `gerapedido.js` consulta ViaCEP e gera PDF/ordem no navegador; contém catálogo de demonstração (cosméticos, preços e `picsum.photos`) que não é o catálogo real.
- `gerapdf.js` usa um logo externo da Wikipedia como exemplo; `modal.js` inclui vídeos YouTube, possivelmente de demonstração.
- `vendas.html` tem casos "Cliente 1..4" e domínios de exemplo.
- Sem Supabase, pagamento, frete, e-commerce ou API de marketplace no código legado.
- WhatsApp é o principal canal.
- `server.mjs` é Hello World, não o servidor do site.
- `pedido.json` é modelo local de carrinho/order, não banco.

## 7. Supabase

- Project Ref: `acitnabhyppvdbqzvtqr`; região `sa-east-1`.
- `.env` contém apenas nome de variáveis `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` e `NEXT_PUBLIC_SITE_URL`; valores não impressos.
- CLI Supabase não encontrada; `supabase/config.toml` ausente nesta sessão.
- Há relatório anterior (`docs/07-reports/GATE-0.md`) com acesso ao conector indicando projeto `ACTIVE_HEALTHY`, PostgreSQL 17.12, sem tabelas/views/buckets customizados, sem `supabase_migrations`, extensões `pgcrypto`, `uuid-ossp`, `pg_stat_statements`, `plpgsql` e `supabase_vault`, e função `public.rls_auto_enable()` com alerta de advisor para `anon`/`authenticated`.
- O usuário informa que duas contas conectadas não autorizaram o project ref. Há, portanto, divergência de evidências que precisa ser confirmada em uma sessão autenticada e auditada.
- Não é possível confirmar de forma independente o estado atual. Não presumir que o banco está vazio.
- Chave publishable não substitui acesso administrativo. Não usar `service_role` no frontend.
- Não foram feitas migrations, alterações de policy, privilégios ou configuração de produção.

## 8. Riscos

| Severidade  | Item                                                                              |
| ----------- | --------------------------------------------------------------------------------- |
| Alto        | Site estático sem banco/CMS; conteúdo/contato fixos; limites para escala/comércio |
| Médio       | Sitemap/robots inválidos; metadados/placeholders; imagens pesadas/duplicatas      |
| Médio       | Formulário sem persistência; pedido/PDF via JS sem integração                     |
| Baixo/Médio | Contato pessoal exposto; links sociais inválidos/placeholder                      |
| Operacional | Sem build/testes/CI; sem migrações/RLS; sem definição de ambiente                 |

## 9. Entregas criadas nesta etapa

- `docs/00-project/PROJECT_CHARTER.md`
- `docs/00-project/SCOPE.md`
- `docs/00-project/ROADMAP.md`
- `docs/00-project/LEGACY_INVENTORY.md`
- `docs/01-architecture/SYSTEM_ARCHITECTURE.md`
- `docs/01-architecture/DOMAIN_BOUNDARIES.md`
- `docs/01-architecture/CORE_PEOPLE_IAM.md`
- `docs/01-architecture/MULTITENANCY.md`
- `docs/02-database/DATABASE_OVERVIEW.md`
- `docs/02-database/SCHEMA_CONTRACTS.md`
- `docs/02-database/DATA_DICTIONARY.md`
- `docs/02-database/MIGRATION_POLICY.md`
- `docs/03-security/RBAC_MODEL.md`
- `docs/03-security/PERMISSION_MATRIX.md`
- `docs/03-security/RLS_POLICY_DESIGN.md`
- `docs/03-security/SECURITY_CHECKLIST.md`
- `docs/07-reports/GATE-0.md` (relatório paralelo de sessão anterior com acesso ao conector)
- `legacy/README.md`
- `supabase/migrations/README.md`
- `supabase/seed/README.md`
- `AGENTS.md` atualizado

## 10. O que não foi feito

- Não criou scaffold Next.js/app.
- Não criou migrations ou aplicou mudanças no banco.
- Não alterou produção, deploy, domínio ou DNS.
- Não apagou/moveu legado.
- Não fez commits/pushes.
- Não inventou conteúdo/dados comerciais.
- Não contornou controles de acesso ao Supabase.

## 11. Próximos passos

1. Resolver acesso autenticado ao Supabase (`supabase login` + `supabase link` na máquina do responsável, ou conectar a conta correta).
2. Conceder/autorizar o GATE 1 com o contrato documental.
3. Definir catálogo comercial (físico/digital/serviço/misto), pagador, frete e tratamento fiscal.
4. Definir domínio e estratégia de hospedagem (manter Netlify como fallback até o cutover).
5. Preparar migrations locais de `core`/`people`/`iam`/`dispatcher`/`audit` e testes RLS/RBAC.
6. Somente após validação, aplicar no remoto com autorização.

## 12. Pendências de decisão

- Acesso Supabase: rodar terminal com credenciais do projeto ou conectar conta correta.
- Catálogo/operação da loja própria.
- Domínio/nome e hospedagem final.
- Autorização para mover/copiar o site para `legacy/site-antigo` com backup.
- Autorização para iniciar o scaffold Next.js após o contrato do GATE 1.
