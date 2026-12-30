# SCHEMA_CONTRACTS.md

## 1. Escopo

Contratos iniciais para `core`, `people`, `iam`, `dispatcher` e `audit`. CMS, catalog, commerce e media ficam para gates posteriores. Nenhuma migration será aplicada remota sem autorização.

Convenções: `uuid` PK; `timestamptz`; `text` + `check` para status; `on delete` explícito; timestamps obrigatórios; nomes plural em entidades.

## 2. core

### core.tenants
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK, default gen_random_uuid() | Identificador estável |
| slug | text | not null, unique | Identificador URL/ambiente |
| name | text | not null | Nome do tenant |
| status | text | not null, check active/inactive/archived | Ciclo de vida |
| created_at / updated_at | timestamptz | not null default now() | Auditoria de alteração |
| deleted_at | timestamptz | null | Soft delete opcional |

### core.organizations
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| tenant_id | uuid | not null, FK core.tenants, restrict | Isolamento |
| slug | text | not null | Único por tenant |
| name | text | not null | — |
| status | text | not null | — |
| created_at / updated_at | timestamptz | not null | — |

Unique: `(tenant_id, slug)`.

### core.units
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| organization_id | uuid | not null, FK organizations, cascade | — |
| slug | text | not null | Único por organização |
| name | text | not null | — |
| status | text | not null | — |
| created_at / updated_at | timestamptz | not null | — |

Unique: `(organization_id, slug)`.

### core.tenant_settings
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| tenant_id | uuid | PK/FK tenants, cascade | Escopo |
| key | text | PK | Chave da configuração |
| value | jsonb | not null default '{}' | Valor estruturado |
| updated_at | timestamptz | not null | — |

### core.organization_settings
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| organization_id | uuid | PK/FK organizations, cascade | Escopo |
| key | text | PK | — |
| value | jsonb | not null default '{}' | — |
| updated_at | timestamptz | not null | — |

## 3. people

### people.people
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| full_name | text | not null | — |
| primary_email | text | null | Denormalização para consulta; contatos são a fonte detalhada |
| primary_phone | text | null | — |
| status | text | not null, check active/inactive/archived | — |
| created_at / updated_at | timestamptz | not null | — |
| deleted_at | timestamptz | null | Soft delete |

Índices: `lower(primary_email)`, `primary_phone`, `created_at`.

### people.profiles
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| person_id | uuid | not null, unique, FK people, cascade | 1:1 |
| display_name | text | null | — |
| locale | text | not null default 'pt-BR' | — |
| timezone | text | not null default 'America/Sao_Paulo' | — |
| avatar_url | text | null | URL/mídia; FK de media posterior |
| created_at / updated_at | timestamptz | not null | — |

### people.contacts
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| person_id | uuid | not null, FK people, cascade | — |
| type | text | not null, check email/phone/whatsapp/other | — |
| value | text | not null | Normalizar conforme tipo |
| is_primary | boolean | not null default false | — |
| created_at / updated_at | timestamptz | not null | — |

Unique: `(person_id, type, value)`. Partial unique: um primary por `(person_id, type)`.

### people.addresses
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| person_id | uuid | not null, FK people, cascade | — |
| line1 / line2 / district | text | null | — |
| city / state / postal_code / country | text | not null/ default 'BR' | — |
| is_primary | boolean | not null default false | — |
| created_at / updated_at | timestamptz | not null | — |

### people.organization_links
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| person_id | uuid | not null, FK people, cascade | — |
| organization_id | uuid | not null, FK organizations, cascade | — |
| unit_id | uuid | null, FK units, set null | Opcional |
| status | text | not null, check active/inactive/pending | — |
| valid_from / valid_to | timestamptz | null/valid_to > valid_from | Janela de vigência |
| created_at / updated_at | timestamptz | not null | — |

Índices: `(person_id, organization_id)`, `(organization_id, unit_id)`.

