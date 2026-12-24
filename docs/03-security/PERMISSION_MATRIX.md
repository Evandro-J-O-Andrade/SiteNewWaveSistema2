# PERMISSION_MATRIX.md

## Matriz inicial (proposta)

Legenda: `✓` permitido; `~` condicionado ao escopo/fluxo; `—` não permitido; `?` a validar.

Roles propostos: `anon`, `support`, `commercial`, `marketing`, `editor`, `admin`, `super_admin`.

| Recurso/ação | anon | support | commercial | marketing | editor | admin | super_admin |
| --- | --- | --- | --- | --- | --- | --- | --- |
| core.tenants:read | — | — | — | — | — | ~ | ✓ |
| core.tenants:manage | — | — | — | — | — | — | ✓ |
| core.settings:read/update | — | — | — | — | — | ~ | ✓ |
| people.people:read | — | ~ | ~ | — | — | ~ | ✓ |
| people.people:create/update | — | ~ | ~ | — | — | ~ | ✓ |
| people.contacts/addresses:manage | — | ~ | ~ | — | — | ~ | ✓ |
| iam.users:read | — | — | — | — | — | ~ | ✓ |
| iam.users:manage | — | — | — | — | — | — | ✓ |
| iam.roles/permissions:manage | — | — | — | — | — | — | ✓ |
| dispatcher.contexts:read/manage | — | — | ~ | — | — | ~ | ✓ |
| audit.events:read | — | — | — | — | — | ~ | ✓ |
| cms.pages:read public | ✓ (published) | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| cms.pages:create/update | — | — | — | ~ | ~ | ✓ | ✓ |
| cms.pages:publish/archive | — | — | — | ~ | ~ | ✓ | ✓ |
| cms.media:upload/manage | — | — | — | ~ | ~ | ✓ | ✓ |
| cms.seo/manage | — | — | — | ~ | ~ | ✓ | ✓ |
| catalog.products:read | ✓ (active) | ✓ | ~ | — | — | ~ | ✓ |
| catalog.products:create/update | — | — | ~ | — | — | ✓ | ✓ |
| commerce.orders:read | — | ~ | ~ | — | — | ~ | ✓ |
| commerce.orders:update/status | — | ~ | ~ | — | — | ~ | ✓ |
| commerce.payments:refund | — | — | — | — | — | — | ✓ |
| integrations:manage | — | — | — | — | — | — | ✓ |
| audit/events:admin | — | — | — | — | — | — | ✓ |

## Observações

- A matriz é um rascunho de contrato, não uma implementação.
- `admin` pode não gerenciar IAM/super admin; separar responsabilidades.
- `commercial` pode precisar de acesso a produtos/ pedidos conforme operação.
- `support` não deve ter exclusão/financeiro sem justificativa.
- Ações sensíveis (refund, delete, IAM, settings críticas) podem exigir aprovação/segunda pessoa.
- Escopo (tenant/organização/unidade) deve reduzir o que a matriz permite.
- Toda linha precisa de testes negativos e de escopo.
- Revisar após o primeiro uso real; remover permissões não utilizadas.