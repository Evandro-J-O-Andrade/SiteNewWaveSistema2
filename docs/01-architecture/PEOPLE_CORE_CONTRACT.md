# Contrato PEOPLE e CORE

- **Versão:** 0.2
- **Status:** proposta consolidada para revisão; não representa schema existente nem autoriza migrations.
- **Escopo:** separar identidade organizacional, pessoa, identidade Auth, principal da aplicação, vínculo organizacional e autorização.

**Classificação:** `APROVADA` indica princípio explicitamente definido pelo proprietário; `PROPOSTA` é recomendação ainda não aprovada; `PENDENTE` requer decisão ou evidência; `BLOQUEADORA` impede implementação/migration até resolução. Evidências locais/remotas são rotuladas separadamente e não equivalem a decisões.

## 1. Princípio canônico

**Uma identidade. Múltiplos vínculos. Contextos controlados. Permissões efetivas.**

**APROVADA:** uma pessoa pode existir sem conta. Uma conta Auth não é uma pessoa de domínio. Um vínculo organizacional não é um papel. Um papel não é uma permission efetiva fora de seu escopo e contexto.

## 2. Responsabilidades dos domínios

| Domínio       | Entidades conceituais                                     | Responsabilidade                       |
| ------------- | --------------------------------------------------------- | -------------------------------------- |
| `core`        | Tenant, organization, unit, configurações organizacionais | Estrutura e fronteiras organizacionais |
| `people`      | Person, profile, contact, address, organization link      | Dados de pessoas e relações factuais   |
| Supabase Auth | Auth user e credenciais                                   | Autenticação e identidade de login     |
| `iam`         | App user, role, permission, assignment                    | Principal de aplicação e autorização   |
| `dispatcher`  | Context e user-context link                               | Disponibilidade/seleção de contexto    |
| `audit`       | Security/business events                                  | Registro protegido de ações e decisões |

## 3. Relacionamentos propostos

```mermaid
erDiagram
  TENANT ||--o{ ORGANIZATION : organiza
  ORGANIZATION ||--o{ UNIT : contem
  PERSON ||--o| PROFILE : apresenta
  PERSON ||--o{ CONTACT : possui
  PERSON ||--o{ ORGANIZATION_LINK : vincula
  ORGANIZATION ||--o{ ORGANIZATION_LINK : relaciona
  UNIT o|--o{ ORGANIZATION_LINK : detalha
  AUTH_USER ||--o| APP_USER : autentica
  PERSON ||--o| APP_USER : representa
  APP_USER ||--o{ USER_CONTEXT : pode_usar
  CONTEXT }o--|| TENANT : delimita
  CONTEXT }o--o| ORGANIZATION : opcional
  CONTEXT }o--o| UNIT : opcional
  APP_USER ||--o{ ROLE_ASSIGNMENT : recebe
  ROLE ||--o{ ROLE_ASSIGNMENT : atribuida
```

**PROPOSTA:** cardinalidades e tabelas no diagrama. Não representam estado implantado. `auth.users` é uma referência externa controlada pelo Supabase; sua disponibilidade para FKs, grants e policies deve ser confirmada antes do desenho físico.

## 4. Regras por identidade

### CORE

- **APROVADA:** tenant é fronteira de isolamento; organization e unit pertencem a uma hierarquia explícita.
- O projeto pode começar atendendo apenas a New Wave, mas não deve inferir escopo a partir de um tenant fixo no código.
- Não criar tenant, organização ou unidade fictícios para satisfazer uma tela.
- **APROVADA:** constraints devem impedir associações entre tenant, organização e unidade incompatíveis.
- Configurações organizacionais não devem se tornar um depósito irrestrito de segredos ou permissões.

### PEOPLE

- **APROVADA:** `people.people` representa uma pessoa natural sem exigir conta.
- Contatos e dados pessoais devem ter finalidade, acesso mínimo, retenção e classificação definidos.
- E-mail/telefone são atributos de contato, não chaves primárias nem prova de autorização.
- **APROVADA:** `people.organization_links` representa relação factual, com status e vigência; não concede acesso ao sistema.
- Perfil/preferências não são identidade Auth nem fonte de permissões.
- Minimizar dados pessoais e tratar solicitações de correção/exclusão conforme obrigações legais e de negócio.

### Autenticação e IAM

- Supabase Auth é autoridade para credenciais e `auth.users.id`.
- Um principal interno de `iam` mapeia a identidade Auth; para contas humanas, associa-se à pessoa.
- Conta Auth deve ser desativável/revogável independentemente dos dados históricos da pessoa.
- Um usuário de aplicação inativo não recebe acesso mesmo se sua sessão Auth continuar válida.
- Não copiar senhas, tokens ou credenciais para schemas `people` ou `iam`.
- Identidades de serviço/não humanas ficam fora do escopo inicial até haver necessidade e modelo próprio.

