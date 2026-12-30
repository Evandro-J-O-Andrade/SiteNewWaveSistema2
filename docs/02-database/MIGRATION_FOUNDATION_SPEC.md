# Especificação da Migration de Fundação — New Wave

**Escopo:** especificação somente. Nenhum SQL foi criado, aplicado ou commitado nesta etapa.
**Escopo da migration proposta:** fundação, incluindo o modelo de CMS (implementação funcional pode ser faseada). Domínios comerciais e operações ficam para migrations posteriores.
**Fontes:** TASK 01, contratos v0.2, revisão técnica, rascunho de 15 tabelas, CHECK BOULER 24H e decisões do responsável.

## 1. Objetivo e não objetivos

Criar uma fundação única, reproduzível e segura para CORE, PEOPLE, IAM/RBAC, CONTEXT, DISPATCHER, AUDIT e CMS (modelo completo), sem criar e-commerce, páginas ou dados fictícios.

Não objetivos desta especificação:

- aplicar no Supabase remoto;
- criar páginas, CMS funcional ou e-commerce;
- incluir migrations de comércio, vendas, pagamentos, integrações, analytics, suporte, CRM, billing, shipping, search, observability, compliance ou feature flags;
- reescrever migrations já aplicadas;
- substituir o trabalho de casa sem comparação.

## 2. Base e regras

- Banco oficial: Supabase `acitnabhyppvdbqzvtqr`, PostgreSQL `postgres`.
- Código/fonte de migrations: `main`.
- PostgreSQL local: apenas desenvolvimento/testes.
- Migration inicial proposta: `000001_foundation_initial.sql`, com seções por domínio e manifesto de integridade.
- Depois de aplicada, não será reescrita; alterações usam migrations corretivas.
- Sem `service_role` no cliente; segredos apenas em servidor/gestor. A secret key compartilhada nesta conversa deve ser considerada comprometida e rotacionada.
- Nenhuma seed com dados comerciais fictícios.
- O banco é fonte de verdade; o CMS controla conteúdo/apresentação; o código controla componentes, rotas e operações executáveis.

## 3. Modelo de células (CHECK BOULER 24H)

- `CellRegistry` registra módulos/células, contrato, versão, domínio e status.
- Uma célula registrada não é automaticamente funcional, habilitada, autorizada, disponível ou saudável.
- Distinguir: registro, habilitação por tenant, autorização por escopo/permissão, disponibilidade, execução e diagnóstico.
- `CellContract` define contratos de entrada/saída, eventos, permissões e limites; não armazena JSX nem permissões arbitrárias.
- `DispatcherMaster` resolve contexto, identidade, permissões e encaminhamento; não substitui IAM nem RLS.
- Orquestradores coordenam entre células; dispatchers locais executam operações do módulo; executores/services/repositories implementam regras e persistência.
- Falha de uma célula não deve derrubar as demais; isolamento, circuitos e diagnóstico são requisitos.
- A fonte do registro de módulos é `core.modules`/`core.tenant_modules`; `dispatcher.module_registry` é projeção/cache, não autoridade final.

## 4. Escopo da migration inicial

### Incluído

- Extensões necessárias, sem extras desnecessários (`gen_random_uuid`; `btree_gist` se houver exclusion constraint; outros apenas se justificados).
- Schemas: `core`, `people`, `iam`, `context`, `dispatcher`, `audit`, `cms`.
- CORE: `platform_owners`, `tenants`, `organizations`, `units`, `tenant_settings`, `platform_settings`, `modules`, `tenant_modules`.
- PEOPLE: `people`, `profiles`, `contacts`, `addresses`, `organization_links`, `person_documents`.
- IAM/RBAC: `app_users`, `roles`, `permissions`, `role_permissions`, `user_roles`, `user_permission_overrides` (somente se aprovado), `sessions`, `authentication_events`, `mfa_methods`.
- CONTEXT: `execution_contexts`, `active_contexts`, `context_switch_events`, `context_policies`.
- DISPATCHER: `routes`, `actions`, `resources`, `policies`, `permission_cache`, `execution_logs`.
- AUDIT: `events`, `event_types`, `security_events`, `access_logs`, `retention_policies`.
- CMS (modelo completo): `pages`, `page_versions`, `page_blocks`, `block_templates`, `navigation_menus`, `navigation_items`, `media_assets`, `banners`, `seo_metadata`, `redirects`, `content_categories`, `posts`, `revisions`, `publications`, `translations`.
- RLS habilitado nas tabelas; políticas mínimas de leitura pública de CMS publicado, se aprovadas; demais políticas aguardam IAM/contexto.
- Funções/triggers necessários: `updated_at`, validações e helpers privados; sem exposição desnecessária.

