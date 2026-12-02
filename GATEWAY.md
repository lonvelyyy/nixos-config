# 在 NixOS 上启用多网关

UM750L 已导入共用模块和网关清单。模块默认关闭，可以先完成本机准备，再在主机配置里打开 `services.dualGateway.enable`。

## 网关清单和 Clash Verge

所有机器共用 [网关清单](nixos/gateways.nix)。启用模块后，在每台 NixOS 机器的 Clash Verge 中导入 `/etc/dual-gateway/clash-verge.yaml`。同一份清单会生成相同的 YAML。每个名称对应同一个本机 SOCKS 端口，端口后面始终使用独立的 Mihomo Tailscale 出站。本机名称也保留在选择列表里。启用 TUN 前，选择实际要使用的远端网关。

Clash Verge 可以继续用系统已有的软件包。后台出站使用 flake 已锁定的 unstable Mihomo。原有 `VPS-Ordinary` 订阅单独保留。选中 `VPS-Ordinary` 时，收到的 Exit Node 流量进入 Clash TUN，由普通规则决定国内直连或国外走 VPS。选中 Tailscale 出站配置时，才排除 `tailscale0` 入站，让收到的 Exit Node 流量从实体上联网口发出，避免网关互选时回环。跨网互访继续由原生 Tailscale 子网路由处理。

## 每台机器的配置

1. 核对本机上联网口、热点网口和 NetworkManager 热点连接名。使用 IPv4 共享模式，给热点分配本机专用的网段。新网段也要加到共用清单。
2. 在本机创建 `/var/lib/dual-gateway/exits.json`，权限设为 `0600`。键是清单里的网关名，值是该网关原生 Tailscale 的地址。未填地址的候选仍显示在菜单中，对应的出站服务会跳过启动。
3. 启用模块并构建新配置，登录原生 Tailscale，在管理台批准这台机器的 Exit Node 和热点子网。若先构建后登录，可用 `sudo systemctl restart tailscaled-set.service` 重新应用发布参数。让 NetworkManager 热点重连一次，加载允许对端访问热点子网的规则。
4. 各个 Mihomo 出站第一次启动需要授权。可以通过 `sudo journalctl -fu dual-gateway-exit-k80pro.service` 查看登录提示，也可以设置 `services.dualGateway.authKeyFile` 指向仅 root 可读的本机密钥文件。如果运行后才补上地址，用 `sudo systemctl restart dual-gateway-exit-名称.service` 启动对应出站，服务名中的名称用小写。

要从电脑选择 k80pro 出网，请先让手机发布 Tailscale Exit Node 并在管理台批准，再把该节点的实际 Tailscale 地址写入本机的地址文件。清单里的 k80pro 热点网段是当前实测的 `10.216.231.0/24`。发布手机热点的子网路由前，请核对手机实际分配的网段。

从旧版本升级时，将本机 `exits.json` 中原来首字母和 Pro 大写的手机键改为 `k80pro`，保留对应地址，然后重新导入生成的 Clash Verge YAML。

地址文件示例使用占位地址。实际地址、订阅链接、授权密钥和 Tailscale 状态保存在各机器上。

```json
{
  "k80pro": "100.64.0.10",
  "UM750L": "100.64.0.11",
  "EM680": "100.64.0.12"
}
```

## EM680 出口

共用清单已包含 `EM680`，对应本机 SOCKS 端口 `18582`。使用 EM680 的 Linux Tailscale 节点作为出口。在该节点发布并获批后，把它的实际 Tailscale 地址填入每台使用该出口的 NixOS 主机的 `exits.json`，再在 Clash Verge 的 `Tailscale-Egress` 组选择 `EM680`。启用热点时，将实际网段加入清单并批准相应子网路由。

## 验收

- 检查每台机器导出的 Clash Verge YAML 校验值是否相同，并验证选择对端后的公网出口。
- 从另一台网关访问本机热点里的设备，确认串流等局域网连接经过子网路由。
- 临时选择自己，检查出口流量从本机上联网口发出，随后切回远端。跨热点 IPv4、IPv6 和 DNS 都按实际网络单独验证。
