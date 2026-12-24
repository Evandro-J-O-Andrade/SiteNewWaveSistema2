# CORE_PEOPLE_IAM.md

## 1. Objetivo

Definir o modelo conceitual de `core`, `people`, `iam`, `dispatcher` e `audit` antes de criar tabelas. O modelo deve ser extensível, sem complexidade desnecessária e sem confundir conceitos diferentes.

## 2. core

Entidades e responsabilidades:

- **Tenant:** isolamento organizacional/principal. Em single-tenant inicial, pode haver um registro ativo; não criar tenant fictício automático.
- **Organization:** unidade de negócio dentro do tenant. Pode ser única.
- **Unit:** unidade operacional dentro da organização. Pode não existir ou ser única.
- **Configuration:** settings por tenant/organização, com chave/valores estruturados.
- **Domain:** domínios/vinculos de publicação, quando necessário.
- **Contexto organizacional:** combinação tenant + organização + unidade usada para escopar operações.

Regras:

- Não confundir tenant, organização, unidade e usuário.
- Não presumir múltiplas unidades.
- Relacionamentos devem impedir associações cruzadas.
- Status/ciclo de vida explícito.
- IDs estáveis; sem chave de negócio como PK.

## 3. people

Separar conceitos:

- **Person:** pessoa natural, independentemente de conta.
- **Profile:** apresentação/preferências da pessoa na aplicação.
- **Auth identity:** credencial/usuário do Supabase Auth.
- **App user:** vínculo entre auth identity e pessoa, com status.
- **Contact:** e-mail/telefone/other contacts, com tipo e primariedade.
- **Address:** endereço, quando necessário.
- **Organization link:** vínculo de pessoa com organização/unidade, com status e validade.

Regras:

- Não usar e-mail como PK.
- Uma pessoa pode existir sem conta de acesso.
- Uma conta autenticada deve mapear para uma pessoa sem duplicar identidade.
- Uma pessoa pode ter múltiplos vínculos/organizações, quando aplicável.
- Não misturar credenciais com dados pessoais.
- Minimizar dados pessoais; documentar finalidade, retenção e acesso.

## 4. iam

Conceitos:

- **Role:** conjunto de permissões/responsabilidade.
- **Permission:** ação granular sobre um recurso (ex.: `cms.pages.update`).
- **Rule:** regra de decisão/restrição, se usada, com condições e prioridade.
- **User role:** atribuição de role a usuário/contexto, com escopo e validade.
- **Scope:** global, tenant, organization ou unit.
- **Assignment:** vínculo explicitamente concedido/revogado.
- **Session/context:** onde a operação ocorre.

Regras:

- Não reduzir autorização a uma coluna `role` simples.
- Múltiplas roles por usuário, quando autorizado.
- Permissões granulares e escopadas.
- Deny explícito deve prevalecer, se o modelo usar regras.
- Autorização no servidor/banco; frontend não confia.
- Auditoria de concessões/revogações.
- Suportar validade temporal, quando necessário.

## 5. dispatcher

O dispatcher resolve o contexto de atuação e as permissões efetivas.

Conceitos:

- **Context:** combinação autorizada de tenant/organização/unidade.
- **User context:** vínculo do usuário a um ou mais contextos, com ativo/validade.
- **Effective permission:** resultado da resolução combinando roles, permissões, regras, escopo e contexto.
- **Context switch:** troca de contexto; não concede privilégio sem atribuição válida.

Regras:

- O frontend pode solicitar o contexto, não declarar permissão.
- Servidor/banco validam contexto e permissão a cada operação sensível.
- Contexto revogado/expirado não autoriza.
- Acesso cruzado entre tenants deve falhar.
- Evitar cache de permissão sem invalidação/observabilidade.

## 6. audit

Registrar eventos relevantes:

- ator, ação, recurso, identificador, tenant/contexto, resultado, data/hora, origem e metadados mínimos.
- Não armazenar senhas, tokens, segredos ou dados sensíveis desnecessários.
- Imutabilidade/retenção definidos; comum não deve alterar a trilha.
- Auditoria não substitui autorização.

## 7. Modelo conceitual

```mermaid
erDiagram
  TENANT ||--o{ ORGANIZATION : possui
  ORGANIZATION ||--o{ UNIT : contém
  TENANT ||--o{ CONFIG : tem

  PERSON ||--o| PROFILE : tem
  PERSON ||--o{ CONTACT : possui
  PERSON ||--o{ ADDRESS : possui
  PERSON ||--o{ ORG_LINK : vincula

  AUTH_USER ||--o| APP_USER : mapa
  PERSON ||--o| APP_USER : pessoa
  APP_USER ||--o{ USER_ROLE : recebe
  ROLE ||--o{ ROLE_PERMISSION : tem
  PERMISSION ||--o{ ROLE_PERMISSION : concedida
  ROLE ||--o{ USER_ROLE : atribui

  APP_USER ||--o{ USER_CONTEXT : usa
  CONTEXT }o--|| TENANT : pertence
  CONTEXT }o--o| ORGANIZATION : opcional
  CONTEXT }o--o| UNIT : opcional

  APP_USER ||--o{ AUDIT_EVENT : gera
  CONTEXT ||--o{ AUDIT_EVENT : contexto
```

## 8. Invariantes

1. Todo registro pertence a um contexto/tenant quando exigido.
2. Usuário de aplicação tem pessoa e identity válidas, quando aplicável.
3. Role/permissão sem escopo válido não é concedida.
4. Contexto deve estar ativo e dentro do vínculo do usuário.
5. Operação sensível registra auditoria.
6. Não existe dado fictício usado como real.
7. Não existe confiança em dados enviados pelo cliente para autorização.