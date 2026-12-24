# SYSTEM_ARCHITECTURE.md

## 1. Visão geral

A nova plataforma será um sistema full-stack com Next.js como frontend/backend de apresentação e Supabase como backend de dados, autenticação e armazenamento. O banco de dados será a fonte de verdade. O legado permanece isolado e histórico.

```text
┌─────────────────────────────┐
│ Visitante / Usuário         │
└─────────────┬───────────────┘
              │ HTTPS
┌─────────────▼───────────────┐
│ Next.js (App Router)        │
│ - Site público              │
│ - Área autenticada          │
│ - Painel /admin             │
│ - Server Actions / Route    │
│   Handlers                  │
└─────────────┬───────────────┘
              │ Supabase SDK / HTTP
┌─────────────▼───────────────┐
│ Supabase                    │
│ - PostgreSQL (fonte de      │
│   verdade)                  │
│ - Auth                      │
│ - Storage                   │
│ - RLS / grants              │
└─────────────┬───────────────┘
              │
┌─────────────▼───────────────┐
│ Integrações                  │
│ - Pagamentos / frete / fiscal│
│ - Marketplaces              │
│ - WhatsApp / e-mail         │
└─────────────────────────────┘
```

## 2. Camadas

- **Legado:** site estático antigo, documentos e referências. Fora do build. Sem execução na nova plataforma.
- **Frontend público:** Next.js App Router, renderização estática/SSR/ISR conforme a rota e a necessidade. Consome conteúdo publicado.
- **Frontend administrativo:** rotas autenticadas sob `(admin)`; valida sessão, contexto e permissões no servidor/banco.
- **Domínios de feature:** `auth`, `core`, `people`, `iam`, `dispatcher`, `cms`, `catalog`, `commerce`, `media`, `seo`, `leads`, `integrations`, `audit`.
- **Dados:** PostgreSQL no Supabase, com schemas por domínio, RLS e migrations versionadas.
- **Autenticação:** Supabase Auth; identidade de aplicação e pessoa separadas.
- **Armazenamento:** Supabase Storage para mídia, com políticas e metadados no banco.
- **Integrações:** Edge Functions ou servidores externos apenas para casos justificados; segredos no servidor.

## 3. Fluxos principais

- **Leitura pública:** requisição → Next.js → consulta ao banco com chave publishable e RLS → renderização/SSR/ISR → HTML/RSC. Conteúdo não publicado não é acessível.
- **Administração:** sessão autenticada → validação de contexto/permissão no servidor → mutação no banco com RLS → auditoria → revalidação/rotagem de cache.
- **Autenticação:** Supabase Auth → usuário de aplicação → pessoa/vínculos → contexto → permissões efetivas.
- **Mídia:** upload autenticado/autorizado → Storage → metadados no banco → uso em conteúdo com políticas de acesso.
- **Comércio (fase posterior):** catálogo → carrinho → pedido → pagamento/fulfillment → status/auditoria. Nenhum passo é simulado no frontend.

## 4. Fonte de verdade e estado

- Banco: dados de negócio, usuários, perfis, permissões, conteúdo, produtos, pedidos e auditoria.
- URL/rotas: identificam recursos e contexto público.
- Sessão: Supabase Auth; cookies/httpOnly conforme implementação.
- Tema: preferência visual pode ser persistida localmente; não é autorização.
- Nada de `localStorage`/`sessionStorage` como fonte de verdade de dados, identidade, tenant ou permissão.
- Sem dados mockados para mascarar funcionalidade.

## 5. Ambientes e configuração

- **Local:** Supabase local ou projeto remoto de desenvolvimento, quando autorizado.
- **Preview:** deploy temporário para revisão.
- **Production:** domínio próprio, variáveis de ambiente seguras, backups e monitoramento.
- Variáveis públicas apenas com prefixo `NEXT_PUBLIC_`; segredos sem esse prefixo.
- Validar env com Zod na inicialização.
- Não versionar `.env.local` nem segredos.

## 6. Deploy e infraestrutura

- Hospedagem atual: Netlify para o site estático.
- Nova aplicação: Vercel como primeira opção por integração com Next.js; Cloudflare também é viável.
- Cloudflare pode permanecer como DNS/proxy.
- Domínio: comprar/aponta depois de validar; priorizar `.com.br` quando adequado.
- Migrations: versionadas no Git, aplicadas localmente e, com autorização, no remoto.
- Backup/restore e monitoramento devem ser definidos antes do production.

## 7. Segurança e isolamento

- RLS em tabelas usuais; sem `USING (true)` em dados privados.
- Autorização no servidor e no banco; frontend apenas melhora UX.
- Separar `anon`, `authenticated` e `service_role`.
- Nunca usar `service_role` no cliente.
- Validar entrada com Zod; preparar queries; evitar SQL dinâmico perigoso.
- Mídia com políticas de acesso e verificação de tipo/tamanho.
- Auditoria de ações sensíveis sem armazenar segredos/dados desnecessários.
- Testes de IDOR, tenant cruzado, contexto expirado e menor privilégio.

## 8. Legado

- Fica fora de `src/` e do build.
- Não é importado como código.
- Imagens/textos podem ser copiados após validação de utilidade, direitos e qualidade.
- Migrações antigas não misturam com as novas.
- Exclusão somente após auditoria e autorização.

## 9. Observabilidade e operação

- Logs estruturados sem segredos.
- Eventos de auditoria para ações sensíveis.
- Monitoramento de erro, performance e disponibilidade.
- Backup/restore documentado.
- Procedimento de incidente e rollback.
- Migrações e deploys com janela/avaliação quando necessário.