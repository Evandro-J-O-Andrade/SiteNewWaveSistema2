# SECURITY_CHECKLIST.md

## Autenticação e sessão

- [ ] Supabase Auth configurado com proveniência de e-mail/senha/método definido.
- [ ] Política de senhas, verificação e recuperação.
- [ ] Sessões/cookies seguros; httpOnly/secure/sameSite conforme implementação.
- [ ] Logout/revogação e expiração definidos.
- [ ] Proteção contra brute force/rate limiting em auth/forms.
- [ ] Nenhum segredo no cliente.

## Autorização

- [ ] RLS habilitado nas tabelas expostas.
- [ ] Policies por operação/escopo; sem `USING (true)` em dados privados.
- [ ] `WITH CHECK` em escritas.
- [ ] Permissões no servidor/banco, não só no frontend.
- [ ] Contexto validado; sem `tenant_id` confiável do cliente.
- [ ] Testes de IDOR, tenant cruzado, contexto expirado, menor privilégio.
- [ ] Administração de IAM auditada.

## Dados e mídia

- [ ] Minimização de dados pessoais; retenção/apagamento definidos.
- [ ] Backup/restore testado (quando aplicável).
- [ ] Storage com políticas, tipos/tamanho e acesso mínimo.
- [ ] URLs assinadas para mídia privada.
- [ ] Nunca armazenar cartão/CVV; usar gateway/token.
- [ ] Segredos em servidor/gestor de segredos.
- [ ] Logs sem dados sensíveis/segredos.

## Entrada e saída

- [ ] Validação de entrada (Zod) e sanitização apropriada.
- [ ] Queries parametrizadas; evitar SQL dinâmico perigoso.
- [ ] Proteção contra XSS/CSRF/SSRF quando aplicável.
- [ ] Validação de upload (tipo, tamanho, malware/imagens).
- [ ] Headers de segurança/CSP/HSTS conforme hospedagem.
- [ ] Tratamento de erros sem vazar detalhes internos.

## Operações

- [ ] Variáveis de ambiente separadas por ambiente; `.env.local` não versionado.
- [ ] Migrations versionadas; sem aplicação remota sem autorização.
- [ ] Deploy/rollback monitorados.
- [ ] Dependências auditadas; atualizações seguras.
- [ ] Backup e plano de incidente.
- [ ] Acesso administrativo com MFA/least privilege, quando possível.
- [ ] LGPD: base legal, finalidade, direitos do titular e segurança.

## Testes e evidências

- [ ] Lint/typecheck/build.
- [ ] Testes unitários/integração.
- [ ] Testes RLS/RBAC/isolamento/IDOR.
- [ ] Testes E2E/acessibilidade.
- [ ] Relatório de riscos e correções.
- [ ] Não declarar GO com teste crítico falhando.