## 4. iam

### iam.app_users
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| auth_user_id | uuid | not null, unique, FK auth.users, restrict/review | Credencial fica no Auth; sem cascade destrutiva até decisão de lifecycle |
| person_id | uuid | not null, FK people, restrict | Identidade pessoal |
| status | text | not null, check active/inactive/suspended | — |
| created_at / updated_at | timestamptz | not null | — |

Observação: FK para `auth.users` depende de permissão/search_path; documentar implementação.

### iam.roles
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| slug | text | not null, unique | ex.: `admin`, `editor` |
| name | text | not null | — |
| description | text | null | — |
| status | text | not null | — |
| created_at / updated_at | timestamptz | not null | — |

### iam.permissions
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| code | text | not null, unique | ex.: `cms.pages.update` |
| description | text | null | — |
| resource | text | not null | — |
| action | text | not null | — |
| created_at | timestamptz | not null | — |

### iam.role_permissions
| Coluna | Tipo | Restrições |
| --- | --- | --- |
| role_id | uuid | FK roles, cascade |
| permission_id | uuid | FK permissions, cascade |
| — | — | PK (role_id, permission_id) |

> Fora da v1, até decisão explícita: `iam.rules`, `iam.role_rules` e `iam.user_permission_overrides`. Se mantidos, definir precedência allow/deny, validade, delegação, auditoria e testes. Não criar estruturas no schema como se a semântica estivesse aprovada.

### iam.rules
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| code | text | not null, unique | — |
| description | text | null | — |
| conditions | jsonb | not null default '{}' | Condições estruturadas |
| priority | integer | not null default 100 | Ordem/resolução |
| effect | text | not null, check allow/deny | Efeito da regra |
| status | text | not null | — |
| created_at / updated_at | timestamptz | not null | — |

### iam.role_rules
| Coluna | Tipo | Restrições |
| --- | --- | --- |
| role_id | uuid | FK roles, cascade |
| rule_id | uuid | FK rules, cascade |
| — | — | PK (role_id, rule_id) |

### iam.user_roles
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| app_user_id | uuid | not null, FK app_users, cascade | — |
| role_id | uuid | not null, FK roles, cascade | — |
| scope_type | text | not null, check platform/tenant/organization/unit | Escopo |
| tenant_id | uuid | null, FK tenants, restrict/review | Obrigatório fora de platform |
| organization_id | uuid | null, FK organizations, restrict/review | Obrigatório para organization/unit |
| unit_id | uuid | null, FK units, restrict/review | Obrigatório para unit |
| valid_from | timestamptz | not null default now() | — |
| valid_to | timestamptz | null, check valid_to > valid_from | — |
| status | text | not null, check active/revoked | — |
| assigned_by | uuid | null, FK app_users, set null/review | Auditoria; sem cascade destrutiva |
| created_at / updated_at | timestamptz | not null | — |

Checks: `scope_type='platform'` ⇒ tenant/organization/unit null; `scope_type='tenant'` ⇒ tenant not null e organization/unit null; `scope_type='organization'` ⇒ tenant e organization not null e unit null; `scope_type='unit'` ⇒ tenant, organization e unit not null. Definir sobreposição/revogação em testes.

### iam.user_permission_overrides
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| app_user_id | uuid | not null, FK app_users, cascade | — |
| permission_id | uuid | not null, FK permissions, cascade | — |
| effect | text | not null, check allow/deny | Exceção explícita |
| scope_type / tenant_id / organization_id / unit_id | text/uuid | conforme modelo | Escopo da exceção |
| valid_from / valid_to | timestamptz | null/valid_to > valid_from | — |
| status | text | not null | — |
| created_at / updated_at | timestamptz | not null | — |

> Observação: `iam.user_permission_overrides` segue fora da v1 até decisão explícita. Se mantido, definir precedência allow/deny, validade, delegação, auditoria e testes.

