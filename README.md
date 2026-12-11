# DERPer

基于 [Tailscale 官方源码](https://github.com/tailscale/tailscale/tree/main/cmd/derper) 构建的 DERP 容器镜像。

以下使用 Podman 部署，通过 Headscale（v0.24.0 及以上）的 `/verify` 接口验证客户端。此配置在鉴权请求失败时拒绝新连接。

注意：`.crt`、`.key` 文件名需与 `--hostname` 一致。

```bash
set -e
mkdir -p ./state
podman run -d --name derper \
  --pull=always \
  -p 443:443/tcp \
  -p 3478:3478/udp \
  -v ./state:/var/lib/derper \
  -v /path/to/fullchain.pem:/cert/derp.example.com.crt:ro,Z \
  -v /path/to/privkey.pem:/cert/derp.example.com.key:ro,Z \
  ghcr.io/bbooxx/derper:latest \
  --hostname=derp.example.com \
  --certmode=manual \
  --certdir=/cert \
  --http-port=-1 \
  --verify-client-url=https://hs.example.com/verify \
  --verify-client-url-fail-open=false
```

其他鉴权方式和启动参数见 [derper 上游文档](https://github.com/tailscale/tailscale/blob/main/cmd/derper/README.md)。
