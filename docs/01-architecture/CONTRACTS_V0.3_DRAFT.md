# Contratos v0.3 — minuta de consolidação arquitetural

**Status: EM REVISÃO — NÃO CANÔNICO.** Esta minuta organiza decisões e pendências para revisão do responsável. Não aprova schema, migrations, seeds, código, autenticação, RLS ou alterações no Supabase remoto.

**Base:** CONTRACTS_V0.2.md, CONTRACTS_V0.2_TECHNICAL_REVIEW.md, os cinco contratos de Authentication, PEOPLE, IAM/RBAC, Dispatcher e RLS, além de SCHEMA_CONTRACTS.md, RBAC_MODEL.md, PERMISSION_MATRIX.md e RLS_POLICY_DESIGN.md.

## 1. Separação entre decisão e impacto

Status de decisão e impacto técnico são dimensões distintas.

| Decisão | Significado |
| --- | --- |
| APROVADA | Decisão explicitamente autorizada pelo responsável ou correção técnica já solicitada; vale somente para o item. |
| PROPOSTA | Recomendação sujeita à aprovação explícita. |
| PENDENTE | Decisão ou evidência necessária ainda não confirmada. |

| Impacto | Significado |
| --- | --- |
| BLOQUEADOR | Impede a atividade indicada até existir decisão, contrato verificável e evidência. |
| NÃO BLOQUEADOR | Não impede a atividade indicada; não significa implementação ou aprovação. |

Um item pode ser APROVADA + BLOQUEADOR quando o princípio está aprovado, mas seu enforcement não existe ou não foi demonstrado. BLOQUEADOR nunca é status de decisão.

## 2. Invariantes estabelecidos

1. auth.uid() é função SQL avaliada no contexto da requisição ao PostgreSQL; não é o retorno de supabase.auth.getUser().
2. O fluxo separa validação de sessão no servidor, identidade do JWT no banco, resolução de iam.app_users, verificação do status atual e autorização.
3. Pessoa, identidade Auth, principal de aplicação, vínculo factual PEOPLE, contexto selecionado e role assignment são conceitos distintos.
4. Uma pessoa pode existir sem conta Auth. Conta Auth não cria automaticamente pessoa duplicada.
5. Vínculo factual PEOPLE não concede permission. Seleção de contexto não concede permission.
6. Dispatcher valida elegibilidade e resolve contexto. IAM decide autorização. RLS aplica isolamento no banco. Nenhuma camada substitui as demais.
7. Nome de role (admin, super_admin, admin_master ou ROOT) não concede acesso global implicitamente.
8. Ausência de tenant, organização, unidade ou contexto não significa platform, global ou tenant padrão.
9. anon, authenticated e service_role são identidades/roles técnicas Supabase/PostgreSQL, não roles de negócio IAM.
10. Cliente não é fonte confiável de user_id, tenant_id, role, permission, escopo, decisão de autorização ou origem de auditoria.
11. Falha de autenticação, status, contexto, autorização, RLS ou helper deve falhar fechada.
12. Proxy/entrypoint de sessão permanece inativo até contrato de sessão, matcher, cookies, renovação e testes serem aprovados.
13. Compatibilidade com o banco remoto exige auditoria autenticada somente leitura, com evidência datada.

## 3. Identidade, cardinalidade e lifecycle — R01

**PENDENTE / BLOQUEADOR para schema IAM:** confirmar cardinalidade pessoa ↔ app_user, suporte a contas compartilhadas/de serviço e se a v1 aceita somente contas humanas.

**PROPOSTA:** uma conta humana por pessoa na primeira versão; contas compartilhadas e de serviço ficam fora da v1 até terem modelo próprio de identidade, ownership, escopo, rotação de credenciais e auditoria. Não converter a proposta em UNIQUE antes de aprovação.

**PROPOSTA / BLOQUEADOR:** desativação, suspensão e revogação devem ser operações explícitas e auditáveis. Exclusão de Auth não deve apagar em cascata principal, assignments ou histórico. Preferir inativação/arquivamento quando houver referências históricas.

Antes de DDL, decidir retenção, exclusão física permitida, tratamento de pessoa sem conta, conta removida, principal desativado e reativação. Preservar inteligibilidade histórica minimizando dados pessoais.

## 4. Escopos, roles e permissions

### 4.1 Escopos propostos — R02

| Escopo | Significado | Identificadores esperados |
| --- | --- | --- |
| platform | Administração explícita da plataforma, fora da hierarquia de tenants | Assignment próprio; sem tenant/organization/unit |
| tenant | Operação limitada a um tenant | tenant obrigatório; organization/unit ausentes |
| organization | Operação em organização dentro do tenant | tenant + organization; unit ausente |
| unit | Operação em unidade dentro da organização e tenant | tenant + organization + unit |

