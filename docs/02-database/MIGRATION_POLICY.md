# MIGRATION_POLICY.md

## 1. Princípio

Migrations são o meio versionado e auditável de alterar o esquema. O banco remoto é alvo operacional, não arquivo de edição manual. Nenhuma migration remota sem autorização explícita do responsável.

## 2. Nomes e ordem

- Formato: `000001_descriptive_name.sql`, `000002_...`, sequencial.
- Uma migration = uma mudança coherente/uma preocupação.
- Não reordenar migrations aplicadas.
- Não editar migration já aplicada em ambiente compartilhado; criar nova correção.
- Separar DDL, data/backfill e functions/triggers quando ajudar a revisar/rodar.
- Nomear objetivo, domínio e risco de forma legível.

## 3. Antes de escrever

- Confirmar estado atual do banco (somente leitura) com acesso autenticado.
- Verificar migrations aplicadas e objects existentes.
- Identificar dependências, locks, tabelas grandes, índices/constraints.
- Definir impacto, rollback/mitigação e critérios de validação.
- Prever testes de RLS/RBAC/integridade/performance.
- Não presumir banco vazio.

## 4. Regras de escrita

- Usar transação quando adequada; ser consciente de transações longas/locks.
- `CREATE TABLE`/`INDEX`/`CONSTRAINT` com nomes explícitos e idempotência onde fizer sentido.
- Foreign keys com `on delete` explícito.
- `NOT NULL` com default para colunas novas em tabelas grandes, conforme versão/estratégia.
- Índices de suporte a RLS/filter/join/order; considerar `CONCURRENTLY` fora de transação quando aplicável.
- Não usar `DROP`/`TRUNCATE`/reset sem autorização específica e plano.
- Não alterar dados de produção por conveniência.
- Funções/triggers: `search_path` explícito, privilégios revisados, sem exposição desnecessária.
- `security definer` só quando necessário e documentado.
- RLS: habilitar e criar policies coerentes; não liberar acesso amplo para a aplicação funcionar.
- Grants explícitos; não conceder mais do que necessário.

## 5. Depois de escrever

- Rodar local: prepare/reset/push para ambiente de desenvolvimento autorizado.
- Validar migração, constraints, índices, RLS, grants e funções.
- Rodar testes de integração/RLS/RBAC/isolamento.
- Gerar/atualizar tipos TypeScript, se aplicável.
- Revisar plano de aplicação remoto, backup/rollback e janela.
- Registrar evidências e resultado em `docs/07-reports/`.

## 6. Aplicação remota

- Somente com autorização explícita.
- Preferir ambiente de staging/produção identificado.
- Backup/snapshot quando aplicável.
- Executar durante janela/observação quando crítico.
- Monitorar erros, locks, performance e logs.
- Ter plano de rollback/correção.
- Não executar múltiplas migrations destrutivas sem revisão combinada.

## 7. Seeds e dados

- Seeds de desenvolvimento podem usar dados fictícios claramente marcados.
- Não usar dados comerciais reais/fictícios para mascarar falhas.
- Migrações de dados devem ter origem, lógica, validação e rollback.
- Dados do legado não entram como reais sem auditoria/origem.
- Campos sensíveis: minimização, anonimização quando possível, acesso restrito.

## 8. Testes

- Teste de migration em ambiente limpo e já migrado.
- Teste de rollback/mitigação quando aplicável.
- Testes RLS/RBAC/isolamento/IDOR.
- Teste de performance para índices/constraints relevantes.
- Não modificar testes para fazer pipeline passar.

## 9. Bloqueios

- Sem acesso administrativo: registrar e aguardar conexão adequada.
- Sem autorização remota: preparar e apresentar plano.
- Sem backup/rollback definido: não aplicar mudança crítica.
- Sem revisão de RLS/grants: não liberar app.