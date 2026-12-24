# Contratos v0.2 — consolidação, decisões e compatibilidade

**Status:** AJUSTAR. Este documento não é contrato canônico aprovado e não autoriza migrations, código de autorização ou alterações no banco remoto.

**Base:** os cinco contratos v0.2 e uma leitura local dos documentos de apoio `SCHEMA_CONTRACTS.md`, `RBAC_MODEL.md`, `RLS_POLICY_DESIGN.md`, `PERMISSION_MATRIX.md` e `SECURITY_CHECKLIST.md`. A comparação revelou conflitos concretos, listados abaixo; por isso, a compatibilidade ainda não está aprovada.

## 1. Legenda de status

- **APROVADA:** princípio explicitamente determinado pelo proprietário ou correção técnica já solicitada por ele. A aprovação é limitada ao item e não aprova o documento inteiro, schema, migration ou implementação.
- **PROPOSTA:** recomendação que depende de aprovação do responsável antes de virar regra canônica.
- **PENDENTE:** decisão aberta ou representação física ainda não definida.
- **BLOQUEADORA:** impede migration ou implementação até ser resolvido e adequadamente implementado.

## 2. Regras transversais

### 2.1 Identidade e autenticação

- `auth.uid()` é uma função SQL usada no contexto da requisição ao PostgreSQL para obter o identificador do usuário do JWT. Não é o retorno literal de uma chamada server-side ao Supabase Auth.
- O fluxo deve separar:
  1. validação da sessão pelo servidor, conforme o fluxo de autenticação adotado;
  2. identificação do usuário no contexto da requisição ao banco;
  3. resolução do `iam.app_users` correspondente;
  4. verificação de status e autorização para a operação.
- A validação no servidor e a checagem no banco são camadas complementares. O status do principal deve ser lido no banco, não apenas em claims JWT potencialmente desatualizados.
- O Proxy é uma camada opcional de entrada/atualização de sessão. Não é um serviço de autorização chamado internamente pela operação. Manter o arquivo pendente inativo enquanto o fluxo de sessão, o matcher e o tratamento de cookies não estiverem aprovados.
- Uma pessoa pode existir sem conta. Uma conta Auth não é uma pessoa. Um vínculo organizacional não concede permissão. Uma role assignment não cria vínculo organizacional.
- Múltiplos provedores associados à mesma identidade de usuário Auth não devem criar pessoas duplicadas. Não presumir que seja necessária uma tabela de identidades adicional: confirmar o modelo e as capacidades habilitadas no Supabase antes de fixar o schema.
- A exclusão de uma identidade Auth não deve apagar automaticamente o principal e suas atribuições. O ciclo de vida precisa preservar histórico, auditoria e capacidade de investigação.
- `ROOT`/administração da plataforma não pode ser inferido do nome de uma role, como `admin_master`, nem da ausência de tenant/contexto.

### 2.2 Escopos

- `platform`: administração da plataforma, fora da hierarquia de tenants.
- `tenant`: acesso limitado a um tenant.
- `organization`: acesso a uma organização dentro de um tenant.
- `unit`: acesso a uma unidade dentro de uma organização.
- Não usar `global` como sinônimo de platform nem permitir que uma atribuição sem organização significasse automaticamente acesso à plataforma.
- A representação física de atribuições sem `tenant_id` para platform permanece pendente até definir o modelo.
- Uma assignment representa um único escopo explícito; hierarquia ou ampliação de escopo não é implícita.

### 2.3 Contexto e autorização

| Elemento                    | O que deve comprovar                                                                    |
| --------------------------- | --------------------------------------------------------------------------------------- |
| `people.organization_links` | Relação factual da pessoa com a organização/unidade. Não concede acesso.                |
| `dispatcher.user_contexts`  | Proposta de disponibilidade/seleção de contexto. Não concede permissão.                 |
| Assignment de role em IAM   | Atribuição de capacidade de executar ações em determinado escopo; nome físico pendente. |
| Permissão efetiva           | Resultado da avaliação da ação, recurso, escopo e contexto.                             |