**PENDENTE / BLOQUEADOR:** aprovar a tabela verdade e a representação física de platform. O uso de global no schema/RBAC deve ser removido ou redefinido explicitamente antes de migration. Ausência de tenant nunca concede platform.

Uma assignment representa um único escopo explícito. Não há ampliação automática unit → organization → tenant → platform. Qualquer regra de acesso descendente precisa ser formal, testável e aprovada.

### 4.2 Catálogo de roles — R03

**PENDENTE / BLOQUEADOR:** decidir se a v1 terá somente roles de sistema ou também roles customizadas por tenant. Para cada role administrativa, definir proprietário, permissions, escopo máximo, quem pode atribuir/revogar, limites de delegação e recuperação de acesso privilegiado.

admin e super_admin continuam nomes propostos, sem poderes efetivos aprovados. ROOT não é role nem bypass implícito; semântica, elegibilidade, governança e representação dependem de decisão explícita.

### 4.3 Código de permission — R04

**PROPOSTA:** padronizar o formato domain.resource.action, por exemplo people.people.read, iam.roles.manage e core.tenants.read. O mesmo código deve aparecer em catálogo, matriz, contratos, logs e testes. A sintaxe com dois-pontos nos documentos antigos é divergência a corrigir.

Células condicionadas não podem permanecer como til sem predicado. Cada permissão deve apontar para escopo e regra verificáveis.

### 4.4 Rules e overrides — R05

**PROPOSTA:** deixar iam.rules, iam.role_rules e iam.user_permission_overrides fora da v1. A primeira versão usaria catálogo de permissions, role_permissions e assignments escopadas; ausência de concessão resulta em negação.

**PENDENTE / BLOQUEADOR:** confirmar a redução. Se rules/overrides forem mantidos, definir precedência, desempate, validade, combinação allow/deny, auditoria, delegação e testes. Não manter estruturas no schema como se a semântica estivesse aprovada.

### 4.5 Combinação de roles

**PROPOSTA:** permissions de múltiplas roles são unidas somente dentro de assignments válidas e do mesmo escopo/contexto autorizado. Não há herança de escopo presumida. Sem concessão efetiva, negar. Cache não é autoridade na v1.

## 5. Dispatcher e origem dos contextos — R06

### 5.1 Responsabilidades

- dispatcher.contexts: catálogo de contextos de atuação.
- dispatcher.user_contexts: relação/estado de elegibilidade e seleção, conforme decisão de produto pendente.
- PEOPLE: comprova relação factual da pessoa com organização/unidade.
- IAM assignments: comprovam capacidade de executar ações dentro de escopo.
- Contexto ativo: escolha operacional atual, sujeita a revalidação; não cria vínculo, role ou permission.

### 5.2 Fonte autoritativa da lista

**PENDENTE / BLOQUEADOR:** a fonte autoritativa dos contextos selecionáveis não foi decidida. Não assumir que user_contexts deve duplicar todos os vínculos PEOPLE ou assignments.

Alternativas a avaliar e aprovar:

1. **Derivação dinâmica:** elegibilidade calculada a partir de vínculos PEOPLE ativos + assignments IAM válidas, com predicados explícitos por operação.
2. **Membership materializado:** user_contexts registra elegibilidade concedida por fluxo administrativo próprio; sincronização/revogação com as fontes precisa ser transacional.
3. **Modelo híbrido:** vínculos PEOPLE e assignments são pré-requisitos independentes e membership materializado é uma terceira condição; justificar custo e evitar divergência.

Critério: definir quem concede/revoga, expiração, recálculo e efeito imediato de revogação. Selecionar contexto nunca amplia permission. Não selecionar automaticamente o primeiro vínculo.

**PENDENTE:** decidir se há contextos tenant-wide sem organization_id. Para cada operação, declarar se contexto é obrigatório, seu nível e a correspondência com o recurso.

## 6. Contrato executável de RLS

**PROPOSTA / BLOQUEADOR para implementação:** helpers em schema privado não exposto pela API, owner controlado, SECURITY DEFINER somente quando necessário, search_path fixo, referências qualificadas, grants mínimos de EXECUTE e sem parâmetros que permitam escolher arbitrariamente outro principal.

O contrato executável deverá especificar, por helper: nome/schema, assinatura, owner, comportamento de segurança, search_path, referências qualificadas, roles com EXECUTE, grants de tabela, resolução auth.uid() → app_user, verificação de status atual, validação de escopo/contexto, prevenção de recursão e comportamento em erro/revogação.

**PENDENTE:** nenhuma assinatura, owner, grant ou helper está aprovado nesta minuta. O exemplo ON public.cms.pages em RLS_POLICY_DESIGN.md não deve ser tratado como SQL executável; marcar como pseudocódigo ou corrigir somente depois da aprovação do schema CMS.

