# SCOPE.md

## Escopo incluído

### Fundação

- Auditoria do repositório, do legado e do Supabase (somente leitura, com acesso autenticado).
- Contrato arquitetural e documentação de domínios.
- Migrations locais de `core`, `people`, `iam`, `dispatcher` e `audit`.
- Autenticação com Supabase Auth.
- Perfis, pessoas, vínculos, papéis, permissões, escopos e contexto de atuação.
- RLS, grants, testes de isolamento e casos negativos.
- Auditoria de operações relevantes.

### Produto institucional e CMS

- Site público com home, empresa, soluções, serviços, portfólio, conteúdo e contato.
- Painel administrativo para páginas, seções, mídia, menus, SEO e configurações.
- Workflow editorial: rascunho, revisão, publicado, arquivado.
- Metadata, Open Graph, Twitter Cards, canonical, JSON-LD, sitemap, robots e manifest.
- Tema claro/escuro, design system, responsividade, acessibilidade e performance.
- Formulários e leads persistidos no banco, com validação e proteção.

### Comércio (fase posterior)

- Catálogo de produtos/serviços, categorias, variações e preços.
- Carrinho, pedidos, itens, pagamentos, entregas e status operacional.
- Integrações com pagamento, frete e fiscal somente quando houver contas e contrato.
- Loja própria como canal adicional à Shopee e ao Mercado Livre.
- Não implementar checkout fictício nem integração real sem validação.

## Escopo fora do alcance inicial

- SaaS multi-tenant comercializado para terceiros.
- Migração massiva de dados antigos sem origem e validação.
- Integração automática com Shopee/Mercado Livre sem API, contrato e teste.
- App nativo.
- Reconfiguração completa de processos fiscais e contábeis.
- Apagar ou alterar o legado.
- Deploy em produção e migração de domínio sem autorização.

## Escopo comercial

A loja própria ainda não tem catálogo definido. As possibilidades incluem produtos físicos, digitais, serviços, contratos ou mistura. A escolha define estoque, frete, tributos, políticas de pedido e integrantes do checkout.

Enquanto a decisão não for feita, a fase recomendada é:

- catálogo ou portfólio de serviços;
- contato/WhatsApp;
- formulários e leads persistidos;
- base administrativa para produtos quando houver definição.

## Usuários e personas

- Visitante: consome conteúdo, navega, contata e, na fase comercial, compra.
- Administrador da New Wave: gerencia configurações, usuários, permissões e publicações.
- Editor/marketplace: cria e publica conteúdo dentro do permitido.
- Comercial: gerencia catálogo, pedidos e leads, conforme permissão.
- Cliente/usuário autenticado: acessa apenas o próprio contexto e dados autorizados.

## Premissas

- Supabase/PostgreSQL será a fonte de verdade.
- O site novo será Next.js + TypeScript + React + Tailwind.
- O legado permanece isolado e intocado por padrão.
- O domínio pode ser comprado/aponta depois; a Netlify pode permanecer como fallback.
- O projeto pode começar single-tenant, com modelo preparado para crescimento.

## Critério de conclusão do GATE 0

- Diagnóstico do repositório e do legado concluído.
- Inventário de ativos, conteúdo, SEO, formulários e integrações.
- Documentação de arquitetura, domínios, banco, segurança e migrações.
- Registro claro do bloqueio de acesso ao Supabase, se houver.
- Plano de gates e decisões necessárias aprovado ou registrado.