- A seleção de contexto não pode conceder acesso. Um vínculo de pessoa também não pode conceder acesso.
- O Dispatcher valida/resolve contexto; IAM decide a permission. O Dispatcher não é mecanismo de concessão nem substitui RLS.
- Contexto ausente não significa `platform`, `global` ou tenant padrão. Um padrão só pode existir por regra explícita, determinística e aprovada; não escolher o primeiro vínculo arbitrariamente.
- Contexto revogado, expirado, suspenso ou inconsistente nega a operação.
- Trocar contexto não altera roles, atribuições ou claims de autoridade.
- Cache de autorização não é autoridade na primeira versão. Se houver cache futuro, a chave deve incluir principal, escopo e contexto, com invalidação confiável após revogação.
- A autorização deve considerar o estado vigente no momento da operação. Role revogada, contexto suspenso ou principal desativado não pode continuar autorizando mutações por decisão antiga em cache.
- Múltiplas roles somam permissões somente dentro dos escopos e vínculos válidos. Sem concessão efetiva, negar.
- `allow/deny` e regras ficam fora da primeira versão até decisão formal com precedência, validação e auditoria.
- Lotes exigem validação de cada registro. **PROPOSTA:** mutações sensíveis de IAM, CORE e PEOPLE são all-or-nothing. Para operações comerciais, a política pode variar por domínio, desde que cada item seja autorizado individualmente.
- Falha de autenticação, contexto, autorização, policy ou função auxiliar deve resultar em negação, não em fallback permissivo.

### 2.4 RLS e auditoria

- Schema privado para funções auxiliares de autorização, fora da exposição pública da API.
- Proprietário controlado para cada função privilegiada.
- `search_path` fixo nas funções `SECURITY DEFINER`.
- `EXECUTE` concedido somente às roles necessárias.
- Ausência de parâmetros que permitam ao chamador escolher arbitrariamente outro usuário ou identidade.
- Verificação do status atual do `app_user` no banco, não apenas em claims JWT.
- Testes de recursão de RLS e de acesso indireto às tabelas de IAM e Dispatcher.
- **PROPOSTA:** auditoria append-only com `UPDATE`/`DELETE` bloqueados para papéis comuns por grants/controles no banco; a documentação sozinha não garante o comportamento.
- **PENDENTE:** definir para quais transações a mutação e seu evento de auditoria são atômicos e qual o comportamento em falha.
- `service_role` pode ignorar RLS. Não usar como solução genérica para operações de usuário; exigir autorização independente, escopo estrito, auditoria e segredo apenas no servidor quando houver necessidade excepcional.
- Views, RPCs, Storage, jobs e exportações recebem análise de acesso equivalente à tabela direta.
- A origem da decisão de autorização deve vir do servidor/sistema/integrador confiável, não de um campo declarado pelo cliente.

### 2.5 Integridade relacional e lotes

- **APROVADA (invariante):** FKs independentes não garantem que uma unidade pertença à organização correta e que essa organização pertença ao tenant informado. O modelo físico deve usar constraints compostas ou mecanismo equivalente, com testes negativos.
- Aplicações em lote devem validar cada item, não apenas o primeiro ID ou o contexto selecionado.
- **PROPOSTA:** lotes críticos de IAM/CORE/PEOPLE são all-or-nothing; definir por domínio a falha parcial permitida, isolamento e idempotência.
- Auditoria deve identificar ator, principal, contexto, ação, recurso, resultado e correlação. O vínculo histórico precisa continuar inteligível mesmo quando uma conta Auth ou um principal for desativado ou removido.
- `anon` é role do acesso/API do Supabase, não role de negócio do IAM; tratá-la separadamente na matriz de acesso.

## 3. Registro de decisões

