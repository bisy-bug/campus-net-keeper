# 更新日志

## v1.0.0 — 2026-12-20

首个公开版本。

### 功能

- 后台每 5 秒探测一次外网（单次超时 3 秒），掉线后自动调用 Dr.COM eportal `/eportal/portal/login` 重新认证，一般 3～8 秒内恢复
- 登录失败按 30 → 60 → 120 → 300 秒退避；「门户显示在线但外网不通」连续 2 次也会尝试重新登录
- 图形配置页面（tkinter）：账号 / 密码 / 认证门户、状态卡片（后台监控 / 认证门户 / 外网）、最近日志、立即检测、打开日志、开机自启开关
- 自动探测认证门户：未认证时从 HTTP 劫持跳转（302 / JS / meta refresh）抓取门户地址；在线时扫描默认网关与 DNS 上的 Dr.COM 门户；支持 `主机` 与 `主机:端口`
- 密码用 Windows DPAPI 加密保存在本机 `config.json`；日志写入 `keeper.log`（自动轮转）
- 一键安装：复制到 `%USERPROFILE%\campus-net-keeper`，创建桌面图标与开机自启
- 命令行子命令：`gui` / `setup` / `detect` / `status` / `login` / `watch` / `install`
