# MULTITENANCY.md

## 1. Decisão inicial

O projeto começa **single-tenant** para a New Wave, mas com modelo e RLS preparados para crescimento multi-tenant. Não construir operação multi-tenant completa antes de validar necessidade comercial.

## 2. Conceitos

- **Tenant:** fronteira de isolamento de dados/cliente/marca.
- **Organization:** unidade de negócio dentro do tenant.
- **Unit:** unidade operacional.
- **User:** pessoa/usuário de aplicação.
- **Context:** combinação autorizada de tenant/organização/unidade usada na operação.

## 3. Estratégia de isolamento

- Coluna `tenant_id` (e, quando aplicável, `organization_id`/`unit_id`) em tabelas que pertencem a um escopo.
- Foreign keys compostas ou validação para impedir associações cruzadas.
- RLS com função auxiliar autenticada que resolve tenant/contexto/permissão.
- Nunca confiar em `tenant_id` enviado pelo cliente; derivar/autenticar no servidor/banco.
- Índices em colunas de isolamento e nas consultas comuns.
- Policies específicas por operação e escopo; sem políticas permissivas genéricas.
- Schemas internos não expostos desnecessariamente; grants explícitos.

## 4. Modelo single-tenant inicial

- Um tenant ativo para a New Wave.
- Permitir `tenant_id` mesmo que haja um único registro.
- Não criar dados de tenant fictícios/sem contexto.
- Configurações e conteúdo podem ser globais à marca quando apropriado, mas devem ter critério explícito.
- Usuários e vínculos precisam ser modelados desde o início para evitar migração dolorosa.

## 5. Caminho para multi-tenant

- Adicionar novos tenants sem alterar contratos centrais.
- Validar isolamento com testes de tenant cruzado.
- Revisar performance/indexes por volume.
- Definir estratégia de backup/migração por tenant.
- Avaliar separação de banco/schema somente se o volume/requisito justificar.
- Não usar shared schema sem RLS e testes robustos.

## 6. Testes obrigatórios

- Usuário de tenant A não acessa dados de tenant B.
- Usuário sem vínculo ao contexto não opera.
- Contexto expirado/revogado nega acesso.
- Múltiplas unidades: permissão em uma não vaza para outra.
- Update/delete não altera registro de outro tenant.
- IDOR por ID sequencial/UUID não é suficientes sem autorização.
- Policies não criam recursão infinita.
- Anon não acessa dados privados.

## 7. Riscos

- Políticas genéricas `USING (true)`.
- Dependência de cliente para escopo.
- Ausência de índices/constraints de isolamento.
- Cache de permissão/contexto sem invalidação.
- Migração que quebra isolamento existente.

## 8. Regra de ouro

Se uma operação não pode ser explicada por identidade + contexto + permissão validadas no servidor/banco, ela não deve ser liberada.