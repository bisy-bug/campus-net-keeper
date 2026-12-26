# 更新日志

## v1.0.1 — 2026-12-26

### 修复

- 修复掉线后自动登录被门户拒绝（返回「账号或密码错误 / ldap auth error」）的问题：改为调用门户登录页实际使用的 `/drcom/login` 接口（参数 `DDDDD`、`upass`、`0MKKey` 等），登录账号按门户要求拼接运营商后缀；没有该接口的学校自动回退到 `/eportal/portal/login`
- 配置页新增「运营商后缀」一栏（中国联通 `@unicomn`、中国电信 `@telecomn`、中国移动 `@cmccn`，校园网留空）；`setup` 新增 `--suffix` 参数；`status` 显示当前运营商后缀
- 登录失败日志提示同时检查运营商后缀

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
