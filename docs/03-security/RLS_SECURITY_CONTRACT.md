# Contrato de segurança RLS

- **Versão:** 0.2
- **Status:** proposta consolidada para revisão; não há policies nem migrations criadas neste gate.
- **Escopo:** definir camadas de autorização no servidor e no PostgreSQL, isolamento multi-tenant, prevenção de IDOR e critérios de validação.

**Classificação:** `APROVADA` indica princípio explicitamente definido pelo proprietário; `PROPOSTA` é recomendação ainda não aprovada; `PENDENTE` requer decisão ou evidência; `BLOQUEADORA` impede implementação/migration até resolução. Evidências locais/remotas são rotuladas separadamente e não equivalem a decisões.

## 1. Modelo de defesa em profundidade

```mermaid
flowchart LR
  R[Requisição] --> A[Autenticar identidade no servidor]
  A -->|inválida| N[Negar]
  A -->|válida| C[Resolver app_user e contexto]
  C -->|inválido| N
  C --> P[Autorizar ação + recurso + escopo]
  P -->|negado| N
  P --> G[Executar com grants mínimos e identidade do usuário]
  G --> L[PostgreSQL aplica grants RLS e constraints]
  L -->|fora do escopo| N
  L -->|permitido| U[Gravar auditoria na mesma transação quando exigido]
  U --> CMT[Commit]
  CMT --> O[Retornar somente resultado autorizado]
```

As camadas são complementares:

- Autenticação comprova identidade.
- IAM/servidor avalia ação, recurso e contexto.
- Grants permitem apenas as operações necessárias.
- RLS limita as linhas alcançáveis e valida mudanças.
- Constraints impedem estados relacionais inválidos.
- Auditoria registra eventos; não concede acesso.

## 2. Regras obrigatórias de RLS e grants

1. Habilitar e validar RLS em todas as tabelas acessíveis por roles expostas via API.
2. Não expor schema/tabela por padrão. Configurar grants explícitos para cada role e operação necessária.
3. Sem policy aplicável, o comportamento esperado para roles sujeitas a RLS é negar linhas; grants continuam sendo uma barreira separada.
4. Não usar policy privada permissiva como `USING (true)` para contornar falha da aplicação.
5. Separar leitura pública de conteúdo publicado de dados administrativos, pessoais, comerciais e de auditoria.
6. Para `INSERT`, validar escopo com `WITH CHECK`; para `UPDATE`, validar linha anterior e estado novo; `DELETE` precisa de permissão específica.
7. O identificador recebido do cliente não prova propriedade, tenant, role ou autorização.
8. Políticas permissivas múltiplas podem ampliar acesso; revisar combinação de policies, grants, views, RPCs e joins como uma superfície única.
9. Índices para predicados e relações usados em RLS devem ser avaliados sem relaxar os controles.
10. Não aplicar migrations ou alterações remotas sem autorização explícita.

## 3. Identidade e funções auxiliares

- **Identidade no banco:** `auth.uid()` é função SQL avaliada no contexto da requisição autenticada ao PostgreSQL e obtém o subject/UUID do JWT. Não é o retorno de uma chamada server-side a Supabase Auth.
- Policies devem vincular a identidade do JWT (`auth.uid()`) ao principal interno ativo e verificar seu estado atual no banco.
- Resolver `app_user`, contexto e permission a partir de dados confiáveis no banco; não confiar em `tenant_id`, `role`, `permission` ou contexto enviados pelo cliente.
- Claims JWT adicionais só podem ser usadas se origem, assinatura, ciclo de vida, revogação e sincronização tiverem contrato explícito; não são fonte autônoma para atribuições mutáveis.
- **PROPOSTA:** manter funções auxiliares de autorização num schema privado/não exposto à API (nome ainda pendente, por exemplo `iam_private`); preferir `security invoker`.
- `security definer` só quando necessário para encapsular acesso ou evitar recursão, com proprietário controlado, `search_path` fixo, grants `EXECUTE` mínimos, sem escolha arbitrária de identidade pelo chamador e revisão de SQL dinâmico.
- Funções de autorização não devem expor dados privados nem permitir que o chamador escolha uma identidade arbitrária.
- Evitar recursão de policies; mapear a cadeia de leitura das tabelas IAM/Dispatcher e testá-la.

**PENDENTE:** decidir owner e grants concretos, como consultar o status corrente de `app_user`, se a função opera com identidade do chamador e quais schemas são expostos pelo Supabase API. Não confiar apenas em claims mutáveis/desatualizadas para status, roles ou contexto.

