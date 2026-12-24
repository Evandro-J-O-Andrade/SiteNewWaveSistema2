# Supabase

O relatório histórico do GATE 0 registra uma auditoria remota somente de leitura sem tabelas públicas, buckets ou migrations customizadas da aplicação. Esse resultado não é uma verificação do estado remoto atual: `docs/02-database/DATABASE_OVERVIEW.md` registra divergência de acesso e exige reconfirmação antes de presumir que o banco está vazio.

Não há migrations nem seed SQL locais. `supabase/config.jsonc` existe somente no ambiente local e não é versionado porque contém campos com valores literais de aparência sensível. Não copiar esse arquivo para outro ambiente nem compartilhar seus valores; recriar uma configuração revisada quando necessário. O arquivo declara seed habilitado em `./seed.sql`, que não existe, e Auth/signup habilitados para o ambiente local. Não executar `supabase start` ou `db reset` até revisar essa configuração e o seed. `supabase/config.toml` não existe.

A auditoria remota pendente deve ser somente de leitura e precisa reconfirmar o estado atual; o relatório anterior não é evidência atual. Nenhuma alteração remota foi executada.