RLS deve cobrir tabelas, views, RPCs, Storage, jobs, exports e acessos indiretos. service_role ignora RLS e não é caminho genérico de usuário. Exceções exigem servidor, autorização independente, escopo estrito e auditoria.

## 7. Auditoria e origem confiável — R08

Decisão de autorização e resultado técnico da operação são dimensões distintas.

| Dimensão | Valores conceituais |
| --- | --- |
| Authorization decision | allowed / denied |
| Operation outcome | not_executed / success / failure |
| Reason | Código categorizado e estável |
| Origin | Servidor, sistema interno ou integrador autenticado, identificado por fonte confiável |

Origem não pode ser aceita de campo arbitrário do cliente. Evento deve correlacionar ator/principal, contexto, ação, recurso, instante, request/correlation ID e resultado, minimizando payloads e dados pessoais.

**PENDENTE / BLOQUEADOR:** definir snapshot mínimo e retenção para preservar inteligibilidade do evento após desativação/remoção de Auth ou app_user. Não depender exclusivamente de FK ON DELETE SET NULL nem copiar dados pessoais excessivos.

**PROPOSTA:** impedir UPDATE/DELETE por roles comuns com grants e controles no banco.

**PENDENTE / BLOQUEADOR:** classificar operações que exigem auditoria atômica. Para mutações críticas IAM/CORE/PEOPLE, proposta inicial é mutação + evento na mesma transação, abortando a mutação se a auditoria obrigatória falhar. Exceções e outros domínios exigem política própria.

## 8. Integridade, temporalidade e lotes

1. **APROVADA como invariante / BLOQUEADOR para DDL:** FKs independentes não garantem hierarquia tenant → organization → unit coerente. DDL deve usar constraints compostas ou mecanismo equivalente e testes negativos no banco.
2. **PENDENTE / BLOQUEADOR:** definir chaves compostas e aplicá-las a organization_links, assignments, contexts e audit.
3. **PENDENTE / BLOQUEADOR:** escolher estado atual mutável com histórico em eventos ou registros versionados. Definir sobreposição, reativação, revogação, valid_from/valid_to e timezone de referência.
4. **PROPOSTA:** lotes IAM/CORE/PEOPLE são all-or-nothing, com autorização individual de cada registro na transação. Operações comerciais podem variar por domínio, com idempotência, isolamento e falha parcial documentados.
5. Todo lote valida cada ID e sua hierarquia; não confiar somente no primeiro registro ou contexto selecionado.

## 9. Matriz de reconciliação documental

| Tema | Documentos conflitantes | Direção | Estado |
| --- | --- | --- | --- |
| global vs platform | SCHEMA_CONTRACTS, RBAC_MODEL | Escopos explícitos e sem inferência | PENDENTE |
| anon como role IAM | RBAC_MODEL, PERMISSION_MATRIX | Separar role técnica de IAM | APROVADA como princípio; docs a corrigir |
| Permission code | RBAC_MODEL, PERMISSION_MATRIX, schema | domain.resource.action | PROPOSTA |
| Rules/overrides | SCHEMA_CONTRACTS, RBAC_MODEL | Diferir na v1 | PROPOSTA |
| Elegibilidade de contexto | Dispatcher, PEOPLE, IAM, schema | Escolher alternativa da seção 5 | PENDENTE |
| Cardinalidade/lifecycle | PEOPLE, schema | Aprovar cardinalidade e retenção | PENDENTE |
| FKs hierárquicas | SCHEMA_CONTRACTS | Constraints compostas/equivalente | APROVADA como invariante |
| Auditoria | schema, RLS, checklist | Decision vs outcome, origem confiável, ator histórico | PENDENTE |
| Helpers RLS | RLS_POLICY_DESIGN, RLS_SECURITY_CONTRACT | Contrato executável completo | PENDENTE |
| Exemplo SQL RLS | RLS_POLICY_DESIGN | Marcar pseudocódigo até schema aprovado | PENDENTE |
| Temporalidade | schema, Dispatcher, IAM | Definir histórico, sobreposição e revogação | PENDENTE |
| Cascatas | schema, PEOPLE, IAM | Lifecycle por entidade; preservar histórico | PENDENTE |

## 10. Rastreabilidade D-001 a D-029

