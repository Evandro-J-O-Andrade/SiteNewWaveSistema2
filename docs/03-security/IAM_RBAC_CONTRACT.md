# Contrato de IAM/RBAC

- **Versão:** 0.2
- **Status:** proposta consolidada para revisão; sem tabelas, permissões, papéis ou seeds criados.
- **Escopo:** modelar principals de aplicação, catálogo de permissões, papéis, atribuições e decisões de autorização.

**Classificação:** `APROVADA` indica princípio explicitamente definido pelo proprietário; `PROPOSTA` é recomendação ainda não aprovada; `PENDENTE` requer decisão ou evidência; `BLOQUEADORA` impede implementação/migration até resolução. Evidências locais/remotas são rotuladas separadamente e não equivalem a decisões.

## 1. Invariantes

1. **APROVADA:** autenticação identifica o principal; não implica autorização.
2. **APROVADA:** pessoa, usuário Auth, usuário de aplicação, vínculo organizacional, role, permission, scope e assignment são conceitos distintos.
3. **APROVADA:** autorização é negada por padrão; ausência de concessão nunca equivale a permissão.
4. **APROVADA:** autorização efetiva exige validação no servidor e no PostgreSQL/RLS; a UI não protege recursos.
5. **APROVADA:** nenhuma role nomeada `admin`, `admin_master`, `ROOT` ou similar concede acesso global implicitamente.
6. **PROPOSTA:** catálogo, roles, role-permissions e assignments são dados persistidos e auditáveis; a aplicação não mantém mapas locais de concessões.

## 2. Modelo conceitual proposto

| Conceito             | Domínio proposto | Significado                                                                                                        |
| -------------------- | ---------------- | ------------------------------------------------------------------------------------------------------------------ |
| App user             | `iam`            | Principal interno autorizado a usar a aplicação; associado à identidade Auth e, para pessoas humanas, a uma pessoa |
| Role                 | `iam`            | Agrupamento nomeado de responsabilidades, representado por associações a permissions; não é uma permission em si   |
| Permission           | `iam`            | Capacidade atômica sobre recurso/ação, por exemplo `cms.pages.publish`                                             |
| Role permission      | `iam`            | Associação entre role e permission                                                                                 |
| Role assignment      | `iam`            | Concessão de role a um app user, com escopo, validade, status e concessor                                          |
| Scope                | IAM/CORE         | Limite explícito da assignment; restringe onde a role se aplica e não concede capacidade por si só                 |
| Context membership   | `dispatcher`     | Contexto que o app user pode selecionar/usar; não concede por si só ações                                          |
| Effective permission | Derivada         | Decisão calculada para identidade + ação + recurso + contexto + instante                                           |

Modelo lógico:

```mermaid
erDiagram
  AUTH_USER ||--o| APP_USER : identifica
  PERSON ||--o| APP_USER : representa
  APP_USER ||--o{ ROLE_ASSIGNMENT : recebe
  ROLE ||--o{ ROLE_PERMISSION : agrega
  PERMISSION ||--o{ ROLE_PERMISSION : compoe
  ROLE ||--o{ ROLE_ASSIGNMENT : atribuida
  APP_USER ||--o{ USER_CONTEXT : pode_selecionar
  CONTEXT ||--o{ USER_CONTEXT : disponibiliza
  ROLE_ASSIGNMENT }o--o| CONTEXT : limitada_por
```

O diagrama é conceitual. Cardinalidades, constraints e nomes finais dependem de aprovação e não representam schema implantado.

## 3. Semântica da decisão

Proposta de decisão por operação:

```text
permitir =
  identidade_auth_validada
  AND app_user_ativo
  AND contexto_ativo_e_autorizado
  AND atribuicao_vigente_no_escopo
  AND permission_concedida_por_role_ativa
  AND recurso_pertence_ao_escopo
  AND RLS_permite_a_linha
```

Qualquer predicado ausente, inválido ou não verificável resulta em negação. A decisão deve ser repetida junto à operação sensível; uma decisão anterior de UI não é prova para uma requisição posterior.

### Escopos candidatos

- `platform`: administração da plataforma, separada da hierarquia de tenants.
- `tenant`: limite de um tenant.
- `organization`: organização dentro do tenant.
- `unit`: unidade dentro da organização.

**PROPOSTA:** não usar `global` como sinônimo de `platform`. Uma assignment deve representar explicitamente um único nível/objeto de escopo; não inferir `platform` pela ausência de `tenant_id`, nem ampliar tenant → organization → unit por proximidade. A forma física de representar assignment `platform` sem `tenant_id` ainda depende de decisão.

Um escopo mais amplo não deve ser inferido a partir de um escopo menor, de um vínculo pessoal ou de um ID enviado pelo cliente. A relação hierárquica e qualquer herança precisam ser verificadas contra a estrutura real do CORE.

### ROOT e privilégios de plataforma

- **APROVADA:** `ROOT` não é concedido por nome de role nem por condição hardcoded no frontend.
- **PROPOSTA:** representar autoridade de plataforma por uma concessão explícita, auditada, com escopo `platform` e permissions de alto impacto nomeadas.
- **PENDENTE:** decidir se `ROOT` será um principal/atribuição especial ou apenas um conjunto mínimo de permissions de plataforma; definir MFA/step-up, aprovação independente, recuperação e revogação.
- **BLOQUEADORA:** não criar papel `admin_master`, wildcard de permissions ou bypass de RLS enquanto essa decisão estiver pendente.

