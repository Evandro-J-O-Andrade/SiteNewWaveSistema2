# Legado — New Wave Sistemas Digitais

Este diretório é o área histórica do projeto. Ele preserva o site antigo, documentos, referências e inventários sem participar do build da aplicação nova.

## Regras obrigatórias

1. Preservar os arquivos originais.
2. Não importar código antigo diretamente para `src/`.
3. Não misturar migrations antigas com as novas.
4. Não utilizar dados antigos como dados reais do banco.
5. Migrar imagens e conteúdos somente após validar utilidade, direitos e qualidade.
6. Excluir o legado somente após auditoria completa e autorização explícita do responsável.
7. O legado não participa do build, do deploy nem do servidor de aplicação.
8. Qualquer acesso ao legado é leitura, salvo autorização específica de movimentação.

## Status atual

O site estático original ainda está na raiz do repositório, porque a movimentação poderia interromper a publicação atual na Netlify. O inventário documental está em `docs/00-project/LEGACY_INVENTORY.md`.

A pasta `legacy/site-antigo/` será o destino definitivo do snapshot histórico quando houver autorização e um ponto de corte seguro. Até lá, a raiz permanece como fonte da publicação atual.

## Estrutura prevista

```text
legacy/
├── README.md
├── site-antigo/
│   ├── html/
│   ├── css/
│   ├── js/
│   └── img/
├── documentos/
├── referencias/
└── inventario/
```

## Uso

- Consultar imagens, logotipos, textos e referências a partir deste arquivo.
- Não apagar, renomear ou sobrescrever conteúdo original sem registro e autorização.
- Ao migrar um ativo, copiar, validar e registrar a origem antes de usar no novo projeto.
- Manter esta pasta fora do `src/` e fora do bundle do Next.js.