### Excluído desta migration

- Commerce, Sales, Payments, Integrations, Analytics, Support, CRM, Billing, Shipping, Search, Observability, Compliance, Feature Flags.
- Dados, seeds, arquivos Storage e configuração de buckets.
- Políticas de escrita administrativa dependentes de IAM/contexto ainda não validadas.
- Migrations de correções de domínios posteriores.

## 5. Tabelas e relacionamentos

### CORE

- `platform_owners`: proprietário global, identidade/pessoa, escopo platform, status, vigência, aprovador, auditoria. Não é tenant e não concede acesso por nome de role.
- `tenants`: identidade, slug único, status, soft delete.
- `organizations`: tenant + slug único por tenant.
- `units`: organization + slug único por organização.
- `tenant_settings`/`organization_settings`: chave-valor por escopo.
- `modules`: registro de células/módulos, contrato/versão/domínio/status.
- `tenant_modules`: habilitação por tenant, configuração, validade e auditoria.

Relações: tenants 1-N organizations/units/settings/modules/tenant_modules; organizations 1-N units/settings; platform_owners independente de tenant.

### PEOPLE

- `people`: pessoa, nome, e-mail/telefone primários denormalizados, status, soft delete.
- `profiles`: 1:1, exibição/locale/timezone/avatar.
- `contacts`: múltiplos contatos, normalização e unicidade por pessoa/tipo/valor; um primário por tipo.
- `addresses`: endereços, um primário por pessoa.
- `organization_links`: vínculo factual pessoa–organização–unidade, status e vigência; sem sobreposição de vínculos ativos.
- `person_documents`: documentos, tipos, classificação, retenção e referência a armazenamento.

Relações: people 1-N profiles/contacts/addresses/documents/organization_links; organization_links liga a organizations e opcionalmente units.

### IAM/RBAC

- `app_users`: principal de aplicação, vínculo a `auth.users` e pessoa, status. `auth.users` é identidade Auth; não duplicar credenciais.
- `roles`: slug único, nome, descrição, status.
- `permissions`: código canônico `domain.resource.action`, recurso/ação, descrição.
- `role_permissions`: vínculo role-permission.
- `user_roles`: atribuição com escopo explícito `platform`/`tenant`/`organization`/`unit`, vigência, status, atribuitor.
- `user_permission_overrides`: só se aprovado; precedência/validade/auditoria definidas. A primeira versão pode excluir regras/overrides.
- `sessions`, `authentication_events`, `mfa_methods`: sessões, eventos de autenticação e métodos MFA.
- Sem `global` ambíguo; platform é escopo separado e fora da hierarquia de tenants.

### CONTEXT

- `execution_contexts`: contexto de execução por tenant/organização/unidade, status, vigência.
- `active_contexts`: vínculo principal/ativo por app_user/contexto.
- `context_switch_events`: histórico de trocas.
- `context_policies`: políticas de elegibilidade/uso do contexto.
- CONTEXT é fonte de contexto; DISPATCHER consome; não duplicar lógica de autorização.

### DISPATCHER

- `routes`: rotas/recursos operacionais, módulo/célula, método, padrão.
- `actions`: ações autorizadas, recurso, permissão necessária.
- `resources`: registros/recursos escopados.
- `policies`: políticas centrais de módulo/contexto/permissão; herança explícita.
- `permission_cache`: projeção/cache, nunca autoridade final.
- `execution_logs`: execuções, resultado, contexto, correlação, diagnóstico.
- Dispatcher autoriza e encaminha; não substitui IAM/RLS; cache não é autoridade.

### AUDIT

- `events`: eventos de negócio/operação, ator/pessoa, ação, recurso, contexto, decisão de autorização, resultado técnico, origem confiável, metadata sanitizada, correlação.
- `event_types`: catálogo e classificação.
- `security_events`: eventos de segurança/falha.
- `access_logs`: acessos relevantes, sem dados sensíveis.
- `retention_policies`: retenção/anonimização por classe.
- Append-only; sem UPDATE/DELETE para papéis comuns; histórico de ator após desativação/remoção.