### Combinação de concessões

- **PROPOSTA:** roles múltiplas somam permissions somente dentro dos escopos/contexts válidos; a operação exige a permission exata.
- **APROVADA:** sem concessão efetiva, negar.
- **PROPOSTA:** primeira versão sem role inheritance, `rules` condicionais ou overrides `allow/deny`.
- **PENDENTE:** caso exceções sejam necessárias, definir precedência, desempate, validade, trilha e testes antes de incluí-las.

## 4. Contrato das operações

Toda operação protegida deve declarar:

1. A identidade Auth que será validada.
2. A permission necessária, definida no catálogo aprovado.
3. O recurso/registro alvo e seu escopo real.
4. O contexto selecionado e sua validade.
5. A validação de domínio no servidor.
6. A policy RLS e os grants que protegem a operação no banco.
7. O evento de auditoria aplicável.

O cliente pode enviar um identificador de contexto ou recurso como seletor. Não pode declarar como verdade `app_user_id`, `tenant_id`, role, permission, escopo ou resultado de autorização.

## 5. Catálogo e administração de acesso

- O catálogo de permissions e as associações permission-role devem ter fonte de verdade persistida e mudanças revisáveis.
- Código pode referenciar identificadores estáveis de permission como contrato de uma operação; isso não autoriza uma lista local de usuários/roles, nem grants no frontend.
- Não popular papéis ou permissões fictícias para fazer telas parecerem funcionais.
- Concessões, revogações, alterações de catálogo e tentativas administrativas devem registrar ator, alvo, escopo, validade, resultado e instante.
- O modelo de aprovação para autoatribuição, escalonamento, revogação de último administrador e alterações de alto impacto permanece pendente.

## 6. Auditoria e comportamento de falha

- Decisões protegidas devem ser observáveis sem registrar tokens, credenciais ou payloads pessoais desnecessários.
- Negativas relevantes e alterações de IAM devem produzir eventos de auditoria com correlação à operação.
- Falha na resolução de identidade, atribuição ou contexto: negar, sem fallback para um papel privilegiado.
- Falha de auditoria em mutações críticas deve ter política definida antes da implementação; a opção recomendada é transação atômica ou bloqueio quando não for possível garantir o registro exigido.
- Cache de permission só será permitido com chave incluindo principal, escopo e contexto e mecanismo confiável de invalidação após revogação. Até isso existir, não cachear decisão como autoridade.

## 7. Casos mínimos de validação

- Autenticado sem `app_user` ativo não executa operação protegida.
- Pessoa sem conta continua existindo e não recebe acesso.
- Role sem a permission requerida não permite a operação.
- Atribuição expirada, revogada ou fora do escopo nega.
- Acesso permitido em unidade A não concede acesso à unidade B.
- Vínculo a organização não concede automaticamente role.
- Valores forjados pelo cliente para role, tenant, permission ou contexto não ampliam acesso.
- Acesso cruzado a registros por ID direto é negado pelo servidor e pelo RLS.
- Revogação produz efeito dentro do limite de consistência definido; decisões antigas em cache não continuam válidas.
- Usuário não pode ampliar a própria atribuição sem autorização independente.

## 8. Registro de decisões e bloqueios v0.2

### APROVADA

- Role é agrupamento de responsibilities/permissions; permission é capacidade específica; scope limita atuação; assignment vincula principal, role e escopo.
- `ROOT`/plataforma não pode surgir de uma role `admin_master` ou de falta de escopo.
- Falha ou ambiguidade de autorização resulta em negação.

### PROPOSTA

- Escopos `platform`, `tenant`, `organization` e `unit`; `platform` fora da hierarquia tenant.
- Assignment de role com um escopo explícito e objeto de referência consistente com o nível.
- Roles múltiplas combinam permissions concedidas dentro do contexto válido, sem herança implícita.
- Sem regras condicionais e overrides `allow/deny` na primeira versão.

### PENDENTE

- Cardinalidades finais entre identidade Auth, `iam.app_users` e pessoa; ver [Contrato PEOPLE e CORE](../01-architecture/PEOPLE_CORE_CONTRACT.md).
- Representação física de assignment `platform`, catálogo de permissions e governança de alterações.
- MFA/step-up, dupla aprovação, autoatribuição, segregação de funções, último principal privilegiado e contas não humanas.
- Política para transações de IAM e auditoria de grants/revogações.

### BLOQUEADORA

- `SCHEMA_CONTRACTS.md` e `RBAC_MODEL.md` ainda descrevem `global`, `scope_type='global'`, `iam.rules`, `iam.role_rules` e overrides `allow/deny`. Essas propostas antigas conflitam com a v0.2; reconciliar os documentos e o desenho físico antes de qualquer migration.
- O schema real, grants, Auth e migrations remotas não foram reconfirmados neste gate.

## 9. Referências

- [Contrato de autenticação](./AUTHENTICATION_CONTRACT.md)
- [Contrato do Dispatcher](../01-architecture/DISPATCHER_CONTRACT.md)
- [Contrato PEOPLE e CORE](../01-architecture/PEOPLE_CORE_CONTRACT.md)
- [Contrato de segurança RLS](./RLS_SECURITY_CONTRACT.md)
- [Modelo RBAC existente](./RBAC_MODEL.md)
