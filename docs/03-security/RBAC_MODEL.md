# RBAC_MODEL.md

## 1. Conceitos

- **Autenticação:** quem é o usuário (Supabase Auth).
- **Autorização:** o que o usuário pode fazer (papéis/permissões/regras/escopo).
- **Contexto:** onde a operação ocorre (tenant/organização/unidade).
- **Permissão:** ação granular sobre um recurso (`domain.resource.action`).
- **Role:** conjunto de permissões/atribuições.
- **Rule:** regra de decisão/restrição, quando necessária.
- **Assignment:** concessão/revogação de role ou exceção, com escopo e validade.

## 2. Modelo

- `iam.app_users`: usuário de aplicação, ligado ao Auth e à pessoa.
- `iam.roles`: papéis nomeados.
- `iam.permissions`: permissões granulares.
- `iam.role_permissions`: permissões concedidas a roles.
- `iam.rules` / `iam.role_rules`: regras de decisão/aplicação.
- `iam.user_roles`: atribuição de role a usuário, com escopo e validade.
- `iam.user_permission_overrides`: exceções explícitas allow/deny.
- `dispatcher.contexts` / `dispatcher.user_contexts`: contexto ativo e vínculos.

## 3. Código de permissão

Formato: `domain.resource.action`, por exemplo:

- `core.tenants.read`
- `people.people.read`
- `iam.roles.manage`
- `cms.pages.publish`
- `catalog.products.update`
- `commerce.orders.refund`

Evitar permissões muito granulares demais ou muito genéricas. Agrupar por domínio e revisar impacto.

## 4. Escopos

- `platform`: administração explícita da plataforma, fora da hierarquia de tenants.
- `tenant`: todo o tenant.
- `organization`: uma organização dentro do tenant.
- `unit`: uma unidade dentro da organização e tenant.

Regras:

- Atribuição sem escopo válido não é concedida.
- `platform` não carrega tenant/organization/unit como escopo operacional comum.
- Escopo mais restrito deve ser explícito; não inferir permissão por proximidade.
- Contexto deve estar ativo e dentro do vínculo do usuário.

## 5. Resolução de permissão

Fluxo conceitual:

1. Autenticar e obter `auth.user_id`.
2. Resolver `app_user` e `person`.
3. Validar o contexto selecionado: existência, status, vigência e vínculo do usuário.
4. Coletar roles ativas no contexto.
5. Coletar permissões das roles e assignments válidas.
6. Aplicar concessões no escopo/contexto autorizado; rules/overrides ficam fora da v1 até decisão.
7. Definir permissões efetivas para a operação.
8. Validar a operação específica (recurso, ação, registro, escopo).
9. Registrar auditoria quando sensível.

> Regra da v1: sem `iam.rules`, `iam.role_rules` ou `user_permission_overrides` até decisão explícita. Se mantidos, definir precedência allow/deny, validade, delegação, auditoria e testes; não presumir deny vence allow.

Regras de resolução:

- Denial explícita deve prevalecer sobre allow, quando o modelo usar regras.
- Regras têm prioridade; definir desempate documentado.
- Permissão herdada de role não se estende a contexto não autorizado.
- Não cachear permissão sem invalidação/observabilidade.
- Falha fechada: dúvida/erro nega acesso.

## 6. Papéis iniciais (proposta)

- `super_admin`: administrar plataforma/tenants, IAM e configurações críticas.
- `admin`: administrar organização/usuários operacionais, conforme escopo.
- `editor`: criar/editar/publicar conteúdo CMS, dentro do permitido.
- `marketing`: conteúdo/SEO/campanhas, conforme escopo.
- `commercial`: catálogo/leads/ pedidos, conforme escopo.
- `support`: consulta/atendimento de pessoas/ pedidos, sem exclusão.

> `anon`, `authenticated` e `service_role` são identidades técnicas do Supabase/PostgreSQL, não roles IAM. ROOT é representado por `core.platform_owners`, não por role.

Papéis devem ser ajustados após uso real. Não criar papel genérico `admin` que tudo faça sem revisão.

## 7. Princípio menor privilégio

- Conceder apenas o necessário para o trabalho.
- Separar administração de conteúdo/comercial.
- Separar permissão de leitura, escrita, publicação e exclusão.
- Exigir aprovação/segunda pessoa para ações sensíveis, quando aplicável.
- Revisar permissões periodicamente e após mudanças de papel.
- Auditoria de concessões/revogações.

## 8. Frontend e servidor

- Frontend pode esconder UI, mas não é controle de acesso.
- Server/serverless/banco validam identidade, contexto e permissão.
- Não aceitar `role`, `tenant_id` ou `permission` do cliente como confiança.
- Supabase Auth/RLS aplicam no banco; aplicação aplica regras de negócio.
- `service_role` só no servidor/administração técnica.

## 9. Testes

- Usuário sem role não acessa.
- Role sem permissão não executa.
- Atribuição escopada não vaza para outro escopo.
> Rules/overrides: fora da v1. Se mantidos, definir precedência; não presumir deny vence allow.
- Contexto expirado/revogado nega.
- Múltiplas roles combinam corretamente, sem duplicação indevida.
- Tentativa de alterar atribuição sem permissão de IAM falha.
- Casos negativos e testes de integração/RLS.