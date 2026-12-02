# 在 NixOS 上启用多网关

每台 NixOS 网关可以独立启用 `services.dualGateway.enable`，并导入同一份网关清单。启用前填写本机的 `nodeName` 和 `wanInterface`。本机提供热点时，再填写热点网口、NetworkManager 连接名和热点网段。

## 网关清单和 Clash Verge

所有机器共用 [网关清单](nixos/gateways.nix)。启用模块后，在 Clash Verge 中分别导入以下三份本地配置，并在「配置」页直接切换。

| 配置文件 | 本机 SOCKS 端口 |
| --- | --- |
| `/etc/dual-gateway/Tailscale-k80pro.yaml` | `18580` |
| `/etc/dual-gateway/Tailscale-um750l.yaml` | `18581` |
| `/etc/dual-gateway/Tailscale-em680.yaml` | `18582` |

同一出口在各机上生成相同的 YAML。三份配置各自连接本机的 Mihomo 出站，本机对应的配置也会生成。日常选择可用的远端出口。首次导入时按表中的文件名命名，原先导入的合并配置可在切换成功后移除。

Clash Verge 可以继续用系统已有的软件包。后台出站使用 flake 已锁定的 unstable Mihomo。原有 `VPS-Ordinary` 订阅单独保留。选中 `VPS-Ordinary` 时，收到的 Exit Node 流量进入 Clash TUN，由普通规则决定国内直连或国外走 VPS。选中 Tailscale 出站配置时，才排除 `tailscale0` 入站，让收到的 Exit Node 流量从实体上联网口发出，避免网关互选时回环。跨网互访继续由原生 Tailscale 子网路由处理。

## 每台机器的配置

1. 核对本机上联网口。作为互联网出口即可启用模块。有热点的主机使用 NetworkManager IPv4 共享模式，填写自己的热点配置，并把热点网段加入共用清单。
2. 在本机创建 `/var/lib/dual-gateway/exits.json`，权限设为 `0600`。键是清单里的网关名，值是该网关原生 Tailscale 的地址。未填地址时，对应 YAML 仍会生成，出站服务会跳过启动。
3. 启用模块并构建新配置，登录原生 Tailscale，在管理台批准本机出口。配置了热点的主机单独批准热点子网，并让热点重连一次以加载转发规则。若先构建后登录，可用 `sudo systemctl restart tailscaled-set.service` 重新应用发布参数。
4. 各个 Mihomo 出站第一次启动需要授权。可以通过 `sudo journalctl -fu dual-gateway-exit-k80pro.service` 查看登录提示，也可以设置 `services.dualGateway.authKeyFile` 指向仅 root 可读的本机密钥文件。如果运行后才补上地址，用 `sudo systemctl restart dual-gateway-exit-名称.service` 启动对应出站，服务名中的名称用小写。

要从电脑选择 k80pro 出网，请先让手机发布 Tailscale Exit Node 并在管理台批准，再把该节点的实际 Tailscale 地址写入本机的地址文件。清单里的 k80pro 热点网段是当前实测的 `10.216.231.0/24`。发布手机热点的子网路由前，请核对手机实际分配的网段。

从旧版本升级时，将本机 `exits.json` 中原来首字母和 Pro 大写的手机键改为 `k80pro`，保留对应地址。旧的 `UM750L` 和 `EM680` 地址键仍可读取。

地址文件示例使用占位地址。实际地址、订阅链接、授权密钥和 Tailscale 状态保存在各机器上。

```json
{
  "k80pro": "100.64.0.10",
  "um750l": "100.64.0.11",
  "em680": "100.64.0.12"
}
```

## EM680 出口

需要用 `em680` 出网的 NixOS 主机各自在本机 `exits.json` 填写该 Tailscale 出口的地址，通过本机 `18582` 端口连接。Mihomo 出站身份由各客户端独立加入 Tailnet。

## 验收

- 比较各机上同一出口的 Clash Verge YAML 校验值，并逐份验证选择对端后的公网出口。
- 从另一台网关访问本机热点里的设备，确认串流等局域网连接经过子网路由。
- 临时选择自己，检查出口流量从本机上联网口发出，随后切回远端。跨热点 IPv4、IPv6 和 DNS 都按实际网络单独验证。
