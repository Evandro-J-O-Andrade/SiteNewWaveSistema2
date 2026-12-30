# Contratos v0.3 — versão candidata

**Status:** candidata para aprovação explícita. Não é contrato canônico; não autoriza schema, migrations, seeds, código, autenticação, RLS ou alteração remota.
**Base:** `CONTRACTS_V0.3_DRAFT.md`, `CONTRACTS_V0.3_CORRECTION_REVIEW.md`, `CONTRACTS_V0.2.md`, revisão técnica v0.2, `SCHEMA_CONTRACTS.md`, `RBAC_MODEL.md`, `PERMISSION_MATRIX.md` e `RLS_POLICY_DESIGN.md`.

## 1. Decisões consolidadas na candidata

- **D-029:** separar requisito aprovado de rastreabilidade/retenção de implementação pendente. Desdobrar em schema, append-only, ator histórico, atomicidade e testes.
- **D-026:** separar `authorization_decision` (allowed/denied) de `operation_outcome` (not_executed/success/failure), motivo e origem confiável; cliente não declara origem/ator/escopo.
- **R07:** integridade tenant→organization→unit com FKs compostas/equivalente em people, IAM, contexts e audit; testes negativos.
- **R09/R12:** lifecycle único com validade/revogação/reativação; política de arquivamento/exclusão por entidade; preservar histórico/autoria; cascatas justificadas e testadas.
- **R10:** helpers RLS privados, owner, `search_path`, grants mínimos, sem identidade arbitrária; exemplo de policy é pseudocódigo, não SQL executável.
- **R03/R04/R25/R28:** separar identidades técnicas (`anon`, `authenticated`, `service_role`) de roles IAM; `admin`/`super_admin` permanecem propostas; ROOT não é role; `permission.code` como `domain.resource.action`; matriz sem roles técnicas e sem `~` sem predicado.
- **R05:** rules/overrides diferidos na v1 até decisão; não manter estruturas no schema com semântica aprovada.
- **R06:** PEOPLE factual, IAM capacidade, Dispatcher elegibilidade/contexto; nenhum vínculo/conceito concede permission; fonte autoritativa de contextos selecionáveis ainda pendente.
- **D-029/D-026:** requisitos aprovados como conceito, implementação pendente até schema/enforcement/testes.

## 2. Matriz de rastreabilidade

| Tema | Documentos afetados | Mudança | Teste | Status |
| --- | --- | --- | --- | --- |
| D-029 | v0.3, schema, RLS, checklist | Desdobrar requisitos/enforcement | Append-only, ator, retenção, atomicidade | Pendente |
| D-026 | v0.3, schema, audit | Campos de decisão/outcome/origem | Allow/deny, não executado, falha, origem forjada | Pendente |
| R07 | v0.3, schema | Constraints compostas | Cross-tenant/org/unit negativo | Pendente |
| R09/R12 | v0.3, schema, IAM/people | Lifecycle, cascatas, sobreposição | Reativação/revogação/archive | Pendente |
| R10 | v0.3, RLS_POLICY_DESIGN | Pseudocódigo, helpers/grants | Recursão, acesso indireto | Pendente |
| R03/R04/R25/R28 | RBAC_MODEL, PERMISSION_MATRIX, v0.3 | Separar técnico/IAM, codes, matriz | Catálogo/matrix, seed negativo | Pendente |
| Schema | SCHEMA_CONTRACTS | Global→platform, rules/overrides→future, scope checks | Comparação schema↔contrato | Pendente |

## 3. Documentos reconciliados

- `SCHEMA_CONTRACTS`: escopos platform/tenant/organization/unit; rules/overrides marcados como fora da v1; FKs de app_users/assignments com restritividade/review; auditoria com decisão/outcome/origem/correlation; pendências de platform_owners, context, dispatcher routes/policies e audit types registradas.
- `RBAC_MODEL`: permissão `domain.resource.action`; escopos sem `global`; rules/overrides fora da v1; `anon`/service_role como técnicos; ROOT via `core.platform_owners`; testes condicionais.
- `PERMISSION_MATRIX`: papéis propostos, separação técnica/IAM, códigos com ponto, observações de escopo/predicado e aprovação de admin/super_admin.
- `RLS_POLICY_DESIGN`: exemplo marcado como pseudocódigo; contrato de helpers pendente; testes e grants a validar.
- Contratos de domínio e checklist: referências cruzadas e pendências R01–R12/D-001–D-029.

## 4. Pendências para aprovação

- Aprovar cardinalidade, contas suportadas e lifecycle de identidade.
- Aprovar tabela verdade de escopos e representação de platform/ROOT.
- Definir catálogo/ownership/delegação de roles e formato de permission.
- Confirmar regras/overrides fora da v1.
- Definir fonte autoritativa de contextos e nível de contexto por operação.
- Definir auditoria, origem, ator histórico, atomicidade e retenção.
- Fechar R07/R09/R10/R12 no desenho e testes.
- Reconciliar todos os documentos de apoio e concluir revisão independente.

## 5. Fora de escopo

Migrations, seeds, schema remoto, ativação de Auth/Proxy, implementação de RBAC/Dispatcher/RLS, roles/permissões fictícias, páginas comerciais e alterações remotas.

**Regra:** esta candidata não autoriza DDL nem implementação. A aprovação explícita do responsável é necessária para avançar ao contrato físico e, depois, migrations locais/testados.