## 4. Chaves e caminhos de acesso

- Requisições de usuário devem preferir cliente Supabase com identidade/sessão desse usuário para que RLS receba o principal correto.
- A chave publishable é pública e nunca substitui RLS, grants ou autorização de aplicação.
- A `service_role` pode ignorar RLS: nunca usar no navegador e não usá-la em operações comuns de usuário.
- Se uma tarefa administrativa de servidor precisar de privilégio elevado, exigir autorização independente, escopo estrito, auditoria, segredo apenas no servidor e justificativa operacional. Não tratar a chave como forma de resolver permissões ausentes.
- Views, funções RPC, tarefas assíncronas, storage e integrações externas devem receber análise de acesso equivalente à tabela direta.

## 5. Prevenção de IDOR e tenant crossing

Em cada leitura ou mutação:

1. Validar identidade e principal no servidor.
2. Derivar o contexto autorizado; se o cliente enviar `context_id`, usá-lo somente como seletor e revalidá-lo.
3. Consultar o recurso por identificador **e** escopo/permission aplicáveis; nunca presumir que UUID é segredo ou autorização.
4. Na mutação, validar tanto o registro atual quanto o novo estado para impedir mover o objeto a outro tenant/organization/unit.
5. Fazer a validação e a gravação de forma atômica quando concorrência puder invalidar o vínculo.
6. Responder sem confirmar detalhes de recursos fora do escopo quando isso puder revelar existência de dados.
7. Aplicar a mesma proteção a exportações, contagens, buscas, arquivos, jobs e operações em lote.

## 6. Matriz de acesso conceitual

| Dados                                           | `anon`                  | Usuário autenticado                                         | Administração                                                               |
| ----------------------------------------------- | ----------------------- | ----------------------------------------------------------- | --------------------------------------------------------------------------- |
| Conteúdo explicitamente publicado               | Leitura mínima aprovada | Leitura pública; demais conforme necessidade                | Gerenciar conforme permission/contexto                                      |
| CORE/PEOPLE/IAM/Dispatcher                      | Negado                  | Somente linhas/ações autorizadas por IAM + RLS              | Escopo explícito; nenhuma role implícita                                    |
| Contatos e dados pessoais                       | Negado                  | Finalidade e permission restritas                           | Acesso mínimo e auditado                                                    |
| Auditoria                                       | Negado                  | Negado por padrão                                           | Leitura restrita; escrita por fluxo confiável; sem alteração/exclusão comum |
| Pedidos, pagamentos e dados comerciais privados | Negado                  | Somente titular/escopo autorizado, conforme contrato futuro | Acesso operacional mínimo e auditado                                        |

Esta matriz é direção arquitetural, não policy existente. CMS, catalog e commerce ficam sujeitos a contratos próprios.

## 7. Auditoria, retenção e falhas

- Auditar concessões/revogações IAM, alterações de contexto, operações críticas e negativas relevantes.
- Registrar principal/ator, contexto, ação, recurso, resultado da decisão de autorização, instante, correlação e origem confiável; evitar tokens, segredos e payloads excessivos.
- A origem da decisão deve ser atribuída por servidor/sistema/integrador autenticado, nunca aceita como verdade a partir de campo enviado pelo cliente.
- Proteger integridade da trilha: escrita controlada e sem update/delete para papéis comuns.
- **PROPOSTA:** impor append-only por grants/revogação explícita de `UPDATE`/`DELETE` para papéis comuns, além de controles no banco; não depender somente de convenção da aplicação.
- **PROPOSTA:** para mutações críticas de IAM/CORE/PEOPLE, gravar a mutação e o evento de auditoria na mesma transação; falha de auditoria aborta a operação.
- **PENDENTE:** definir exceções, retenção e resposta para outras classes de operação. Não capturar erro de auditoria e devolver sucesso para mutação que exige trilha.
- Falha de autenticação, contexto, autorização, policy ou função auxiliar deve resultar em negação, não em fallback permissivo.

## 8. Lotes e concorrência

- **PROPOSTA:** lote crítico IAM/CORE/PEOPLE é `all-or-nothing`, com autorização individual de cada registro dentro da transação.
- A leitura/autorização de cada ID não substitui verificação de escopo para todos os registros; qualquer registro fora do escopo aborta o lote crítico.
- Lotes comerciais podem ter resultado parcial somente se o contrato do domínio definir o comportamento, a resposta por item e a auditoria.
- **PENDENTE:** limites de tamanho, isolamento transacional e estratégia de lock/revalidação para operações concorrentes.

