# LEGACY_INVENTORY.md

## 1. Escopo da auditoria

Inventário do site estático atual e dos arquivos do repositório, com foco em preservação, conteúdo reutilizável, riscos e necessidades da reconstrução. A auditoria é de leitura; não houve alteração, exclusão ou migração de arquivos.

## 2. Repositório e versão

| Item | Valor |
| --- | --- |
| Remote | `https://github.com/Evandro-J-O-Andrade/SiteNewWaveSistema2.git` |
| Branch local/remota | `main` |
| Commit mais recente | `00424ab` — Update README.md — 2025-08-17 |
| Arquivos rastreados | 101 |
| Working tree | Sem alterações rastreadas; `.gitignore` e `AGENTS.md` não rastreados no momento da auditoria |
| Stack atual | HTML5, CSS e JavaScript estáticos |
| Build/testes | Sem `package.json`, sem Next.js, sem Supabase local, sem lint/typecheck/build configurados |

Outros repositórios observados:

- `Evandro-J-O-Andrade/NewWaveSistemas` — repositório mais antigo (2024), HTML.
- `Evandro-J-O-Andrade/newwavesistemasdigital` — export do Netlify, commit único em 2026-08-02; não é a fonte de trabalho.
- O repositório oficial de trabalho é `SiteNewWaveSistema2`.

## 3. Páginas encontradas

| Arquivo | Função observada | Observações |
| --- | --- | --- |
| `index.html` | Home | Cabeçalho, banner, institucional, destaques, rodapé, WhatsApp e redes |
| `html/sobre.html` | Sobre a empresa | Histórico/missão/visão/valores, conforme conteúdo atual |
| `html/produtos.html` | Produtos/ serviços comerciais | Grade de produtos, JSON-LD de Product/Brand/Offer, CTAs de WhatsApp |
| `html/servicos.html` | Serviços | Serviços e CTAs; contém placeholder `SEUNUMEROAQUI` no WhatsApp |
| `html/vendas.html` | Criação de sites/ vendas | Planos/ofertas, JSON-LD de WebSite/Product/Offer, CTAs |
| `html/contato.html` | Contato | Formulário com `action="#"`, telefone, e-mail e WhatsApp |
| `html/pedidos.html` | Pedidos/carrinho | Campos de cliente/produto e referência a `pedido.json`; fluxo via JS |
| `teste.html` | Teste de Font Awesome | Não é página de produção |
| `google8bbb07b1cfd519ac.html` | Verificação do Google | Arquivo de verificação |
| `html/google8bbb07b1cfd519ac.html` | Verificação do Google | Cópia em subpasta |

## 4. Ativos

- 67 imagens, aproximadamente 28,49 MB.
- 8 arquivos CSS.
- 7 arquivos JavaScript.
- 2 arquivos JSON (`pedido.json` e `.vscode/settings.json`), 1 XML (`sitemap.xml`), 1 `.txt` (`robots.txt`), 1 manifesto, 1 SVG, 1 ICO, 1 MJS e 1 `.env` não rastreado.
- Tamanho total do projeto: aproximadamente 28,70 MB.

Imagens mais pesadas:

| Arquivo | Tamanho aproximado |
| --- | --- |
| `bannerrede.png` | 2,92 MB |
| `2017-03-07 copy.png` | 2,92 MB |
| `favicon.svg` | 2,83 MB |
| `logoteste.png` | 2,79 MB |
| `logobanner2.png` | 2,19 MB |
| `ChatGPT Image 22 de jul. de 2025, 05_01_22.png` | 2,13 MB |
| `logobanner.png` | 2,01 MB |
| `tsunami2.png` | 1,64 MB |
| `tsunami.png` | 1,59 MB |
| `logomarca.png` | 1,40 MB |
| `logoicon.png` | 1,06 MB |

Há arquivos com sufixo `copy`, provavelmente duplicatas. `favicon.svg` e vários banners/logos são muito pesados para uso web e precisam de otimização/conversão para formatos modernos.

