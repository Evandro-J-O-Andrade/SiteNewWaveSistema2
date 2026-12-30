# Revisão corretiva dos contratos v0.3

**Status: RELATÓRIO DE REVISÃO — NÃO CANÔNICO.**

Este documento revisa a minuta `CONTRACTS_V0.3_DRAFT.md` presente na `main` no commit `88a392f8c05a4742028e98d6826890d3c63851a1`. Não aprova o contrato, schema, migrations, seeds, autenticação, RLS, código ou alterações no Supabase remoto.

## 1. Parecer

A v0.3 melhora a separação entre decisões, propostas, pendências e impactos técnicos. Os invariantes de identidade, contexto, IAM, Dispatcher, RLS e isolamento multi-tenant estão alinhados com a direção arquitetural.

**Resultado: manter em revisão. Não liberar DDL ou implementação a partir desta minuta.**

O documento reconhece corretamente que vários princípios estão definidos, mas seu enforcement físico ainda não foi demonstrado. A aprovação de um princípio não equivale à aprovação de sua implementação.

## 2. Correções obrigatórias antes da versão canônica

### 2.1 R01 — identidade, cardinalidade e lifecycle

- Decidir explicitamente a cardinalidade entre pessoa e `iam.app_users`.
- Definir se a v1 aceita somente contas humanas.
- Manter contas compartilhadas e de serviço fora da v1 enquanto não houver modelo próprio.
- Separar desativação, suspensão, revogação e exclusão de Auth.
- Não usar cascata destrutiva que apague assignments ou autoria histórica.
- Não transformar a proposta de uma conta por pessoa em constraint UNIQUE antes da decisão explícita.

**Evidência necessária:** DDL coerente com a cardinalidade aprovada e testes de duplicidade, desativação, exclusão e preservação histórica.

### 2.2 R02/R23/R24 — platform, global e ROOT

- Remover a ambiguidade de `global`; usar `platform` somente com semântica e representação explícitas.
- Ausência de `tenant_id`, organização, unidade ou contexto nunca concede acesso global.
- ROOT não é role, tenant especial, bypass de RLS ou privilégio inferido pelo nome.
- Definir a representação física do proprietário da plataforma, por exemplo uma associação própria em `core.platform_owners`, ligada à identidade/principal e validada pelo IAM. O nome e o DDL permanecem proposta até aprovação.
- Atribuições platform não devem carregar tenant, organization ou unit como se fossem escopo operacional comum.

**Evidência necessária:** tabela verdade para platform, tenant, organization e unit; constraints e testes negativos que provem ausência de ampliação implícita de escopo.

### 2.3 R03/R04/R25/R28 — catálogo RBAC e nomenclatura

- `anon`, `authenticated` e `service_role` são identidades/roles técnicas Supabase/PostgreSQL, não roles de negócio IAM.
- `admin` e `super_admin` continuam propostas sem poderes efetivos até aprovação de ownership, escopo máximo, permissões e delegação.
- ROOT permanece separado do catálogo de roles.
- Padronizar `permission.code` como `domain.resource.action` em schema, contratos, matriz, logs e testes.
- Corrigir divergências antigas que usam dois-pontos ou misturam roles técnicas e IAM.
- Toda célula condicionada da matriz deve apontar para predicado e escopo verificáveis; não deixar `~` sem semântica.

**Evidência necessária:** catálogo e matriz reconciliados, sem role técnica no IAM e sem concessão implícita por nome.

### 2.4 R05 — rules e overrides

A proposta de diferir `iam.rules`, `iam.role_rules` e `iam.user_permission_overrides` na v1 é coerente com uma primeira implementação menor e auditável.

Antes do DDL, confirmar explicitamente a decisão. Se forem mantidos, definir precedência, allow/deny, validade, desempate, delegação, auditoria e testes. Não deixar estruturas no schema sem semântica aprovada.

### 2.5 R06 — elegibilidade e contexto do Dispatcher

- PEOPLE comprova vínculo factual; IAM comprova atribuição de capacidade; Dispatcher resolve elegibilidade/contexto.
- Nenhum vínculo PEOPLE ou contexto selecionado concede permission.
- Escolher a fonte autoritativa de contextos selecionáveis: derivação dinâmica, membership materializado ou modelo híbrido.
- Definir quem concede/revoga, expiração, sincronização e efeito imediato da revogação.
- Não selecionar automaticamente o primeiro vínculo.
- Definir operações sem organização/unidade e o nível de contexto exigido por operação.

**Evidência necessária:** testes de contexto inexistente, revogado, de outro tenant, sem vínculo factual e sem assignment IAM válida.

### 2.6 R07 — integridade hierárquica

FKs independentes não garantem que tenant, organização e unidade pertençam à mesma hierarquia.

- Definir chaves únicas compostas de referência.
- Aplicar FKs compostas ou mecanismo equivalente em vínculos PEOPLE, assignments IAM, contexts e auditoria.
- Não substituir integridade do banco por filtros da aplicação.

**Evidência necessária:** testes negativos com combinações cruzadas de tenant/organization/unit rejeitadas pelo PostgreSQL.

### 2.7 R08/D-026 — auditoria e origem confiável

Separar obrigatoriamente:

- decisão de autorização: `allowed` / `denied`;
- resultado da operação: `not_executed` / `success` / `failure`;
- motivo categorizado e estável;
- origem atribuída por servidor ou sistema autenticado confiável.

