# Contrato de autenticação

- **Versão:** 0.2
- **Status:** proposta consolidada para revisão; não aprovada para implementação nem produção.
- **Escopo:** estabelecer como uma identidade autenticada será comprovada, sem confundir autenticação com autorização ou contexto.

**Classificação:** `APROVADA` indica princípio explicitamente definido pelo proprietário; `PROPOSTA` é recomendação ainda não aprovada; `PENDENTE` requer decisão ou evidência; `BLOQUEADORA` impede implementação/migration até resolução. Evidências locais/remotas são rotuladas separadamente e não equivalem a decisões.

## 1. Evidência atual

**EVIDÊNCIA LOCAL CONFIRMADA:** esta auditoria foi local e somente de leitura. Nenhum segredo de ambiente foi aberto.

- `src/lib/supabase/client.ts` cria um cliente Supabase para o navegador. Não chama Auth por conta própria.
- `src/lib/supabase/server.ts` cria um cliente server-side com cookies. Não chama Auth por conta própria.
- `src/lib/supabase/middleware.ts` contém `updateSession()`, que chama `supabase.auth.getUser()` e atualiza cookies.
- `src/lib/supabase/proxy.pending.ts` exporta um handler chamado `proxy`, mas seu caminho/nome não é o entrypoint convencional do Next.js.
- `src/proxy.ts` não existe no workspace inspecionado. Assim, o handler pendente não é invocado automaticamente pelo Next.js.
- A busca em `src/` e `tests/` encontrou `supabase.auth.getUser()` somente no helper acima. A página atual é pública e não consulta Supabase nem oferece operações administrativas.
- **EVIDÊNCIA REMOTA NÃO CONFIRMADA:** Auth, usuários, policies e funções não foram consultados neste gate. A documentação existente contém evidências divergentes; não se presume estado remoto.

Se outro workspace apresentar `src/proxy.ts`, reconciliar a diferença com o estado Git antes de ativá-lo. Este contrato não autoriza criar, restaurar, remover ou modificar entrypoints.

## 2. Responsabilidades

| Conceito                   | Responsabilidade                                                   | Fonte de autoridade proposta            |
| -------------------------- | ------------------------------------------------------------------ | --------------------------------------- |
| Identidade de autenticação | Provar que a sessão pertence a um usuário autenticado              | Supabase Auth                           |
| Usuário da aplicação       | Representar o principal interno associado à identidade autenticada | `iam.app_users`                         |
| Pessoa                     | Representar a pessoa natural, exista ou não uma conta              | `people.people`                         |
| Autorização                | Decidir se o principal pode executar uma ação sobre um recurso     | IAM no servidor, reforçado por RLS      |
| Contexto                   | Determinar em qual tenant/organização/unidade a operação ocorre    | Dispatcher validado pelo servidor/banco |

Uma sessão autenticada não concede automaticamente acesso a dados, papéis, tenants ou operações.

## 3. Fluxo proposto

```mermaid
sequenceDiagram
  participant B as Navegador
  participant P as Next.js Proxy (opcional)
  participant S as Operação server-side
  participant A as Supabase Auth
  participant D as PostgreSQL com RLS
  participant I as IAM / Dispatcher

  alt Proxy configurado
    B->>P: Requisição de entrada
    opt Atualização de sessão habilitada e revisada
      P->>A: Validar/atualizar sessão
      A-->>P: Resultado de validação e cookies atualizados
    end
    P-->>S: Encaminhar requisição; não autoriza a operação
  else Sem Proxy
    B->>S: Requisição de entrada
  end
  S->>A: Validar identidade da operação protegida
  A-->>S: Objeto de usuário Auth (inclui id) ou sessão inválida
  S->>D: Requisição ao banco com JWT do usuário
  D->>D: auth.uid() lê o subject no contexto SQL
  D->>I: Resolver app_user, escopo/contexto e permission
  I-->>D: Decisão conforme dados vigentes
  D->>D: Grants + RLS limitam operação e linhas
  D-->>S: Resultado permitido ou negado
  S-->>B: Resposta sem dados fora do escopo
```

O diagrama não implica que a operação server-side chame o Proxy. O Proxy é uma camada opcional de entrada e atualização de sessão. Ele não decide autorização.

### Distinção técnica obrigatória

- **Validação server-side:** uma chamada Supabase Auth, como `supabase.auth.getUser()`, valida a sessão com Auth e retorna um objeto de usuário (incluindo o `id`), ou falha. Isso não retorna o resultado de `auth.uid()`.
- **Identidade no PostgreSQL:** `auth.uid()` é função SQL avaliada no contexto da requisição autenticada ao banco; ela deriva o subject/UUID do JWT presente nessa requisição.
- **Resolução interna:** `auth.users.id`/`auth.uid()` deve ser associado a `iam.app_users` por relação persistida e validada. A chamada Auth não prova que o `app_user` está ativo nem que a operação é permitida.
- **Autorização:** IAM avalia ação, recurso, escopo e contexto; RLS/grants impõem limites no banco.