### CMS

- `pages`: página/rota por tenant, slug, título, descrição, status, SEO, publicação, soft delete.
- `page_versions`: versões/histórico.
- `page_blocks`: blocos ordenados, tipo/chave/posição/data JSONB validada.
- `block_templates`: modelos reutilizáveis.
- `navigation_menus`/`navigation_items`: menus e itens, pai, destino por página/URL, posição, status, nova aba.
- `media_assets`: metadados de Storage (bucket/caminho, MIME, tamanho, hash, alt, classificação, tenant).
- `banners`: campanhas/destaques.
- `seo_metadata`: SEO/OG/Schema.org por página/conteúdo.
- `redirects`: redirecionamentos.
- `content_categories`: categorias editoriais.
- `posts`: artigos/notícias.
- `revisions`: revisões editoriais.
- `publications`: agendamento/publicação.
- `translations`: conteúdo multilíngue.
- CMS controla conteúdo/apresentação; preço/estoque/pedido/pagamento continuam em domínios comerciais. Nenhum JSX/código arbitrário ou permissão arbitrária no CMS; blocos usam allowlist de componentes/schemas.

## 6. Constraints, integridade e correções do rascunho

- FKs compostas ou equivalentes para garantir unit→organization→tenant; não apenas FKs independentes.
- `organization_links`: FK composta para unit/org; `ON DELETE SET NULL (unit_id)` restrito, não a `organization_id`.
- `nav_items`: target_page_id no mesmo tenant do menu; pai do menu no mesmo menu; constraints/triggers ou validação transacional.
- `updated_at`: trigger/function consistente ou responsabilidade explícita da aplicação; não apenas `DEFAULT now()`.
- Vínculos ativos: impedir sobreposição/duplicidade por pessoa/organização/unidade com constraint/exclusion ou transação/testes.
- Contatos/e-mails: normalização e unicidade definidos; fonte de verdade única; telefone/WHATSAPP com formato definido.
- Mídia: preferir tabelas de vínculo relacional a JSONB para referências que exigem isolamento/tenant; JSONB só para dados não semânticos.
- Nenhuma tabela sem RLS quando aplicável; grants explícitos; `service_role` apenas servidor/administração técnica.
- Soft delete e ciclos de vida explícitos; cascata restrita a dados dependentes/hímicos, nunca a histórico de vínculos/auditoria sem decisão.

## 7. RLS, funções e testes

- RLS habilitado nas tabelas do escopo; policies mínimas de leitura pública de CMS publicado, se aprovadas; demais políticas aguardam IAM/contexto.
- Helpers privados, owner controlado, `search_path` fixo, grants mínimos, sem parâmetro de identidade arbitrária; verificação de status no banco, não só claims.
- Testes: constraints, composite FKs, tenant crossing, IDOR, update cross-scope, insert forjado, overlap de vínculos, atualização de `updated_at`, herança/negação de política, cache não como autoridade, append-only de auditoria, mídia/Storage, publicação/agendamento, isolamento de tenant e acesso indireto por views/RPC/Storage.
- Os 13 testes SQL antigos não foram recuperados; a suíte deve ser mapeada/ajustada, não presumidamente cobrindo tudo.
- Testes locais em PostgreSQL isolado, sem `db reset` remoto; qualquer reset local apenas em ambiente autorizado.

## 8. Manifesto e validação

- Manifesto: migration, SHA-256, tabelas/colunas, constraints, índices, RLS, funções/triggers, dependências, testes, status de aplicação.
- Validação: PostgreSQL local limpo, migração do zero, testes negativos, isolamento e revisão de segurança.
- Depois: auditoria remota somente leitura, com autenticação autorizada e após rotação da chave comprometida.
- Deploy/app remoto somente após revisão e autorização explícita.
- Domínios comerciais e operacionais: migrations posteriores, com contratos e testes próprios.

## 9. Próximos passos

1. Revisar esta especificação e o rascunho de 15 tabelas.
2. Fechar decisões de nomenclatura (`people.people` vs `persons`, `app_users` vs `users`, context/dispatcher) e overrides/regras.
3. Materializar `000001_foundation_initial.sql` somente após aprovação da especificação.
4. Testar localmente e consolidar a sequência.
5. Recuperar/comparar o trabalho de casa quando disponível, usando migrations corretivas.