Não aceitar origem, ator, tenant, contexto ou decisão de autorização fornecidos livremente pelo cliente.

O evento deve preservar referência histórica minimizada do ator, principal, contexto, ação, recurso, instante e correlation/request ID. Definir quais mutações exigem evento na mesma transação e o comportamento quando a auditoria obrigatória falha.

**Testes necessários:** origem forjada, negação de autorização, operação não executada, falha técnica, sucesso e ator após desativação.

### 2.8 D-029 — retenção e enforcement da auditoria

D-029 não deve agrupar como se fossem uma única implementação:

1. retenção e prazo de conservação;
2. append-only/imutabilidade;
3. preservação minimizada do ator histórico;
4. atomicidade da auditoria;
5. trilha de rastreabilidade e correlação.

Separar requisitos aprovados, decisões pendentes e mecanismos físicos. Definir enforcement no banco por grants e controles adequados, sem presumir que uma tabela chamada audit ou uma policy isolada torna os eventos imutáveis.

**Evidência necessária:** matriz de operação × evento obrigatório × atomicidade × retenção, grants mínimos e testes de UPDATE/DELETE por papéis não autorizados.

### 2.9 R09 — temporalidade

Escolher entre estado atual mutável com histórico separado ou registros versionados. Definir sobreposição, reativação, revogação, validade e horário de referência para roles e contextos.

A combinação de `valid_from`, `valid_to`, `status`, `is_active` e UNIQUE precisa representar um lifecycle único, sem períodos históricos impossíveis de registrar.

### 2.10 R10 — exemplo de RLS

O exemplo `ON public.cms.pages` em `RLS_POLICY_DESIGN.md` não deve ser tratado como SQL executável: a referência de relação PostgreSQL não admite três componentes nesse formato.

Marcar explicitamente como pseudocódigo ou corrigir somente após aprovação do schema CMS. Nenhum exemplo deve ser copiado para migration sem parser, teste local, grants e revisão de escopo.

### 2.11 R11 — auditoria remota

A auditoria remota continua sendo gate obrigatório e somente leitura. Deve produzir evidência datada sobre histórico de migrations, schemas, tabelas, extensões, grants, policies, funções, triggers, Auth e Storage.

Não executar `db push`, `db reset`, seed ou SQL de escrita remota como parte dessa auditoria.

### 2.12 R12 — cascatas e lifecycle

Definir política de arquivamento, inativação e exclusão física por entidade. Preservar vínculos factuais, assignments e referências históricas quando necessários à auditoria. Cascatas devem ser justificadas por entidade e cobertas por testes.

## 3. Reconciliação documental necessária

Antes de declarar a v0.3 canônica, atualizar ou marcar como superseded os documentos que ainda divergem:

- `SCHEMA_CONTRACTS.md`: `global` versus `platform`, hierarquia composta, cardinalidade e lifecycle.
- `RBAC_MODEL.md`: roles técnicas versus IAM, código de permission e rules/overrides.
- `PERMISSION_MATRIX.md`: catálogo, escopos, células condicionadas e papéis administrativos.
- `RLS_POLICY_DESIGN.md`: schema real, pseudocódigo versus SQL executável e grants.
- Contratos de Authentication, PEOPLE, IAM/RBAC, Dispatcher e RLS: cardinalidade, contexto, lifecycle, auditoria e enforcement.
- `SECURITY_CHECKLIST.md` e demais relatórios: evidências e critérios verificáveis.

A matriz R01–R12 e D-001–D-029 deve apontar para a seção contratual, a decisão, o objeto físico futuro e o teste que comprovará o enforcement.

## 4. Achado de segurança no repositório

A versão atual de `.env.example` na `main` contém um valor não-placeholder associado a `OLLAMA_API_KEY`. O valor não é reproduzido neste relatório.

Tratar a credencial como potencialmente exposta: revogar/rotacionar no provedor, substituir o conteúdo versionado por placeholder e verificar o histórico Git. Não basta apagar o valor apenas em um commit posterior se a credencial continuar válida.

## 5. Critérios para liberar a v0.3

- [ ] Resolver R01–R06 e R08 como decisões explícitas.
- [ ] Fechar R07, R09, R10 e R12 no desenho físico e nos testes.
- [ ] Definir a representação platform/ROOT sem inferência ou tenant especial.
- [ ] Reconciliar RBAC, matriz, schema, Dispatcher e RLS.
- [ ] Definir o contrato executável de helpers, owners, search_path e grants.
- [ ] Definir auditoria, origem confiável, ator histórico, atomicidade e retenção.
- [ ] Corrigir a credencial exposta em `.env.example` e verificar o histórico.
- [ ] Atualizar documentos de apoio e manter rastreabilidade.
- [ ] Executar revisão independente e registrar aprovação explícita do responsável.

## 6. Sequência permitida

1. Resolver decisões pendentes e corrigir os documentos de apoio.
2. Publicar uma v0.3 final para aprovação explícita.
3. Após aprovação arquitetural, executar GATE 1 autenticado e somente leitura no Supabase.
4. Consolidar o contrato físico do banco e comparar com o histórico real.
5. Preparar migrations locais e testes somente depois da aprovação do schema.
6. Aplicar qualquer alteração remota apenas com autorização específica.

**Esta revisão é documental. Não cria nem aprova tabelas, migrations, seeds, políticas RLS, autenticação, código ou alterações remotas.**
