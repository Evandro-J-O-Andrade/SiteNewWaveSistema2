# Manifesto de Migrations e Comparação entre Cópia

**Status:** modelo documental. Não é migration, não autoriza aplicação e não substitui o histórico real do Supabase.
**Objetivo:** registrar cada migration e comparar as duas cópias sem escolher apenas pela numeração.

## 1. Registro por migration

| Campo | Descrição |
| --- | --- |
| ID | Identificador/ordem oficial |
| Arquivo | Caminho e nome |
| SHA-256 | Hash do conteúdo SQL |
| Dependências | Migrations/objetos de que depende |
| Objetos | Tabelas, colunas, constraints, índices, funções, triggers, policies e grants criados/alterados |
| RLS | Policies habilitadas/aplicadas e dependências |
| Functions/triggers | Nome, schema, propósito e dependências |
| Testes | Testes SQL/integração/segurança relacionados |
| Situação local | Rastreada, local, ignorada ou ausente |
| Situação remota | Aplicada, não aplicada, desconhecida ou a auditar |
| Conflito | Mesmo ID com conteúdo diferente, duplicidade ou dependência |
| Decisão | Canônica, corretiva, reconciliada, descartada com justificativa ou pendente |
| Responsável/data | Quem registrou e quando |

## 2. Regras de comparação

- Migration igual nos dois locais: manter uma versão canônica e registrar o hash.
- Mesmo ID, conteúdo diferente: comparar SQL, dependências, hashes, objetos aplicados e histórico; não escolher só pela numeração.
- Migration aplicada remotamente: não reescrever; criar correção posterior, com análise de histórico.
- Migration somente local: avaliar se é desenvolvimento descartável, divergência ou trabalho a recuperar; reconciliar antes de qualquer sequência oficial.
- Testes diferentes: preservar cenários úteis e consolidar sem apagar cobertura.
- Correção P0 em apenas uma versão: recuperar, validar e incorporar como correção/versão canônica.
- Mesmo conteúdo com hash diferente por newline/codec: verificar normalização antes de declarar divergência.
- Não reescrever migration aplicada; não criar ID duplicado; não misturar sequências.

## 3. Processo

1. Inventariar as duas cópias, incluindo untracked, stashes e worktrees relevantes.
2. Registrar hashes e estados local/remoto.
3. Comparar por ID, conteúdo, dependências e objetos.
4. Identificar duplicidades, conflitos e correções P0.
5. Resolver com preservação de histórico e decisão explícita.
6. Consolidar uma única sequência oficial na `main`.
7. Aplicar do zero em PostgreSQL local e executar testes.
8. Auditar o Supabase remoto somente leitura.
9. Preparar implantação somente com autorização explícita.

## 4. Regras e bloqueios

- Não reescrever migration aplicada.
- Não criar ID duplicado nem segunda sequência oficial.
- Não commitar/push/alterar remoto sem autorização.
- Não incluir `.env`, senhas, tokens ou secrets.
- Sem backup/rollback definido, não aplicar migration crítica.
- Sem revisão de RLS/grants/testes, não liberar aplicação.
- Estado remoto desconhecido não será presumido como vazio ou aplicado.

## 5. Relação com outros artefatos

- `TASK_01_AUDITORIA_FUNDACAO.md`: estado inicial da cópia.
- `TASK_02_CONSOLIDACAO_DOCUMENTAL.md`: referências e lacunas documentais.
- `CONTRACTS_V0.3_CANDIDATE.md`: arquitetura/decisões.
- `MIGRATION_FOUNDATION_SPEC.md`: escopo e correções da fundação.
- `MIGRATION_DRAFT_001_CORE_PEOPLE_CMS.sql`: rascunho não oficial.
