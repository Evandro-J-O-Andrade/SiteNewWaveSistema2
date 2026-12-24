# Contrato do Dispatcher

- **Versão:** 0.2
- **Status:** proposta consolidada para revisão; não há implementação nem schema confirmado.
- **Escopo:** resolver, para cada operação, o contexto organizacional em que o principal pode atuar e as permissões efetivas aplicáveis.

**Classificação:** `APROVADA` indica princípio explicitamente definido pelo proprietário; `PROPOSTA` é recomendação ainda não aprovada; `PENDENTE` requer decisão ou evidência; `BLOQUEADORA` impede implementação/migration até resolução. Evidências locais/remotas são rotuladas separadamente e não equivalem a decisões.

## 1. Responsabilidade e limites

O Dispatcher resolve e valida o contexto aplicável; IAM avalia a autorização. A decisão final é a interseção de:

- identidade Auth validada;
- principal ativo de IAM;
- contextos disponíveis e vigentes;
- atribuições de role e escopo;
- permission exigida pela operação;
- escopo real do recurso.

O Dispatcher:

- não autentica credenciais;
- não cria vínculos nem concede roles ou permissions;
- não confia em contexto declarado pelo navegador;
- não transforma seleção de contexto em concessão de permissão;
- não substitui IAM, verificação por operação no servidor ou RLS.

**APROVADA:** selecionar/resolver um contexto não concede privilégio. Dispatcher é resolvedor/validador de contexto, não mecanismo de concessão.

## 2. Modelo de contexto

Contexto candidato:

```text
context = (tenant_id, organization_id?, unit_id?)
```

Esse é o contexto organizacional; ele deve existir, estar ativo e respeitar as relações CORE: organização pertence ao tenant e unidade pertence à organização. O contexto pode omitir organização/unidade apenas quando o contrato de uma operação permitir explicitamente esse nível. `platform` não é um contexto organizacional e não deve ser representado por `tenant_id` vazio, `global` ou contexto sintético.

### Distinções

- `people.organization_links` descreve vínculo factual de uma pessoa com uma organização/unidade.
- `dispatcher.user_contexts` é a **proposta** de representar contextos que um principal de aplicação pode selecionar; isso não concede ações.
- Assignment de role em IAM descreve quais ações o principal pode executar e em qual escopo; o nome físico da tabela permanece pendente.
- `effective permissions` são resultado derivado; não são uma propriedade que o cliente pode persistir e declarar.

**APROVADA:** vínculo em PEOPLE não concede role, context membership nem permission automaticamente. Se um vínculo factual for requisito de elegibilidade para certo contexto, essa regra deverá ser aprovada por domínio; não presumir que todo `organization_link` autoriza seleção.

## 3. Fluxo de resolução

```mermaid
flowchart TD
  A[Requisição com identidade Auth] --> B{Identidade validada no servidor?}
  B -- Não --> X[Negar]
  B -- Sim --> C{app_user ativo e mapeado?}
  C -- Não --> X
  C -- Sim --> D[Receber context_id como seletor não confiável]
  D --> E{Operação exige contexto organizacional?}
  E -- Não --> I[Resolver IAM no escopo explicitamente permitido]
  E -- Sim --> F{Contexto existe, ativo e hierarquicamente válido?}
  F -- Não --> X
  F -- Sim --> G{Principal pode selecionar esse contexto?}
  G -- Não --> X
  G -- Sim --> H[IAM avalia assignment + permission + recurso]
  I --> H
  H --> J{Permission efetiva para ação e escopo?}
  J -- Não --> X
  J -- Sim --> K[Executar operação com escopo derivado]
  K --> L{RLS e grants permitem a linha/operação?}
  L -- Não --> X
  L -- Sim --> M[Concluir e registrar auditoria aplicável]
```

Dispatcher responde somente se o contexto existe, é estruturalmente válido e está disponível ao principal conforme a fonte de vínculo aprovada. IAM responde se a ação é permitida. Cada verificação deve usar estado atual ou cache com invalidação definida; nenhum passo aceita como autoridade permission ou tenant enviados pelo cliente.

## 4. Contrato de seleção de contexto

1. A UI pode listar contextos cuja disponibilidade/seleção foi validada para o principal; essa lista não afirma que qualquer ação esteja autorizada.
2. Uma requisição pode enviar somente o identificador do contexto desejado como preferência.
3. O servidor/banco revalida o contexto e os vínculos a cada operação protegida.
4. Operações sem escopo organizacional só podem ocorrer sob um escopo explicitamente permitido (por exemplo, uma permission de plataforma aprovada); não tratar contexto ausente como `platform` ou `global`.
5. Contexto ausente em operação que exige organização deve negar; não escolher o primeiro vínculo arbitrariamente.
6. Contexto revogado, expirado, suspenso ou inconsistente nega a operação.
7. Trocar contexto não altera roles, atribuições ou claims de autoridade.
8. Cookie ou estado de UI pode guardar uma preferência não autoritativa; `localStorage` não é fonte de verdade de identidade, tenant, sessão ou permissões.
9. Uma resposta de um contexto não pode ser reutilizada para outro tenant/unidade por cache sem isolamento explícito da chave.