| ID | Decisão resumida | Status | Impacto |
| --- | --- | --- | --- |
| D-001 | Semântica auth.uid() e separação identidade/autorização | APROVADA | NÃO BLOQUEADOR |
| D-002 | Proxy opcional/inativo até contrato de sessão aprovado | APROVADA | BLOQUEADOR para ativação |
| D-003 | Pessoa pode existir sem conta Auth | APROVADA | NÃO BLOQUEADOR |
| D-004 | platform separado de tenant | PROPOSTA | BLOQUEADOR para schema platform |
| D-005 | Eliminar ambiguidade de global | APROVADA como correção conceitual | BLOQUEADOR para schema/RBAC |
| D-006 | Cardinalidade pessoa ↔ app_user | PENDENTE | BLOQUEADOR para schema IAM |
| D-007 | Provedores da mesma identidade Auth não duplicam pessoa | PROPOSTA | BLOQUEADOR até confirmação |
| D-008 | Lifecycle sem cascata destrutiva | PROPOSTA | BLOQUEADOR para FK/lifecycle |
| D-009 | Fonte e semântica de elegibilidade/contexto | PENDENTE | BLOQUEADOR para Dispatcher/RLS |
| D-010 | Vínculo PEOPLE é factual e não concede acesso | APROVADA | NÃO BLOQUEADOR |
| D-011 | União de permissions somente em escopo válido | PROPOSTA | BLOQUEADOR para algoritmo IAM |
| D-012 | Rules/overrides fora da v1 | PROPOSTA | BLOQUEADOR para schema IAM |
| D-013 | Cache não é autoridade na v1 | PROPOSTA | NÃO BLOQUEADOR para v1 |
| D-014 | Contrato executável de helpers RLS | PROPOSTA | BLOQUEADOR para implementação RLS |
| D-015 | Auditoria append-only por enforcement no banco | PROPOSTA | BLOQUEADOR para escrita de auditoria |
| D-016 | Atomicidade e falha de auditoria | PENDENTE | BLOQUEADOR para mutações auditadas |
| D-017 | Integridade tenant/organization/unit composta | APROVADA como invariante | BLOQUEADOR até enforcement/testes |
| D-018 | Política de lotes por domínio | PROPOSTA | BLOQUEADOR para lotes críticos |
| D-019 | Revalidar status/assignment/contexto na operação | APROVADA como requisito | BLOQUEADOR para autorização efetiva |
| D-020 | Preservar ator histórico minimizado | PENDENTE | BLOQUEADOR para auditoria |
| D-021 | Auditoria remota somente leitura antes de migration | APROVADA como sequência de gate | BLOQUEADOR para migration |
| D-022 | Compatibilidade integral contratos/schema | PENDENTE | BLOQUEADOR para GATE 1 |
| D-023 | Representação física de platform | PENDENTE | BLOQUEADOR para schema |
| D-024 | ROOT não inferido por nome/ausência de tenant | APROVADA | BLOQUEADOR para privilégio platform |
| D-025 | anon é role técnica, não IAM | APROVADA | NÃO BLOQUEADOR; docs a corrigir |
| D-026 | Auditoria separa allowed/denied de success/failure | PROPOSTA | BLOQUEADOR para escrita confiável |
| D-027 | Nomenclatura canônica de assignments/permissions | PENDENTE | BLOQUEADOR para schema/código |
| D-028 | Matriz separa roles técnicas, IAM e escopos admin | PENDENTE | BLOQUEADOR para catálogo/seed |
| D-029 | Rastreabilidade, retenção e enforcement auditoria | PENDENTE | BLOQUEADOR para auditoria |

## 11. Critérios de saída da Etapa 2

- [ ] Aprovar cardinalidade, contas suportadas e lifecycle de identidade (R01).
- [ ] Aprovar tabela verdade de escopos e conceito platform (R02).
- [ ] Definir catálogo, ownership, escopo máximo e delegação de roles (R03).
- [ ] Aprovar formato de permission e matriz sem roles técnicas (R04).
- [ ] Aprovar escopo RBAC v1: rules/overrides incluídos ou diferidos (R05).
- [ ] Definir fonte de elegibilidade e nível de contexto do Dispatcher (R06).
- [ ] Definir semântica de auditoria, origem confiável, ator histórico e atomicidade (R08).
- [ ] Definir lifecycle temporal e política de cascatas (R09/R12).
- [ ] Especificar contrato executável dos helpers RLS.
- [ ] Atualizar contratos originais e documentos de apoio ou marcá-los como superseded, com referências cruzadas.
- [ ] Concluir revisão independente e critérios verificáveis.

**Fora do escopo:** migrations, seeds, alteração de schema remoto, ativação de Auth/Proxy, implementação de RBAC/Dispatcher/RLS, criação de roles/permissões fictícias ou páginas comerciais.

## 12. Próxima sequência permitida

1. Revisar esta minuta e obter decisões explícitas nos itens pendentes.
2. Atualizar contratos originais e documentos de apoio somente conforme decisões aprovadas.
3. Gerar v0.3 final e checklist de aprovação.
4. Após aprovação explícita da arquitetura, iniciar GATE 1 autenticado e somente leitura no Supabase.
5. Preparar migrations locais somente após inventário remoto e aprovação do contrato de schema.

**Regra de segurança:** esta minuta não autoriza supabase link, db push, db reset, SQL remoto, seed, deploy ou alteração de autenticação.