## 4. Regras para sessões e rotas

1. Tratar como autenticado somente um principal cuja identidade tenha sido validada no servidor para a operação protegida.
2. Não usar dados de sessão lidos somente no cliente como prova suficiente para autorizar uma leitura ou mutação.
3. O navegador pode iniciar login/logout e apresentar estado de sessão; a UI não decide acesso.
4. Não executar verificação de Auth indiscriminadamente em todas as rotas públicas sem necessidade operacional. Rotas públicas devem continuar públicas.
5. Se o Proxy for adotado, restringir seu matcher às rotas que necessitem de atualização de sessão, sem substituir verificações por operação.
6. Cookies de sessão devem ser atualizados corretamente na requisição/resposta. Erros inesperados não podem virar sucesso silencioso; limitações conhecidas de Server Components devem ser tratadas explicitamente.
7. Login, recuperação, logout, callbacks de provedor, MFA e revogação devem ser definidos antes de expor fluxos de conta.
8. Não colocar tokens, credenciais ou a chave `service_role` no navegador. A chave publishable não é identidade nem autorização.

## 5. Rotas e operações no estado atual

| Superfície inspecionada         | Estado observado                                                 | Regra futura                                                                                                         |
| ------------------------------- | ---------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| Página `/`                      | Página institucional provisória e pública; sem consulta Supabase | Acesso anônimo permitido                                                                                             |
| Rotas administrativas           | Não encontradas na aplicação atual                               | Não existem para proteger ainda; cada nova operação deve declarar autenticação, permissão, contexto e RLS requeridos |
| APIs/actions de negócio         | Não encontradas em `src/`                                        | Não criar endpoints de mutação sem contrato de autorização                                                           |
| Cliente Supabase browser/server | Helpers disponíveis, sem uso encontrado na página atual          | Usar somente no lado apropriado e sem tratar o cliente como autoridade                                               |
| Helper `updateSession()`        | Preservado em arquivo pendente                                   | Não ativar antes de revisar sessão, matcher e tratamento de erros                                                    |

## 6. Identidades e ciclo de vida

- Supabase Auth é a autoridade de credenciais e da identidade de autenticação (`auth.users.id`).
- O identificador Auth deve ser mapeado a um principal interno de IAM; não usar e-mail como chave primária ou vínculo estável.
- O principal humano deve apontar para uma pessoa de `people`; criar uma pessoa não deve criar conta.
- Desativar/revogar o principal de aplicação deve bloquear operações, mesmo se a sessão Auth ainda existir.
- Remoção, fusão de identidades, contas com múltiplos provedores e contas de serviço exigem política explícita.
- Não copiar senha, token ou credencial para `people` ou schemas de aplicação.

## 7. Registro de decisões v0.2

### APROVADA

- Autenticação, autorização e resolução de contexto são responsabilidades distintas.
- Proxy não é mecanismo de autorização e sua presença não substitui verificação junto à operação e ao banco.
- Rotas públicas não devem exigir sessão sem requisito concreto.

### PROPOSTA

- Validar a identidade no servidor para cada operação protegida usando o fluxo oficial Supabase SSR; não confiar apenas em estado do browser.
- Usar Proxy, se aprovado, somente para atualização/encaminhamento de sessão com matcher revisado, nunca como barreira única.
- Manter a distinção `Auth getUser() -> usuário Auth` e `PostgreSQL auth.uid() -> subject no contexto SQL`.

### PENDENTE

- Provedores, login, recuperação, MFA/step-up, duração, refresh e revogação de sessão.
- Mapeamento/cardinalidade entre `auth.users`, `iam.app_users` e `people.people`, inclusive fusão de contas.
- Quais rotas públicas podem ler dados anônimos e quais operações protegidas serão criadas.
- Tratamento de gravação de cookies em Server Components e comportamento de erro do helper.

### BLOQUEADORA

- Reconciliar a ausência local de `src/proxy.ts` com qualquer branch/workspace que o contenha antes de ativar o handler.
- Reconfirmar o estado remoto de Auth e as configurações associadas antes de definir integração executável.

## 8. Referências

- [Contrato de IAM/RBAC](./IAM_RBAC_CONTRACT.md)
- [Contrato PEOPLE e CORE](../01-architecture/PEOPLE_CORE_CONTRACT.md)
- [Contrato do Dispatcher](../01-architecture/DISPATCHER_CONTRACT.md)
- [Contrato de segurança RLS](./RLS_SECURITY_CONTRACT.md)
- [Visão geral do banco](../02-database/DATABASE_OVERVIEW.md)