## 5. Conteúdo comercial e contato

- Nome: New Wave Sistemas Digitais.
- Telefone exibido: (11) 91066-9810.
- WhatsApp: `5511910669810` na maioria das páginas; `servicos.html` contém `SEUNUMEROAQUI`.
- E-mail exibido: `evandro_j.o.a@hotmail.com`.
- Redes sociais com placeholders: `SEUINSTAGRAM`, `SEUFACEBOOK`, `SEULINKEDIN`.
- O contato está espalhado no HTML. Deve ser centralizado em configuração/database antes do novo site.

## 6. SEO e metadata

- Títulos e descriptions existem, mas há inconsistências e títulos/H1 repetidos ou genéricos.
- `sitemap.xml` inclui `/html/login.html` e `/html/minha-conta.html`, que não existem no repositório.
- `robots.txt` contém URLs soltas após `Allow: /`, sem diretivas válidas; deve ser regerado.
- Há URLs de exemplo `https://www.seusite.com` em Open Graph e JSON-LD.
- `produtos.html` e `vendas.html` trazem JSON-LD, mas com dados/URLs de exemplo.
- `site.webmanifest` referencia ícones 96x96 e 180x180, mas não 192x192/512x512, apesar dos arquivos existirem em `img/`.
- Vários `alt` são genéricos (`Produto 1`, `Logo`, etc.).
- O menu usa `Home` em vez de `Início`.
- Não há canonical, hreflang ou metadata consistente entre páginas.

## 7. Formulários e integrações

- Formulário de contato: `action="#"`, `method="post"`, sem backend no HTML; `js/contato.js` envia via Formspree (`https://formspree.io/f/xrbglbod`) com validação simples de e-mail.
- Pedido: usa `pedido.json` e JavaScript; `js/gerapedido.js` consulta ViaCEP para CEP e gera PDF/ordem no navegador; contém um catálogo de demonstração (produtos cosméticos, preços e imagens `picsum.photos`) que não representa o catálogo real da New Wave.
- `js/gerapdf.js` usa um logo externo da Wikipedia como exemplo.
- Há vídeos de YouTube em `js/modal.js`, incluindo referências que podem ser de demonstração.
- `vendas.html` inclui casos de cliente com nomes "Cliente 1..4" e domínios de exemplo (`sitecliente2.com`, etc.).
- Não há Supabase, API de pagamento, frete, e-commerce ou integração com marketplaces no código legado.
- WhatsApp é o principal canal de conversão.
- `server.mjs` é um servidor Hello World, não o servidor do site.
- `pedido.json` é um modelo local de carrinho/order, não um banco de dados.

## 8. Riscos e observações técnicas

- Risco alto: site estático com conteúdo e contato fixos; escala mal para CMS/comércio.
- Risco médio: metadados e sitemap incorretos podem gerar páginas inexistentes/indexação ruim.
- Risco médio: imagens pesadas e duplicatas afetam performance e banda.
- Risco baixo/médio: links sociais e WhatsApp com placeholders.
- Risco de segurança/operação: contato pessoal exposto; formulário sem tratamento; não usar esses dados como modelo de segurança.
- O `.env` local tem URL do Supabase, chave publishable e URL do site; não é rastreado pelo git.
- `env.download` e `env.example` são cópias/artefatos ignorados pelo git; devem ser conferidos e organizados.
- Não existe migration, RLS, autenticação ou CMS no legado.

## 9. Plano de preservação

1. Manter o site atual na raiz até um cutover autorizado.
2. Criar `legacy/site-antigo/` como snapshot oficial quando houver backup/autorização.
3. Copiar apenas ativos validados para o novo projeto, registrando origem e uso.
4. Otimizar imagens e remover duplicatas somente após inventário final.
5. Extrair textos, serviços, produtos, contato e SEO para o banco/admin.
6. Não usar dados antigos como dados reais sem comprovação.
7. Excluir o legado somente após auditoria final e autorização.