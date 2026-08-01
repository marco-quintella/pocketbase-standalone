# PocketBase — binário oficial pinado.
#
# Não existe imagem oficial do PocketBase; as comunitárias (muchobien,
# coollabsio) estão defasadas (~0.17-0.23 vs 0.39 atual). Baixamos o binário
# oficial do release GitHub — sempre na versão atual.
#
# Pra atualizar: bump PB_VERSION e re-deploy.
FROM alpine:3.21

ARG PB_VERSION=0.39.10

# Arch detectada em runtime (não usar ARG TARGETARCH: fica vazio no Railway,
# que não usa buildx multi-arch → URL linux_.zip → 404 no build).
# Sem VOLUME no Dockerfile: o Railway monta /pb_data via volume do serviço;
# declarar VOLUME aqui conflita com o mount do Railway.
RUN apk add --no-cache ca-certificates wget unzip \
  && if [ "$(uname -m)" = "x86_64" ]; then PB_ARCH="amd64"; elif [ "$(uname -m)" = "aarch64" ]; then PB_ARCH="arm64"; else echo "unsupported arch"; exit 1; fi \
  && wget -q "https://github.com/pocketbase/pocketbase/releases/download/v${PB_VERSION}/pocketbase_${PB_VERSION}_linux_${PB_ARCH}.zip" -O /tmp/pb.zip \
  && unzip -q /tmp/pb.zip -d /app \
  && rm /tmp/pb.zip \
  && chmod +x /app/pocketbase \
  && mkdir -p /pb_data

# EXPOSE documental — o Railway roteia pela env var PORT (não pelo EXPOSE)
EXPOSE 8090

COPY entrypoint.sh /entrypoint.sh
RUN chmod 755 /entrypoint.sh

# Roda como ROOT de propósito: volumes externos (Railway/Docker) são montados
# com dono root, e o PocketBase (binário Go estático) não precisa de non-root.
# Com USER não-root, o volume /pb_data fica sem permissão de escrita →
# "unable to open database file" na primeira subida.

ENTRYPOINT ["/entrypoint.sh"]