## 5. Invariantes relacionais

1. **APROVADA:** um `organization` pertence a exatamente um tenant.
2. **APROVADA:** uma `unit`, quando presente, pertence à organization que a contém.
3. **APROVADA:** qualquer associação tenant/organization/unit deve ser validada em conjunto; FKs independentes não podem permitir combinações cruzadas.
4. **APROVADA:** pessoa pode não ter app user; contato não cria conta automaticamente.
5. **APROVADA:** vínculo de pessoa a organization/unit não implica context membership nem role assignment.
6. **APROVADA:** role assignment não cria nem altera vínculos de pessoa.
7. **PROPOSTA:** contexto válido exige hierarquia CORE válida e context membership vigente, separado de permission IAM.
8. **PENDENTE:** exclusão, retenção e anonimização precisam preservar integridade e histórico conforme política legal/negocial.

## 6. Cardinalidades a aprovar

### PROPOSTA

- Uma identidade de autenticação Supabase mapeia a no máximo um app user.
- Um app user humano mapeia a uma pessoa.
- Uma pessoa pode não ter app user; se houver um, limitar a um app user por pessoa na primeira versão.
- Múltiplos provedores associados à mesma identidade Auth não devem criar pessoas duplicadas automaticamente.

Essas cardinalidades não estão aprovadas. É necessário decidir como tratar conta compartilhada, duplicidade de pessoa, vinculação posterior, fusão e troca de identidade antes de migrations.

### BLOQUEADORA

Não excluir em cascata `iam.app_users`, assignments ou histórico quando uma identidade Auth for apagada. Preferir desativação/revogação e retenção de referência histórica; a estratégia exata de FK/soft delete ainda depende de decisão e compatibilidade Supabase.

## 7. Privacidade e acesso

- **APROVADA:** acesso a dados pessoais deve ser separado do acesso a conteúdo público.
- `anon` não deve ler dados pessoais, contatos, vínculos ou perfis privados.
- Leitura/escrita exige finalidade e permissão apropriadas, além do escopo da linha.
- **PROPOSTA:** auditar acesso e alterações sensíveis sem registrar dados excessivos.
- Campos de alta sensibilidade ou documentos de identidade exigem decisão específica de necessidade, proteção, retenção e criptografia.
- Não usar e-mail, nome ou telefone como identificador de tenant, pessoa ou permissão.

## 8. Registro de decisões e bloqueios v0.2

### APROVADA

- PEOPLE é independente de Auth; pessoas podem existir sem conta.
- App user, pessoa, vínculo factual, role, assignment e permission efetiva não são intercambiáveis.
- Não usar e-mail, nome ou telefone como chave de identidade ou autorização.
- Hierarquia CORE deve impedir vínculo de organization/unit a tenant incompatível.

### PROPOSTA

- Para contas humanas, uma identidade Auth → no máximo um app user → uma pessoa; uma pessoa tem zero ou um app user na v0 inicial.
- Provedores de login múltiplos são consolidados no mesmo principal Auth, sem criar pessoa duplicada automaticamente.
- Desativar/revogar em vez de apagar em cascata identidade, app user e assignments.
- Usar constraints compostas ou mecanismo equivalente para consistência tenant/organization/unit.

### PENDENTE

- Campos pessoais necessários, finalidade e retenção.
- Se PEOPLE inclui leads/clientes ou somente pessoas relacionadas a usuários internos.
- Cardinalidade e histórico de vínculos organizacionais, inclusive vários vínculos simultâneos.
- Fusão, vinculação posterior, contas compartilhadas e anonimização.
- Integração física com `auth.users`, grants e método seguro de preservar referência histórica.

### BLOQUEADORA

- `SCHEMA_CONTRACTS.md` propõe `iam.app_users.auth_user_id ON DELETE CASCADE` e `person_id NOT NULL`; `person_id` não tem `UNIQUE` no rascunho. Reconciliar cardinalidade, FK/lifecycle e preservação histórica antes de migration.
- O desenho atual precisa demonstrar constraints tenant/organization/unit compostas ou equivalentes; FKs independentes não bastam para prevenir associações cruzadas.
- `audit.events` usa referência nullable com `ON DELETE SET NULL`; definir como principal/ator histórico continuará identificável sem reter dados pessoais desnecessários. O evento não deve perder rastreabilidade quando Auth/app user for desativado ou apagado.

## 9. Referências

- [Contrato de autenticação](../03-security/AUTHENTICATION_CONTRACT.md)
- [Contrato de IAM/RBAC](../03-security/IAM_RBAC_CONTRACT.md)
- [Contrato do Dispatcher](./DISPATCHER_CONTRACT.md)
- [Contrato de segurança RLS](../03-security/RLS_SECURITY_CONTRACT.md)
- [Contratos de schema existentes](../02-database/SCHEMA_CONTRACTS.md)
- [Multitenancy](./MULTITENANCY.md)
