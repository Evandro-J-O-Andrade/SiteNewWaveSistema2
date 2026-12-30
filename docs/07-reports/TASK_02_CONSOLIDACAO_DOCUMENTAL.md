# TASK 02 — Consolidação documental

**Data:** 2026-12-30
**Status:** proposta/documento de trabalho. Não é migration, schema aprovado ou implementação.
**Escopo:** consolidar referências, lacunas e ordem de trabalho antes de fechar o contrato canônico e a sequência SQL.

## 1. Referências recuperadas

| Referência | Tamanho/tema | Papel |
| --- | --- | --- |
| Texto colado.txt | 25.681 bytes — arquitetura e consolidação | Direção arquitetural |
| Texto colado.txt | 45.894 bytes — SQL e revisão das 15 tabelas | Proposta de banco |
| Texto colado.txt | 27.562 bytes — estado da main e recuperação | Plano de consolidação |

Esses textos são referências de trabalho. Não substituem as oito migrations, os 13 testes SQL, as correções P0 nem o histórico de aplicação.

## 2. Outros artefatos locais

- `docs/01-architecture/CHECK_BOULER_24H/CHECK_BOULER_24H.pdf` e `chacker bouler 24h.pdf`: proposta conceitual de 4 páginas, com origem em export de conversa. Não contém a matriz completa de células, contratos e diagramas.
- `docs/02-database/MIGRATION_DRAFT_001_CORE_PEOPLE_CMS.sql`: rascunho de 15 tabelas (core 5, people 5, cms 5), não oficial e não aplicado.
- `docs/02-database/MIGRATION_FOUNDATION_SPEC.md`: especificação proposta da migration de fundação.
- `docs/07-reports/TASK_01_AUDITORIA_FUNDACAO.md`: auditoria da `main` e lacunas.
- `docs/01-architecture/CONTRACTS_V0.2.md` e revisão técnica: referências arquiteturais, com `AJUSTAR`.
- `supabase/migrations/README.md`: apenas README; sem SQL.
- `supabase/tests/`: inexistente.
- `docs/contracts/`: inexistente.

## 3. Estado real da main

- `main` em `4224d3a`, sincronizada com `origin/main`.
- Sem migrations SQL oficiais, sem testes SQL, sem correções P0 verificáveis.
- Sem auditoria remota concluída; não presumir banco vazio nem com migrations.
- Alterações não rastreadas: PDF do CHECK BOULER, rascunho SQL, especificação de fundação e auditoria TASK 01.
- Nenhum commit, push ou alteração remota nesta etapa.

## 4. Lacunas do SQL de 15 tabelas

- Falta `core.platform_owners` para ROOT global.
- Falta IAM/RBAC completo, incluindo identidade, papéis, permissões, sessões e MFA conforme o escopo.
- Falta CONTEXT.
- Falta DISPATCHER, incluindo registro, rotas, ações, recursos, políticas e execução.
- Falta AUDIT completo, incluindo tipos, eventos de segurança, logs de acesso e retenção.
- RLS habilitado sem policies; segurança de acesso incompleta.
- Sem trigger de `updated_at`.
- Vínculos de PEOPLE sem controle de sobreposição de vigência.
- CMS sem integridade completa entre tenants; falta relações de mídia/utilização, versões, revisões, templates, banners, SEO, redirects, publicações e traduções.
- Contatos/e-mails sem normalização e definição de fonte de verdade.
- Referências de mídia em JSONB sem garantia de isolamento entre tenants.

## 5. SEO orgânico como requisito estrutural

O CMS deve nascer preparado para:

- SEO dinâmico local e regional, com entidades geográficas próprias.
- Páginas indexáveis controladas pelo CMS, incluindo mini landing pages.
- Slugs canônicos, histórico e redirecionamentos com preservação de autoridade.
- Títulos, descriptions, canonical, Open Graph/Twitter e Schema.org.
- Sitemaps XML, índices e sitemaps de imagens, gerados dinamicamente.
- Robots/`noindex` e controle de indexação.
- Imagens com nome semântico, ALT, legenda, dimensões, ponto focal e metadados.
- Breadcrumbs e relacionamentos internos.
- Metadados por página, produto, categoria e localização.
- Importação/exportação CSV com validação, erros e auditoria.
- Manifestos de conteúdo e ativos, e web manifest quando aplicável.
- Separar conteúdo/apresentação de lógica transacional; não executar código arbitrário do CMS.

## 6. Ordem de trabalho

1. Consolidar documentos e contratos arquiteturais.
2. Recuperar as oito migrations, 13 testes SQL e correções P0 de casa, quando disponíveis.
3. Comparar por ID, conteúdo, SHA-256, dependências e histórico de aplicação.
4. Fechar CORE, PEOPLE, IAM/RBAC, CONTEXT, DISPATCHER e AUDIT.
5. Fechar o contrato do CMS com SEO orgânico completo.
6. Definir infraestrutura e domínios comerciais/operacionais.
7. Produzir uma única sequência oficial de migrations.
8. Validar localmente, com testes positivos/negativos e isolamento.
9. Auditar o Supabase remoto somente leitura.
10. Aplicar remoto somente com autorização explícita.

Migrations aplicadas não serão reescritas arbitrariamente; divergências usam migrations corretivas, com análise de histórico.

## 7. Regras

- Trabalhar na `main`, sem branches de trabalho.
- Não commitar, fazer push ou alterar o Supabase remoto sem autorização.
- Não interromper o site atual.
- Não misturar projetos nem presumir migrations/testes existentes.
- Preservar arquivos e alterações locais.