## 5. dispatcher

### dispatcher.contexts
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| tenant_id | uuid | not null, FK tenants, cascade | — |
| organization_id | uuid | not null, FK organizations, cascade | — |
| unit_id | uuid | null, FK units, set null | — |
| label | text | not null | Nome do contexto |
| status | text | not null, check active/inactive | — |
| created_at / updated_at | timestamptz | not null | — |

Unique: `(tenant_id, organization_id, unit_id)` com tratamento de NULLs conforme versão do Postgres.

> Observação: a proposta atual exige organization_id. Contextos tenant-wide sem organization dependem da decisão R06 e não devem ser admitidos implicitamente.

### dispatcher.user_contexts
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | uuid | PK | — |
| app_user_id | uuid | not null, FK app_users, cascade | — |
| context_id | uuid | not null, FK contexts, cascade | — |
| is_active | boolean | not null default true | — |
| valid_from | timestamptz | not null default now() | — |
| valid_to | timestamptz | null, check valid_to > valid_from | — |
| created_at / updated_at | timestamptz | not null | — |

Unique: `(app_user_id, context_id)`. Índices em `(context_id, is_active)`.

> Observação: `user_contexts` representa seleção/elegibilidade, não permission. A fonte autoritativa da lista e a necessidade de membership materializado estão pendentes em R06.

## 6. audit

### audit.events
| Coluna | Tipo | Restrições | Observação |
| --- | --- | --- | --- |
| id | bigint | PK, identity | Crescente |
| occurred_at | timestamptz | not null default now() | — |
| actor_app_user_id | uuid | null, FK app_users, set null | Ator |
| actor_person_id | uuid | null, FK people, set null | Pessoa |
| action | text | not null | ex.: `cms.page.publish` |
| resource_type | text | not null | — |
| resource_id | uuid | null | — |
| tenant_id / organization_id / unit_id | uuid | null, FKs, set null | Contexto |
| context_id | uuid | null, FK dispatcher.contexts, set null | Contexto |
| authorization_decision | text | not null, check allowed/denied | Decisão de autorização |
| operation_outcome | text | not null, check not_executed/success/failure | Resultado técnico da operação |
| reason | text | null | Motivo categorizado e estável |
| origin | text | not null, check server/system/integration | Origem atribuída por fonte confiável; cliente não declara |
| metadata | jsonb | not null default '{}' | Sanitizado |
| request_id | text | null | Rastreio |
| correlation_id | text | null | Correlação de operações/eventos |
| created_at | timestamptz | not null default now() | — |

Append-only: sem update/delete para papéis de aplicação; separar decisão de autorização de resultado técnico e exigir origem atribuída por fonte confiável. Índices em `(occurred_at)`, `(actor_app_user_id)`, `(tenant_id, occurred_at)`, `(authorization_decision, occurred_at)` e `(resource_type, resource_id)`.

## 7. Índices e observações

- Índices para isolamento (`tenant_id`, `organization_id`, `unit_id`), autores, status e consultas comuns.
- Unique constraints impedem duplicidades lógicas.
- Foreign keys com cascade/restrict conforme a intenção de vida do registro.
- Não criar índices sem justificativa de consulta/escrita.
- Documentar dependências de `auth.users` e schema privado.
- Gerar tipos após migrations validadas.

## 8. Pendências não cobertas neste contrato

- `core.platform_owners` e representação física de platform/ROOT.
- `context.execution_contexts`, `active_contexts`, `context_switch_events`, `context_policies`.
- `dispatcher.routes`, `actions`, `resources`, `policies`, `permission_cache`, `execution_logs`.
- `audit.event_types`, `security_events`, `access_logs`, `retention_policies`.
- Modelo completo de CMS, commerce, sales, payments, integrations e analytics.

Estas pendências exigem decisão e desenho próprios; não devem ser criadas como tabelas vazias sem contrato e testes.