| ID    | Decisão                                                                                                                                                                                                                          | Status                 | Efeito / observação                                                                                                                          |
| ----- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------- | -------------------------------------------------------------------------------------------------------------------------------------------- |
| D-001 | Corrigir a representação: `auth.uid()` é função SQL no contexto da requisição, não retorno de chamada ao Auth. Separar validação de sessão, identificação no banco, resolução de `app_user` e verificação de status/autorização. | APROVADA               | Correção técnica necessária no fluxo e no diagrama.                                                                                          |
| D-002 | Manter o Proxy opcional e não ativar `proxy.pending.ts` enquanto sessão, matcher e cookies não estiverem aprovados.                                                                                                              | APROVADA               | O Proxy não é camada de autorização.                                                                                                         |
| D-003 | Preservar a regra: pessoa pode existir sem conta; conta Auth não é pessoa.                                                                                                                                                       | APROVADA               | Princípio central do modelo.                                                                                                                 |
| D-004 | Manter `platform` como domínio separado de tenant.                                                                                                                                                                               | PROPOSTA               | Representação física sem `tenant_id` pendente.                                                                                               |
| D-005 | Não usar `global` como enum ambíguo nem como sinônimo de `platform`.                                                                                                                                                             | BLOQUEADORA            | O rascunho `SCHEMA_CONTRACTS.md` usa `global`; revisar atribuições e constraints antes de migration. Não é evidência do schema remoto atual. |
| D-006 | Limitar a primeira versão a um app_user por pessoa, sujeito a aprovação de produto.                                                                                                                                              | PROPOSTA               | O rascunho de schema não tem unicidade em `person_id`.                                                                                       |
| D-007 | Provedores associados à mesma identidade Auth não duplicam pessoa.                                                                                                                                                               | PROPOSTA               | Confirmar capacidades/configuração Supabase; não presumir necessidade de tabela extra de identidades.                                        |
| D-008 | Não excluir em cascata principal e atribuições quando identidade Auth for removida; preservar histórico e auditoria.                                                                                                             | BLOQUEADORA            | O rascunho usa cascade em `auth_user_id`; definir lifecycle antes de migration.                                                              |
| D-009 | `dispatcher.user_contexts` representa disponibilidade/seleção, separada de IAM assignment.                                                                                                                                       | PROPOSTA               | Nome físico da tabela de assignments IAM ainda não decidido.                                                                                 |
| D-010 | `people.organization_links` é relação factual; não concede acesso.                                                                                                                                                               | APROVADA               | Requisito de contexto, se houver, deve ser uma regra explícita e separada.                                                                   |
| D-011 | Múltiplas roles somam permissões somente dentro dos escopos e vínculos válidos.                                                                                                                                                  | PROPOSTA               | Sem herança inferida; sem concessão fora do escopo.                                                                                          |
| D-012 | `allow/deny` e regras ficam fora da primeira versão até decisão formal.                                                                                                                                                          | BLOQUEADORA            | O rascunho de schema inclui `iam.rules`, `role_rules` e overrides; reconciliar antes de migration.                                           |
| D-013 | Cache de autorização não é autoridade na primeira versão.                                                                                                                                                                        | PROPOSTA               | Se houver cache, exigir chave com principal/escopo/contexto e invalidação.                                                                   |
| D-014 | RLS com funções auxiliares privadas, owner controlado, `search_path` fixo, grants mínimos e sem parâmetro de identidade arbitrária.                                                                                              | PROPOSTA               | Pré-requisito para implementação segura de RLS.                                                                                              |
| D-015 | Auditoria append-only com `UPDATE`/`DELETE` bloqueados para papéis comuns por grants e controles no banco.                                                                                                                       | PROPOSTA               | Aprovar a semântica e garantir enforcement antes de liberar o caminho de escrita.                                                            |
| D-016 | Definir quando mutação e auditoria são atômicas e o comportamento em falha de auditoria.                                                                                                                                         | PENDENTE               | Política ainda aberta; aplicar a operações críticas e mutações com evento obrigatório.                                                       |
| D-017 | Garantir integridade tenant/organização/unidade com constraints compostas ou mecanismo equivalente e testes negativos.                                                                                                           | APROVADA / BLOQUEADORA | Invariante aprovada; migration bloqueada até demonstrar enforcement físico e testes negativos.                                               |
| D-018 | Lotes sensíveis de IAM, CORE e PEOPLE all-or-nothing; comerciais podem variar por domínio, com autorização por item.                                                                                                             | PROPOSTA               | Definir falha parcial, isolamento e idempotência.                                                                                            |
| D-019 | Considerar estado vigente no momento da operação e invalidar decisões obsoletas após revogação/status.                                                                                                                           | PROPOSTA               | Inclui revogação, suspensão de contexto e desativação de principal.                                                                          |
| D-020 | Preservar vínculo histórico de auditoria após desativação/remoção de conta ou principal.                                                                                                                                         | PROPOSTA               | `actor_app_user_id` com `set null` pode perder atribuição; avaliar snapshot/identidade imutável.                                             |
| D-021 | Executar auditoria remota somente leitura antes de qualquer migration.                                                                                                                                                           | BLOQUEADORA            | Estado remoto de Auth, schemas, grants, policies, funções, triggers e migrations não verificado.                                             |
| D-022 | Validar compatibilidade entre os cinco contratos e `SCHEMA_CONTRACTS`, `RBAC_MODEL`, `RLS_POLICY_DESIGN`, `PERMISSION_MATRIX` e `SECURITY_CHECKLIST`.                                                                            | PENDENTE               | Todos foram lidos localmente; os conflitos abaixo impedem declarar compatibilidade integral.                                                 |
| D-023 | Definir a representação física de platform sem `tenant_id` antes de migration.                                                                                                                                                   | PENDENTE               | Platform permanece conceito separado; implementação física pendente.                                                                         |
| D-024 | `ROOT`/administração da plataforma não surge do nome de role ou da ausência de tenant/contexto.                                                                                                                                  | APROVADA               | Implementação e elevação privilegiada permanecem pendentes.                                                                                  |
| D-025 | `anon` é role de acesso da API/PostgreSQL, não role de negócio do IAM.                                                                                                                                                           | APROVADA               | Separar roles técnicas Supabase da matriz de roles IAM.                                                                                      |
| D-026 | Distinguir decisão `allowed/denied` do resultado técnico `success/failure` e derivar origem de fonte confiável.                                                                                                                  | BLOQUEADORA            | O rascunho `audit.events` não fecha essa semântica nem impede origem declarada pelo cliente.                                                 |
| D-027 | Alinhar o conceito de assignment IAM com o nome físico proposto.                                                                                                                                                                 | PENDENTE               | Contratos usam o conceito “role assignment”; `SCHEMA_CONTRACTS.md` chama a tabela `iam.user_roles`.                                          |
| D-028 | Roles administrativas e grants da `PERMISSION_MATRIX.md` não são permissões aprovadas.                                                                                                                                           | PENDENTE               | Matriz identifica roles como proposta, mas não define escopos efetivos; não seedar nem assumir `admin`/`super_admin`.                        |
| D-029 | Auditoria deve permitir rastrear decisão/operação por principal, contexto, ação, recurso, resultado e origem confiável.                                                                                                          | APROVADA               | Requisito; campos e enforcement físico ainda precisam ser projetados e testados.                                                             |

