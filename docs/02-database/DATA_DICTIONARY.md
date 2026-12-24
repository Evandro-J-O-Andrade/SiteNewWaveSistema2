# DATA_DICTIONARY.md

## 1. Regras

- Documentar significado, formato, obrigatoriedade, privacidade e retenção de dados sensíveis.
- Dados pessoais: minimização, finalidade, acesso restrito, auditoria e retenção definida.
- Não armazenar senhas/tokens/segredos em tabelas de negócio/auditoria.
- Normalizar contatos conforme tipo (e-mail/minúsculo; telefone/WhatsApp com DDI+DDD sem símbolos quando possível).
- Timestamps em `timestamptz`; valores de status documentados.
- Campos nulos devem ter motivo claro; evitar colunas opcionais sem uso.

## 2. core

| Entidade/campo | Descrição | Obrigatório | Privacidade/retention |
| --- | --- | --- | --- |
| tenants.id | Identificador do tenant | Sim | Interno |
| tenants.slug | Identificador estável/URL | Sim | Interno |
| tenants.name | Nome do tenant | Sim | Público/interno conforme uso |
| tenants.status | active/inactive/archived | Sim | Interno |
| organizations.* | Unidade de negócio dentro do tenant | Sim (quando aplicável) | Interno |
| units.* | Unidade operacional | Não (opcional) | Interno |
| tenant_settings.value | Configuração chave-valor | Depende | Pode conter dados sensíveis; restringir acesso |
| organization_settings.value | Configuração por organização | Depende | Pode conter dados sensíveis; restringir acesso |

## 3. people

| Entidade/campo | Descrição | Obrigatório | Privacidade/retention |
| --- | --- | --- | --- |
| people.id | Identificador da pessoa | Sim | Interno |
| people.full_name | Nome completo | Sim | Dado pessoal; acesso restrito |
| people.primary_email | E-mail principal (denormalized) | Não | Dado pessoal; minimizar |
| people.primary_phone | Telefone/WhatsApp principal | Não | Dado pessoal; minimizar |
| people.status | active/inactive/archived | Sim | Interno |
| profiles.* | Apresentação/idioma/fuso/avatar | Depende | Preferências; avatar público se aplicável |
| contacts.type | email/phone/whatsapp/other | Sim | Dado pessoal |
| contacts.value | Valor do contato | Sim | Dado pessoal; não expor em logs |
| contacts.is_primary | Marca contato principal | Sim | Interno |
| addresses.* | Endereço | Não | Dado pessoal/loyalty; minimizar |
| organization_links.* | Vínculo pessoa-organização/unidade | Sim | Interno/auditoria |
| organization_links.valid_from/valid_to | Vigência do vínculo | Depende | Interno |

Observações: CPF/CNPJ não estão incluídos no modelo inicial; se necessário, criar tabela específica com criptografia/acoplamento e retenção rigorosa. Não usar documento como PK.

## 4. iam

| Entidade/campo | Descrição | Obrigatório | Privacidade/retention |
| --- | --- | --- | --- |
| app_users.auth_user_id | Referência ao Supabase Auth | Sim | Credencial fica no Auth; não duplicar senha |
| app_users.person_id | Pessoa vinculada | Sim | Dado pessoal |
| app_users.status | active/inactive/suspended | Sim | Interno |
| roles.slug/name | Papel/funcionalidade | Sim | Interno |
| permissions.code/resource/action | Permissão granular | Sim | Interno |
| rules.conditions | Regras de decisão | Depende | Interno; não colocar segredos |
| user_roles.* | Atribuição de papel com escopo/validade | Sim | Auditoria/segurança |
| user_permission_overrides.* | Exceção explícita allow/deny | Não | Auditoria/segurança |

Observações: não expor listas de permissões sem necessidade; administração de papéis deve ser auditada.

## 5. dispatcher

| Entidade/campo | Descrição | Obrigatório | Privacidade/retention |
| --- | --- | --- | --- |
| contexts.* | Contexto tenant/organização/unidade | Sim | Interno |
| user_contexts.* | Vínculo usuário-contexto/ativo/validade | Sim | Interno/segurança |
| is_active | Se o vínculo está ativo | Sim | Interno |
| valid_from/valid_to | Vigência | Depende | Interno |

## 6. audit

| Campo | Descrição | Obrigatório | Privacidade/retention |
| --- | --- | --- | --- |
| id / occurred_at | Identificador/data | Sim | Interno |
| actor_app_user_id / actor_person_id | Ator | Não (sistema/integração) | Dado pessoal se aplicável |
| action / resource_type / resource_id | O que aconteceu | Sim | Interno |
| tenant/organization/unit/context | Escopo | Não | Interno |
| outcome / origin | Resultado/origem | Sim | Interno |
| metadata | Dados adicionais sanitizados | Depende | Não pode conter segredos/dados sensíveis desnecessários |
| request_id | Rastreio | Não | Interno |

Retenção: definir por política legal/negócio; auditoria financeira/segurança pode exigir prazo maior. Não apagar sem processo autorizado.

## 7. Dados comerciais (fase posterior)

- Produtos: preço, moeda, estoque, status, título/descrição, mídia, SKUs.
- Pedidos: cliente/itens/ valores/frete/total/status/forms de pagamento; dados pessoais e financeiros com acesso restrito.
- Pagamentos: nunca armazenar cartão/CVV; usar gateway/token.
- Integrações: registrar IDs/respostas sanitizadas; segredos no servidor/gestor de segredos.

## 8. Classificação sugerida

- **Público:** conteúdo institucional/publicado, catálogo visível.
- **Interno:** configurações, metadados, operações.
- **Restrito:** dados pessoais, credenciais/referências de auth, permissões, pedidos/pagamentos, mídia privada.
- **Sigilo:** credenciais, chaves, dados de integração; nunca no frontend/logs.