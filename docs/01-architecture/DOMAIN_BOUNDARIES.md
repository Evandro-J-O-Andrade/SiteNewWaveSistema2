# DOMAIN_BOUNDARIES.md

## 1. Princípio

Cada domínio possui responsabilidade, dados e contratos próprios. Outros domínios não consultam tabelas internas diretamente; usam contratos, funções/views ou integrações explicitamente definidas. O banco é a fonte de verdade, mas a fronteira entre domínios precisa ser clara.

## 2. Domínios e schemas

| Schema | Responsabilidade | Status inicial |
| --- | --- | --- |
| `core` | Tenants, organizações, unidades, configurações, domínios e contexto organizacional | Prioritário |
| `people` | Pessoas, perfis, contatos, endereços e vínculos | Prioritário |
| `iam` | Usuários de aplicação, roles, permissões, regras e atribuições | Prioritário |
| `dispatcher` | Contextos de atuação, vínculos e resolução de escopo/permissão | Prioritário |
| `audit` | Eventos, trilha de auditoria e metadados de operação | Prioritário |
| `cms` | Páginas, seções, menus, conteúdo, SEO e workflow editorial | Fase posterior |
| `catalog` | Categorias, produtos, serviços, variações e preços | Fase posterior |
| `commerce` | Carrinhos, pedidos, itens, pagamentos, envios e status | Fase posterior |
| `media` | Arquivos, metadados, pastas e uso em conteúdo | Fase posterior/integrada |
| `integrations` | Marketplaces, pagamentos, frete, WhatsApp e serviços externos | Fase posterior |

## 3. Fronteiras

- **core vs people:** core guarda estrutura organizacional; people guarda pessoas e vínculos humanos. Uma pessoa pode existir sem organização; uma organização pode existir sem pessoas.
- **people vs iam:** people é identidade/contato; iam é usuário de aplicação, autenticação integrada, papéis e permissões. Credenciais ficam no Supabase Auth; não duplicar senhas.
- **iam vs dispatcher:** iam define o que é concedido; dispatcher resolve em qual contexto a permissão se aplica. Contexto não confere privilégio novo.
- **dispatcher vs audit:** dispatcher decide; audit registra. Auditoria não autoriza acesso.
- **cms vs media:** cms guarda conteúdo/posição/SEO; media guarda arquivos/metadados. CMS referencia mídia.
- **catalog vs commerce:** catalog define oferta; commerce opera transação/estoque/pedido. Catálogo pode existir sem checkout.
- **commerce vs integrations:** commerce mantém o estado da transação; integrations falam com serviços externos e registram resultados.
- **audit vs todos:** audit registra eventos relevantes, mas não é fonte de negócio nem substitui validação.

## 4. Regras de integridade

- Todo dado pertencente a um tenant/organização/unidade deve carregar a referência necessária para isolamento.
- Evitar associações cruzadas indevidas com constraints e validação.
- Não usar e-mail/CPF/chave de negócio como PK natural; usar IDs estáveis.
- Timestamps e status devem ser explícitos.
- Exclusão física vs lógica: definir por dado; dados financeiros/legais podem exigir retenção.
- Nenhum domínio pode escrever em tabelas de outro sem contrato/aprovação.
- Auditoria deve registrar ator, ação, recurso, contexto, resultado e origem, sem segredos.

## 5. Ordem de construção

1. `core`
2. `people`
3. `iam`
4. `dispatcher`
5. `audit`
6. `cms`
7. `catalog`
8. `commerce`
9. `media`/`integrations` conforme necessidade

Isso evita criar tabelas grandes antes de validar relacionamentos, permissões e uso real.

## 6. Diagrama de fronteiras

```mermaid
flowchart LR
  Core[core] --> People[people]
  People --> IAM[iam]
  IAM --> Dispatcher[dispatcher]
  Dispatcher --> Audit[audit]
  Core --> CMS[cms]
  People --> CMS
  CMS --> Media[media]
  Core --> Catalog[catalog]
  Catalog --> Commerce[commerce]
  Commerce --> Integrations[integrations]
  IAM --> Audit
  Dispatcher --> Audit
```