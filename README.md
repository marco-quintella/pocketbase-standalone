# 🗄️ PocketBase standalone

[PocketBase](https://pocketbase.io) — backend open source em um binário só: banco SQLite embutido, auth, storage de arquivos, API REST + admin UI em `/_/`. Deploy no Railway em ~2min.

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/pocketbase-standalone)

> **Nota:** publicado no marketplace — [railway.com/deploy/pocketbase-standalone](https://railway.com/deploy/pocketbase-standalone)

## Stack

- **PocketBase 0.39** — binário oficial pinado (Dockerfile baixa do release GitHub, multi-arch amd64/arm64)
- **SQLite** embutido — zero configuração de banco
- **Storage local** — uploads em `/pb_data`

## O que vem configurado

- ✅ Dockerfile multi-arch com binário oficial (v0.39.10) — não depende de imagem comunitária defasada
- ✅ Entrypoint cria **superuser automático** via `PB_ADMIN_EMAIL`/`PB_ADMIN_PASSWORD` (idempotente)
- ✅ Healthcheck em `/api/health` (endpoint nativo do PocketBase)
- ✅ Volume `/pb_data` documentado — **obrigatório** pro SQLite + uploads sobreviverem a redeploys

## Variáveis de ambiente

| Nome | Obrigatória | Descrição |
|------|-------------|-----------|
| `PORT` | ✅ Sim | `8090` — o Railway roteia healthcheck/tráfego por essa env var (EXPOSE não é usado) |
| `PB_ADMIN_EMAIL` | Não | Email do superuser — criado automaticamente na primeira subida |
| `PB_ADMIN_PASSWORD` | Não | Senha do superuser (mín. 10 chars). **Sem essas vars, crie o admin pela UI em `/_/`** |

> ⚠️ **Volume obrigatório:** adicione um volume montado em `/pb_data` no serviço (Railway → service → Volumes). Sem ele, SQLite + uploads são apagados a cada redeploy.

## Como funciona

1. Dockerfile baixa `pocketbase_0.39.10_linux_<arch>.zip` do release oficial (build ~30s)
2. Entrypoint: cria superuser se `PB_ADMIN_*` setadas → sobe o servidor em `$PORT`
3. API em `/api/*`, admin UI em `/_/`, healthcheck `/api/health`

## Como fazer deploy

1. Clique no botão **Deploy on Railway**
2. No wizard: `PORT=8090` (default), opcionalmente `PB_ADMIN_EMAIL`/`PB_ADMIN_PASSWORD`
3. **Adicione um volume** em `/pb_data` (Settings → Volumes)
4. Acesse a URL gerada — admin em `https://<seu-app>.up.railway.app/_/`

### Setup local

```bash
docker build -t pocketbase .
docker run -p 8090:8090 -v $(pwd)/pb_data:/pb_data \
  -e PB_ADMIN_EMAIL=admin@example.com -e PB_ADMIN_PASSWORD=change-me-123 pocketbase
# → http://localhost:8090/_/
```

## Custo estimado no Railway

| Serviço | Tier | Custo/mês |
|---|---|---|
| PocketBase (container) | Hobby (crédito $5 inclusos) | $0 com trial |
| Volume (1GB) | Incluído no tier | $0 |
| **Total** | | **$0** até bater limites do trial |

## Atualizando o PocketBase

1. Veja a última versão em https://github.com/pocketbase/pocketbase/releases
2. Edite `PB_VERSION` no `Dockerfile`
3. Re-deploy

## Links úteis

- [Documentação](https://pocketbase.io/docs) · [GitHub](https://github.com/pocketbase/pocketbase) · [Discord](https://discord.gg/W9G6yz5ryT)

## Licença

MIT (PocketBase)