## 5. Autorização por operação e RLS

- O servidor deriva o escopo do recurso do banco e compara com o contexto validado.
- A consulta ou mutação deve carregar filtros de tenant/organização/unidade compatíveis; buscar por ID isolado não basta.
- A RLS deve repetir as invariantes de vínculo/contexto aplicáveis para que uma falha de aplicação não exponha linhas.
- A permissão IAM responde se a ação é permitida; RLS limita quais linhas e operações a identidade pode alcançar.
- Se a política usar uma função auxiliar de resolução, ela deve evitar recursão de RLS, ter grants mínimos e semântica de falha fechada.
- Operações em lote devem validar cada registro, não apenas o primeiro ID ou o contexto selecionado.

## 6. Concorrência, validade e cache

- `valid_from`, `valid_to`, status e revogação devem ser avaliados conforme uma fonte temporal consistente.
- Mudanças de contexto/roles não podem deixar permissões obsoletas efetivas além do limite aprovado.
- A primeira versão não deve cachear decisões de autorização como autoridade.
- Se houver cache futuro, definir invalidação para revogação, status de usuário/contexto, permission catalog e alteração de escopo; incluir principal e contexto na chave.
- Mutação sensível deve revalidar imediatamente antes de gravar, idealmente dentro da mesma transação que protege a invariável.
- **PROPOSTA:** mutações críticas de IAM, CORE e PEOPLE em lote são `all-or-nothing`, com autorização individual de cada item; lote comercial pode usar resultado parcial somente quando seu contrato de domínio o definir.

## 7. Auditoria

Registrar quando aplicável:

- principal autenticado e `app_user`;
- contexto resolvido;
- ação/permission solicitada;
- tipo e identificador do recurso;
- resultado permitido/negado e motivo categorizado;
- timestamp e identificador de correlação;
- origem mínima necessária para investigação.

Não registrar cookies, tokens, credenciais ou payload pessoal sem finalidade aprovada. A auditoria não concede acesso.

## 8. Casos mínimos de teste

- Contexto válido de tenant A não acessa tenant B.
- Vínculo ativo sem role não autoriza ação.
- Para operação que exige contexto organizacional, role válida sem elegibilidade ao contexto não autoriza ação.
- Operação `platform` não herda contexto/role de tenant; exige assignment e permission de plataforma aprovadas separadamente.
- Contexto expirado, inativo ou revogado nega.
- Contexto enviado pelo cliente não substitui contexto efetivamente ligado ao recurso.
- Unidade válida não amplia acesso para outra unidade.
- Mudança de tenant no payload/update é negada.
- Cache ou preferência de contexto não sobrevive como concessão após revogação.
- A operação em lote nega individualmente cada recurso fora do escopo.

## 9. Registro de decisões e bloqueios v0.2

### APROVADA

- Dispatcher não concede role nem permission; seleção de contexto nunca amplia privilégios.
- Vínculo factual em PEOPLE e seleção de contexto são conceitos distintos de IAM assignment.
- Cada operação protegida revalida o contexto pertinente, o recurso e a autorização; ID fornecido pelo cliente é apenas seletor.

### PROPOSTA

- `dispatcher.user_contexts` representa disponibilidade/seleção de contexto, separada de assignments de role em IAM.
- Dispatcher valida contexto e elegibilidade; IAM calcula permission efetiva para a operação.
- Operações críticas IAM/CORE/PEOPLE em lote usam transação atômica e resultado all-or-nothing, autorizando cada item.
- Contexto só é exigido quando o recurso/operação tem escopo organizacional; ausência não significa plataforma/global.

### PENDENTE

- Fonte autoritativa e lifecycle de context membership e sua relação com `people.organization_links`.
- Se toda operation contextual precisa de `user_contexts`, assignment IAM, ambos, ou regra específica do domínio.
- Cardinalidade de contexts, contexts sem organization/unit, seleção explícita ou derivação por operação.
- Consistência transacional, resolução sob concorrência, política de cache e requisitos de auditoria.

### BLOQUEADORA

- `SCHEMA_CONTRACTS.md` exige `organization_id` em `dispatcher.contexts`, permite `unit_id` nulo e ainda usa `scope_type='global'` em IAM. Confirmar se essa estrutura suporta os casos necessários sem inferir plataforma e reconciliar antes de migrations.
- O estado remoto de contexts, relações organizacionais, policies e constraints não foi confirmado neste gate.

## 10. Referências

- [Contrato de autenticação](../03-security/AUTHENTICATION_CONTRACT.md)
- [Contrato de IAM/RBAC](../03-security/IAM_RBAC_CONTRACT.md)
- [Contrato PEOPLE e CORE](./PEOPLE_CORE_CONTRACT.md)
- [Contrato de segurança RLS](../03-security/RLS_SECURITY_CONTRACT.md)
