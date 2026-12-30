# RLS_POLICY_DESIGN.md

## 1. Princípio

RLS é camada efetiva de isolamento no banco. A aplicação também valida regras de negócio, mas não pode substituir o banco. Toda tabela exposta à aplicação deve ter RLS habilitado e policies coerentes. Sem política, o acesso é negado (para papéis sujeitos a RLS).

## 2. Regras

- Habilitar RLS em tabelas de domínio; não usar `USING (true)` em dados privados.
- Definir policies para SELECT/INSERT/UPDATE/DELETE e `WITH CHECK`.
- Não confiar em `tenant_id`, `user_id`, `role` ou contexto vindos do cliente.
- Usar `auth.uid()`/JWT e atribuições válidas.
- Separar `anon`, `authenticated` e `service_role`.
- `service_role` só no servidor; não usar no cliente.
- Evitar policies recursivas; documentar funções auxiliares.
- Funções auxiliares em schema privado, `security definer` apenas quando necessário, com `search_path` fixo e privilégios revisados.
- Índices para colunas usadas em policies/filter/join.
- Falha fechada: sem política/permissão, negar.
- Testar casos negativos e isolamento.

## 3. Funções auxiliares (desenho)

- Resolver `app_user` a partir de `auth.uid()`.
- Resolver contexto ativo do usuário.
- Verificar permissão no contexto (`has_permission(permission, context_id)`).
- Verificar vínculo com tenant/organização/unidade.
- Evitar recursão: policies não devem consultar tabelas que dependem da própria policy sem cuidado.
- Não expor schemas/functions de authorização publicamente desnecessariamente.
- Documentar semântica, busca de `search_path`, ownership e grants.

Exemplo ilustrativo (não aplicar sem revisão/testes):

```sql
-- Esboço conceitual; implementação futura e testada.
create policy "cms pages read published"
on public.cms.pages
for select
to anon, authenticated
using (status = 'published' and published_at is not null);
```

> Este exemplo é pseudocódigo/ilustrativo, não SQL executável. A contratação de helpers, owners, `search_path`, grants e policies depende de schema e decisões aprovadas.

## 4. Por tabela/grupo

- **core/people/iam/dispatcher:** acesso autenticado por permissão/escopo; `anon` negado. Admin/super_admin conforme matriz. Vínculos/contexto validados.
- **audit:** leitura restrita a perfis autorizados; append-only; sem update/delete para app.
- **cms público:** conteúdo publicado legível por `anon`/`authenticated`; rascunhos/revisão apenas perfis autorizados.
- **catalog:** produtos/serviços ativos/publicados legíveis por `anon`; admin/commercial editam.
- **commerce:** pedidos/cartões/pagamentos por dono/perfil autorizado; nunca público; dados de outros usuários bloqueados.
- **media:** metadados e arquivos com políticas; público apenas o explicitamente marcado; privado por padrão; URLs assinadas quando necessário.
- **configurações/integrações:** restrito a admin/super_admin; segredos fora do banco/cliente.

## 5. Escopo e contexto

- Toda operação em dados escopados deve derivar/validar contexto.
- Não aceitar `tenant_id` arbitrário; usar contexto autenticado/resolvido.
- Update/delete deve validar `WITH CHECK` do novo registro.
- IDs não são autorização por si; IDOR deve ser testado.
- Múltiplas roles/escopos: resolver por permissão efetiva, não por primeira role.
- Contexto expirado/revogado nega.

## 6. Testes obrigatórios

- anon tenta dados privados → negado.
- autenticado sem permissão → negado.
- usuário de tenant A acessa tenant B → negado.
- usuário sem vínculo ao contexto → negado.
- contexto expirado/revogado → negado.
- update tenta mover registro para outro tenant/escopo → negado.
- insert com `tenant_id` forjado → negado.
- usuário com permissão de leitura mas não escrita → leitura permitida, escrita negada.
- policy não vaza dados por join/subquery.
- performance/plans com índices adequados.

## 7. Migração de policies

- Criar policies em migration revisada, com nome descritivo.
- Remover policies antigas apenas com consciência do impacto.
- Testar antes/depois em ambiente local.
- Registrar mudanças de grants/policies no relatório.
- Não aplicar remoto sem autorização.