## 4. Correções por contrato

### 4.1 Autenticação

- Corrigir o diagrama para não representar o Proxy como etapa interna da operação. O Proxy é opcional, na entrada ou na atualização de sessão.
- Substituir “servidor recebe `auth.uid()` como retorno de Auth” pela sequência: validação de sessão no servidor; identificação no contexto do banco via `auth.uid()`; resolução de `iam.app_users`; verificação de status e autorização.
- Manter servidor e banco como barreiras complementares. O cliente não decide acesso.
- Não ativar o arquivo pendente antes de aprovar fluxo de sessão, matcher, cookies e erros.

### 4.2 IAM/RBAC

- Tabela de escopos: `platform`, `tenant`, `organization`, `unit`, com representação e constraints a definir. Não usar `global`.
- Role é conjunto nomeado de responsabilidades/permissions; permission é capacidade específica; scope limita; assignment associa principal, role e scope. `ROOT` não é concedido por nome de role.
- Cardinalidade proposta: uma identidade Auth vinculada a no máximo um app_user; app_user humano a uma pessoa; pessoa pode não ter app_user; primeira versão limita um app_user por pessoa, sujeito a aprovação. Provedores não devem duplicar a pessoa; não presumir tabela extra de identidade.
- Sem `allow/deny` ou regras na primeira versão. Sem cache como autoridade.
- Roles múltiplas somam apenas dentro de escopos e vínculos válidos. Sem herança inferida.
- Atribuições e revogações auditadas; aprovação para autoatribuição, escalonamento, último administrador e alto impacto permanece pendente.

