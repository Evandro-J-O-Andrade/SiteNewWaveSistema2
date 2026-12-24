# Migrations

Este diretório receberá migrations versionadas do Supabase.

Regras:

- Nomes sequenciais e descritivos: `000001_...sql`, `000002_...`.
- Uma migration por mudança coherente.
- Não editar migration já aplicada em ambiente compartilhado; criar correção nova.
- Não executar remoto sem autorização explícita.
- Sem `DROP`/`TRUNCATE`/reset sem autorização específica e plano.
- RLS/grants/functions devem ser revisados junto com o schema.
- Testar localmente antes de propor aplicação remota.

Nenhuma migration foi criada/aplicada nesta etapa. O estado do banco remoto ainda não foi confirmado por falta de acesso autenticado.