## 9. Testes obrigatórios antes de liberar dados

- `anon` não lê dados privados.
- Usuário autenticado sem app user ativo não acessa áreas protegidas.
- Usuário sem permission ou sem vínculo ao contexto é negado.
- Tenant A não lê nem modifica registro de tenant B, inclusive conhecendo o ID.
- Update não move linha para outro tenant/escopo; insert com escopo forjado falha.
- Leitura permitida não implica escrita, publicação, exclusão ou exportação.
- Contexto expirado/revogado e atribuição revogada negam.
- Nenhum caminho por view, join, RPC, Storage, export ou lote contorna o isolamento.
- Funções `security definer` têm teste de grants, owner, `search_path` e identidade do chamador.
- Queries críticas mantêm plano aceitável sem relaxar policy.

## 10. Evidência remota pendente

Não houve consulta ao Supabase remoto neste gate. A documentação registra evidências conflitantes: o relatório anterior de GATE 0 menciona a função `public.rls_auto_enable()` e o event trigger `ensure_rls`, além de observação do advisor sobre execução por `anon`/`authenticated`; `DATABASE_OVERVIEW.md` informa que o acesso atual precisa ser reconfirmado.

Tratar esses objetos e privilégios como **não verificados neste gate**. Antes de qualquer migration, repetir a auditoria autorizada de schemas, grants, policies, funções, event triggers, Auth e histórico de migrations. Não remover nem alterar os objetos sem compreender sua função e obter autorização.

## 11. Registro de decisões e bloqueios v0.2

### APROVADA

- RLS e grants são controle efetivo no PostgreSQL, independente de UI.
- `service_role` não é solução genérica de autorização e não pode ser usado no cliente.
- Falha de identidade, contexto, autorização ou policy nega; ID não é autorização.

### PROPOSTA

- Funções de autorização ficam em schema privado/não exposto; `security definer` é exceção, com owner e `search_path` fixos e `EXECUTE` mínimo.
- Status atual do principal é verificado no banco, não somente em claims JWT.
- Auditoria de mutações críticas é append-only para app users e transacional com a mutação; falha da auditoria aborta a operação crítica.
- Eventos de auditoria devem ser protegidos contra alteração por papéis comuns e registrar decisão, ator, contexto, ação, recurso, resultado e origem confiável.
- Lotes críticos IAM/CORE/PEOPLE são atômicos e autorizam cada item; lote comercial define sua própria semântica.

### PENDENTE

- Nome/exposição do schema privado, owners, grants, estratégia anti-recursão, isolamento transacional e comportamento das funções.
- Schemas/tabelas expostos à API; políticas para views, RPCs, Storage, jobs e integrações.
- Retenção de auditoria, origem confiável, correlação e exceções transacionais.
- Testes locais de policy/IDOR antes de liberar dados.

### BLOQUEADORA

- Reauditar o Supabase remoto antes de migrations; o estado atual de schemas, policies, grants, funções e triggers não foi confirmado neste gate.
- `SCHEMA_CONTRACTS.md`, `RBAC_MODEL.md` e `RLS_POLICY_DESIGN.md` ainda contêm rules/overrides e roles como `super_admin`/`admin` cuja relação com a proposta v0.2 não está consolidada. Não traduzir esses rascunhos em migrations até reconciliar a semântica.
- `audit.events` no rascunho registra `outcome` como `success/failure`, mas ainda não define campos/semântica para decisão `allowed/denied`, motivo categorizado ou origem confiável. Reconciliar o contrato de eventos antes de declarar cobertura de auditoria de decisões.
- Resolver a evidência conflitante documentada sobre `public.rls_auto_enable()`/`ensure_rls`; não alterar nem presumir segurança desses objetos.

## 12. Referências

- [Contrato de autenticação](./AUTHENTICATION_CONTRACT.md)
- [Contrato de IAM/RBAC](./IAM_RBAC_CONTRACT.md)
- [Contrato do Dispatcher](../01-architecture/DISPATCHER_CONTRACT.md)
- [Contrato PEOPLE e CORE](../01-architecture/PEOPLE_CORE_CONTRACT.md)
- [Desenho RLS existente](./RLS_POLICY_DESIGN.md)
- [Política de migrations](../02-database/MIGRATION_POLICY.md)