### 4.3 Dispatcher

- Separar formalmente: vínculo factual de PEOPLE, disponibilidade/seleção de `user_contexts`, assignment de role em IAM (nome físico pendente) e permission efetiva.
- Dispatcher resolve/valida o contexto por operação; IAM decide permission. Dispatcher não concede, não cria vínculos e não confia em contexto do cliente.
- Contexto pode omitir organização/unidade apenas quando o contrato da operação permitir explicitamente. Não presumir que toda operação exige unidade.
- Contexto ausente não significa `platform`, `global` ou tenant padrão; regra explícita e aprovada é necessária. Não escolher primeiro vínculo.
- Lote valida cada item; política all-or-nothing ou partial success por domínio.

### 4.4 PEOPLE e CORE

- Preservar pessoa independente de conta, conta não como pessoa, vínculo não como permissão e role assignment não como vínculo.
- Decidir cardinalidade, fusão, duplicidade, múltiplas unidades e ciclo de vida de links.
- Evitar exclusão em cascata que apague principal/assignments ou torne a autoria histórica ininteligível.
- Não criar tenant, organização ou unidade fictícios para satisfazer tela.
- Garantir integridade tenant/organização/unidade com constraints compostas ou equivalente.
- Minimizar dados pessoais, definir finalidade, acesso mínimo, retenção e classificação; não usar e-mail, nome ou telefone como identificador de permissão.
- Exclusão/anonimização preservar integridade e trilha conforme política aprovada.

### 4.5 Segurança RLS

- Definir schema privado, funções auxiliares, owner, `search_path`, grants e semântica de falha fechada.
- Não aceitar `tenant_id`, role, permission ou contexto do cliente como verdade.
- Usar `auth.uid()` no contexto do banco e resolver `app_user` no banco; checar status atual.
- Evitar recursão de policies e mapear a cadeia de leitura de IAM/Dispatcher; testar acesso indireto por views, joins, RPCs e Storage.
- Grants explícitos por role técnica e operação; RLS habilitado e `FORCE` quando aplicável; `service_role` fora de operações comuns.
- Distinguir resultado de autorização (`allowed/denied`) de resultado da operação (`success/failure`); a origem do evento vem de contexto confiável, não de input do cliente.
- Auditoria append-only é proposta; definir enforcement por grants/controles, atomicidade e resposta a falha antes da implementação.
- Matriz de acesso por tabela, operação e role, com casos negativos de tenant crossing, IDOR, update para outro escopo, insert forjado, lote, export e caminho indireto.

## 5. Mapa contrato ↔ schema (provisório)

