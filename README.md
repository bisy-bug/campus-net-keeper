# 校园网自动重连（campus-net-keeper）

[![license](https://img.shields.io/github/license/bisy-bug/campus-net-keeper)](LICENSE)
![platform](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078D6)
![python](https://img.shields.io/badge/python-3.8%2B-3776AB)

Dr.COM eportal 校园网自动保活小工具：**掉线后自动用保存的账号密码重新认证**。Windows 10 / 11，单文件 Python 程序（标准库 + tkinter，无第三方依赖）。

- 每 5 秒探测一次外网，掉线后一般 **3～8 秒**内自动重新登录（快速重连模式）
- 按学校门户登录页的规则拼账号：支持运营商后缀（如中国联通 `@unicomn`、电信 `@telecomn`、移动 `@cmccn`，校园网留空）
- 图形配置页面：填写账号密码、自动探测认证门户、查看状态与日志、开关开机自启
- 密码用 Windows DPAPI 加密保存在本机 `config.json`，仅当前 Windows 用户可解密，不上传
- 自动探测认证门户地址：适配不同学校的门户 IP / 域名，支持 `主机` 或 `主机:端口`

> 适用：使用 **Dr.COM eportal**（城市热点 / 哆点）网页认证的校园网，默认认证门户 `10.1.1.1`。
> 锐捷、华为、H3C、深澜、iNode、PPPoE 拨号等其他认证系统不适用。

## 30 秒上手

1. 电脑需要有 Python 3（[python.org](https://www.python.org/downloads/) 下载；安装时勾选 *Add python.exe to PATH*）。
2. 下载本仓库（`git clone`，或右上角 **Code → Download ZIP** 解压），双击 **`install.bat`**。
   程序会复制到 `C:\Users\<你的用户名>\campus-net-keeper`，并创建：
   - 桌面图标「校园网自动重连」
   - 开机自启（登录 Windows 后自动在后台运行）
3. 在弹出的配置页面填写：
   - **校园网账号**：登录页里填的学号 / 账号（只填账号本身）
   - **校园网密码**：校园网登录密码
   - **运营商后缀**：按登录页「运营商」下拉框选择对应后缀：中国联通 `@unicomn`、中国电信 `@telecomn`、中国移动 `@cmccn`；选「校园网」则留空
   - **认证门户**：默认 `10.1.1.1`，一般不用改；其他学校见下文「自动探测门户地址」
   - 点击「保存并启动监控」

也可以不安装，命令行直接用：

```powershell
python keepnet.py setup    # 命令行录入账号密码（输入密码不回显）
python keepnet.py watch    # 后台监控，掉线自动登录
```

## 自动探测门户地址

配置页「认证门户」右侧有「自动探测」按钮：

1. **未登录 / 掉线时**（浏览器弹出校园网认证页）：程序用不跟随跳转的方式访问几个常用 HTTP 探测地址（百度、小米、微软、Google、Apple），从 `302 Location` 或劫持页里的 `location.href` / meta refresh / Dr.COM 跳转链接中抓出门户 `主机[:端口]`；
2. **当前已在线**：读取 `ipconfig /all` 的默认网关和 DNS 服务器，逐一检查是否运行 Dr.COM 门户；
3. 都没找到时会提示在掉线弹出认证页时再试，或手动填写地址栏里的 IP / 域名（支持 `http://host:port/...` 写法）。

命令行同样可用：`python keepnet.py detect`。

## 命令行

| 命令 | 作用 |
|------|------|
| `python keepnet.py gui` | 打开图形配置页面 |
| `python keepnet.py setup` | 命令行录入账号密码（DPAPI 加密保存） |
| `python keepnet.py detect` | 自动探测认证门户地址 |
| `python keepnet.py status` | 查看门户 / 外网 / 后台监控状态 |
| `python keepnet.py login` | 立即执行一次登录 |
| `python keepnet.py watch` | 后台监控，掉线自动登录 |
| `python keepnet.py install` | 安装到用户目录并创建桌面 / 开机自启快捷方式 |

## 工作原理

- 后台每 5 秒请求一次外网连通性探测地址（`generate_204` / `connecttest.txt`）；不通时查询门户 `/drcom/chkstatus`，确认掉线即自动登录：优先调用门户登录页实际使用的 `/drcom/login`（账号 = 账号 + 运营商后缀，参数 `DDDDD` / `upass` / `0MKKey` 等），没有该接口的学校自动回退到新版 `/eportal/portal/login`。
- 探测单次超时 3 秒；登录失败按 30 秒 → 60 秒 → 120 秒 → 300 秒退避，连续失败 3 次在日志里提示检查密码、账号锁定或他处登录超限。
- 「门户显示在线但外网不通」连续 2 次也会尝试重新登录。
- 运行日志写入 `keeper.log`（自动轮转）；`config.json`、`keeper.log` 只保存在本机，已在 `.gitignore` 中忽略。

## 文件说明

| 文件 | 说明 |
|------|------|
| `keepnet.py` | 单文件程序（后台监控 + 配置页面 + 安装 + 自动探测） |
| `icon.ico` | 桌面 / 启动快捷方式图标 |
| `install.bat` | 一键安装脚本（复制到用户目录并创建快捷方式） |
| `README.md` | 本说明 |
| `CHANGELOG.md` | 更新日志 |
| `config.json` / `keeper.log` | 运行后生成于安装目录（仅本机，不提交） |

## 常见问题

- **日志出现「账号密码错误」或 `ldap auth error`**：先核对「运营商后缀」是否与登录页选的运营商一致（如联通 `@unicomn`），再在配置页面重新输入密码并保存（改过校园网密码后需重填）。
- **同一账号在其他设备登录**：可能互相挤下线，本工具会在被挤掉后自动重登。
- **其他学校能不能用**：也是 Dr.COM eportal 网页认证的学校，改「认证门户」和「运营商后缀」后一般可用（本工具同时支持 `/drcom/login` 与 `/eportal/portal/login` 两种登录接口）；若对方使用 MD5 密码、验证码等特殊方式，需要调整 `keepnet.py` 中 `do_login()` 的登录参数。
- **「自动探测」提示在线探测不到**：先断开或注销校园网，等浏览器弹出认证页时再点「自动探测」。
- **开机自启失效**：在配置页面底部重新勾选「登录 Windows 时自动启动监控」。
- **卸载**：在任务管理器结束 `pythonw.exe`，删除 `C:\Users\<你的用户名>\campus-net-keeper` 文件夹，再删除桌面「校园网自动重连」和「启动」文件夹里的 `CampusNetKeeper.lnk`。

## License

[MIT](LICENSE)
