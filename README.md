# WMS InvenTree

Sistema de gestão de armazém (WMS) construído sobre o **InvenTree**, com plugin Django dedicado, PWA mobile-first para coletores de dados (20 operadores) e middleware FastAPI para integração com ERP.

## Estrutura do Projeto

```text
wms-inventree/
├── .agents/
│   └── rules/
│       └── wms-rules.md    # Regras fixas carregadas automaticamente pelo Antigravity
├── docker-compose.yml      # InvenTree + Worker + Postgres + Redis + Caddy + ERP Bridge + PWA
├── Caddyfile               # Proxy reverso unificado (InvenTree, ERP Bridge e PWA)
├── .env.example            # Modelo de variáveis de ambiente
├── plugin_wms/             # Plugin Django para o InvenTree
├── pwa_coletor/            # App PWA mobile-first (React + Vite + TS + Tailwind)
└── erp_bridge/             # Middleware FastAPI para falar com o ERP
```

## Rotas via Caddy (Proxy Unificado)

| Prefixo | Destino | Descrição |
| :--- | :--- | :--- |
| `/coletor/*` | `pwa_coletor` | Interface mobile-first dos operadores |
| `/bridge/*` | `erp_bridge` | Middleware FastAPI (webhooks e sincronização ERP) |
| `/*` | `inventree-server` | InvenTree UI, API (`/api/`) e Plugin (`/plugin/wms/`) |

## Como Iniciar

1. Copie o arquivo de ambiente e ajuste as senhas:
   ```bash
   cp .env.example .env
   ```

2. Suba o stack completo com Docker Compose:
   ```bash
   docker compose up -d --build
   ```

3. Acesse:
   - **InvenTree**: `http://localhost:8080`
   - **PWA Coletor**: `http://localhost:8080/coletor/`
   - **ERP Bridge (Docs)**: `http://localhost:8080/bridge/docs`

## Documentação Completa

- **[Manual do Usuário (Operadores, Conferentes e Líderes)](docs/MANUAL_USUARIO_WMS.md)** — guia passo a passo de todas as 12 telas do Coletor PWA, Painel de TV e impressoras Zebra.
- **[Manual Completo de Integração ERP](docs/MANUAL_INTEGRACAO_ERP.md)** — contrato REST `/bridge/erp/v1/`, autenticação, JSON/CSV/XML, Push vs Pull/Outbox e homologação.
- **[Especificação Técnica para a Sisrev Informática (SISREV WIN)](docs/ESPECIFICACAO_SISREV_WIN.md)** — documento pronto para envio à equipe do ERP SISREV WIN.
- **[Documentação Técnica do Sistema WMS](docs/DOCUMENTACAO_SISTEMA_WMS.md)** — arquitetura dos 8 containers, modelo de dados, mapa de APIs, RBAC, Zebra S4M/2844, backups e deploy em produção.
- **[Manual de Deploy na Hostinger VPS KVM 4 (Recomendado)](docs/MANUAL_DEPLOY_HOSTINGER_KVM4.md)** — passo a passo completo para produção na Hostinger KVM 4 (16 GB RAM) com HTTPS automático, Docker Compose, backups e Tailscale para Zebra S4M/2844.
- **[Manual de Deploy na Shard Cloud & Dimensionamento (20+ Operadores)](docs/MANUAL_DEPLOY_SHARD_CLOUD.md)** — referência alternativa para PaaS e tabela de dimensionamento.

## Desenvolvimento Local dos Módulos

- **PWA Coletor**:
  ```bash
  cd pwa_coletor
  npm install
  npm run dev
  ```
- **ERP Bridge**:
  ```bash
  cd erp_bridge
  python -m venv .venv
  pip install -r requirements.txt
  uvicorn app.main:app --reload --port 8001
  ```
- **Plugin WMS**:
  Montado em `/home/inventree/data/plugins/plugin_wms` no container do InvenTree. Para instalar em modo editável dentro do container ou via `plugins.txt`, consulte `plugin_wms/README.md`.