| Área                       | Referência de schema                                                                             | Conflito ou pendência                                                                                                                                                                                | Status                 |
| -------------------------- | ------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------- |
| Escopo                     | `iam.user_roles.scope_type`                                                                      | `global` ambíguo; `tenant_id` obrigatório não representa `platform`; organization obrigatória fora de global também afeta atribuição tenant-wide                                                     | BLOQUEADORA            |
| Identidade                 | `iam.app_users`                                                                                  | `auth_user_id` tem cascade; `person_id` não tem unicidade para cardinalidade proposta; provedores devem ser confirmados no modelo Auth antes de inventar relação adicional                           | BLOQUEADORA / PENDENTE |
| Contexto                   | `dispatcher.contexts`                                                                            | Organization obrigatória; o contrato deixa o nível organizacional opcional por operação. Definir se precisa de contexto tenant-wide e como representar                                               | PENDENTE / BLOQUEADORA |
| Regras/exceções            | `iam.rules`, `role_rules`, `user_permission_overrides`                                           | Incluídos no schema, mas fora da primeira versão no contrato IAM                                                                                                                                     | BLOQUEADORA            |
| Nomenclatura de assignment | `iam.user_roles`                                                                                 | Os contratos usam “role assignment” como conceito; nome físico e correspondência com `user_roles` precisam ser aprovados                                                                             | PENDENTE               |
| Integridade relacional     | FKs em `organization_links`, `user_roles`, `contexts`, `audit`                                   | FKs independentes não garantem unit→organization→tenant                                                                                                                                              | BLOQUEADORA            |
| Auditoria                  | `audit.events`                                                                                   | `success/failure` não expressa necessariamente decisão `allowed/denied`; `origin` inclui client e não deve ser confiado sem validação; `actor_app_user_id SET NULL` pode perder atribuição histórica | BLOQUEADORA / PENDENTE |
| `service_role`             | Contrato e schema                                                                                | Bypass de RLS não é bloqueado por código/CI; depende de disciplina operacional                                                                                                                       | PENDENTE               |
| Matriz de permissões       | `PERMISSION_MATRIX.md`                                                                           | `anon` aparece junto de roles de negócio e `admin`/`super_admin` não têm escopos efetivos aprovados                                                                                                  | PENDENTE               |
| Documentos de apoio        | `SCHEMA_CONTRACTS`, `RBAC_MODEL`, `RLS_POLICY_DESIGN`, `PERMISSION_MATRIX`, `SECURITY_CHECKLIST` | Revisão local feita; compatibilidade semântica integral depende de resolver os conflitos acima                                                                                                       | PENDENTE               |

## 6. Matriz de testes mínima

- `anon` (role técnica Supabase, não role IAM): dados privados negados; conteúdo publicado apenas quando a policy permitir.
- Autenticado sem `app_user` ativo: áreas protegidas negadas.
- Principal desativado ou sessão Auth válida: acesso negado pela checagem no banco.
- Sem permission, com role expirada/revogada ou fora de escopo: negado.
- Tenant A não acessa tenant B, inclusive conhecendo o ID; update não move para outro escopo; insert com escopo forjado falha.
- Contexto expirado/revogado/suspenso: negado.
- Vínculo de PEOPLE sem role: negado. Para operações que exigem contexto organizacional, role sem elegibilidade a esse contexto: negado.
- Operação `platform`: não herda assignment ou contexto de tenant; exige autorização de plataforma explicitamente aprovada.
- Múltiplas roles: soma apenas dentro de escopos válidos; sem ampliação indevida.
- Lote: cada item autorizado; all-or-nothing ou política de falha parcial conforme domínio.
- Views, joins, RPCs, Storage, exportações e jobs: mesmo isolamento da tabela direta.
- Funções auxiliares: owner, `search_path`, grants, identidade do chamador e ausência de recursão.
- Auditoria, se append-only for aprovada: sem `UPDATE`/`DELETE` por papéis comuns; ator/histórico preservado após desativação.
- Concorrência/revogação: mutação revalida estado vigente; decisão antiga não autoriza após revogação.

## 7. Ordem de aprovação

1. Revisar e aprovar esta v0.2 como camada de decisões, sem aprovar schema ou migration.
2. Concluir o mapa contrato ↔ schema, resolvendo os conflitos marcados.
3. Executar auditoria remota somente leitura após autenticação autorizada.
4. Transformar RLS em matriz executável por tabela, operação e role, com funções auxiliares e grants.
5. Validar a matriz de testes, incluindo caminhos indiretos e lotes.
6. Somente após revisão final avaliar desenho físico e migrations locais.

Não executar migrations, código de autorização ou alterações remotas nesta fase.

## 8. Referências

- `docs/03-security/AUTHENTICATION_CONTRACT.md`
- `docs/03-security/IAM_RBAC_CONTRACT.md`
- `docs/01-architecture/DISPATCHER_CONTRACT.md`
- `docs/01-architecture/PEOPLE_CORE_CONTRACT.md`
- `docs/03-security/RLS_SECURITY_CONTRACT.md`
- `docs/02-database/SCHEMA_CONTRACTS.md`
- `docs/03-security/RBAC_MODEL.md`
- `docs/03-security/RLS_POLICY_DESIGN.md`
- `docs/03-security/PERMISSION_MATRIX.md`
- `docs/03-security/SECURITY_CHECKLIST.md`
