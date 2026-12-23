# 校园网自动登录与断网重连守护脚本 (Srun Portal)

本项目是专为**深澜 (Srun) 校园网认证系统**（已在河北经贸大学完成适配）开发的自动登录及断网重连守护脚本。通过 Python 模拟浏览器登录协议，并利用 Linux Systemd 服务实现开机自启、网络状态监测和自动断网重连。

---

## 🌟 功能特性

1. **双重连通性检测（防误判）**：
   - 优先通过 HTTPS 请求访问 `https://www.baidu.com` 进行连网检测。
   - 若主站点发生故障，自动切换至备用检测地址 `https://www.qq.com`。
   - 采用 HTTPS 协议进行连网测试，能够百分百准确识别“被网关拦截重定向”与“真正联网成功”的区别。
2. **断网自动登录（静默守护）**：
   - 每 60 秒定期检测一次网络状态。若网络正常则保持静默，不占用 CPU 算力，不向网关发起任何请求。
   - 一旦检测到断网，自动唤醒并在一分钟内发起重新登录流程。
3. **适配开机时差（防挂起与无限重试）**：
   - 考虑到 Linux 主机启动速度可能快于路由器，在无法获取 IP 或网关无响应时，脚本不会退出，而是会在捕获异常后自动等待 10 秒并无限次重试，直到网关完成开机并登录成功。
   - 所有 HTTP 网络请求均配置了固定 `timeout=10`（10 秒超时限制），防止出现 TCP 套接字半开死锁导致脚本永久卡死的问题。
4. **缓冲等待机制**：
   - 在**获取 IP -> 获取 Token -> 本地加密 -> 登录 -> 查询计费状态**的每一步之间，均强制加入了 2 秒延时等待。这极大地减轻了网关设备处理高频连续请求的压力，彻底消除了由于数据库同步延迟引发的 `not_online_error` 报错。

---

## 📂 项目结构

```text
auto-login/
├── encryption/                 # 加密核心算法模块
│   ├── srun_base64.py          # 深澜定制 Base64 编码
│   ├── srun_md5.py             # 密码 HMAC-MD5 哈希
│   ├── srun_sha1.py            # Checksum SHA1 校验和
│   └── srun_xencode.py         # 核心 XEncode (XXTEA) 混淆加密
├── .gitignore                  # Git 忽略文件（防止 Pycache 上传）
├── campus-login.service        # Systemd 开机自启服务配置文件
├── local_index.py              # 单次运行脚本（适用于 Crontab 等定时任务）
├── jxnu_wifi.py                # 主守护脚本（配置了硬编码凭据与重连逻辑）
└── campus_login.lua            # 独立轻量 Lua 脚本（专为 OpenWrt 等嵌入式路由系统设计）
```

---

## 🚀 部署与使用

### 0. 使用前准备
1. **填写账号密码**：打开你要使用的脚本，把 `YOUR_USERNAME` 和 `YOUR_PASSWORD` 换成自己的校园网学号和密码：
   - 守护进程版：`jxnu_wifi.py`（文件末尾 `if __name__ == '__main__':` 处）
   - 定时任务版：`local_index.py`（文件末尾 `if __name__ == '__main__':` 处）
   - OpenWrt Lua 版：`campus_login.lua`（文件头部配置区）
2. **安装依赖**：
   - Python 版需安装 `requests`：`pip install requests`
   - OpenWrt Lua 版零外部依赖，直接使用

### 1. 本地手动测试运行
在克隆有 Python3 及安装有 `requests` 库的环境下，直接执行以下命令启动守护进程：
```bash
python3 jxnu_wifi.py
```
*提示：使用 `Ctrl + C` 可以手动终止脚本运行。*

### 2. 在 Linux (如 Ubuntu 20.04) 上部署开机自启与后台运行
项目根目录下提供了适配好的 Systemd 配置文件 `campus-login.service`。

1. **将服务配置文件复制到系统服务目录**：
   ```bash
   sudo cp campus-login.service /etc/systemd/system/
   ```
2. **重新加载系统服务配置文件**：
   ```bash
   sudo systemctl daemon-reload
   ```
3. **设置开机自动启动该服务**：
   ```bash
   sudo systemctl enable campus-login.service
   ```
4. **立即启动该服务**：
   ```bash
   sudo systemctl start campus-login.service
   ```

### 3. 配置为 Linux Crontab 定时任务（单次执行版）
如果你不希望使用 Systemd 后台守护进程，也可以选择使用系统自带的 `cron` 定时任务来定期检测网络并执行登录（例如每分钟检测一次）：

1. 打开当前用户的 Crontab 配置文件：
   ```bash
   crontab -e
   ```
2. 在文件末尾添加以下配置（请将路径替换为你的实际项目路径）：
   ```cron
   * * * * * /usr/bin/python3 /path/to/auto-login/local_index.py >> /path/to/auto-login/cron_login.log 2>&1
   ```
3. 保存并退出。此后系统会每分钟自动运行一次 `local_index.py`。若网络正常则脚本会立即退出，若检测到网络中断则会自动进行登录。

### 4. 在 Windows 上部署开机自启（开机无需登录，后台静默运行）

如果你想在 Windows 电脑上实现开机就进行自动检测与登录（例如处于锁屏界面时，无需用户输入密码登录 Windows），可以使用编译好的独立可执行程序，配合 **Windows 任务计划程序 (Task Scheduler)** 实现系统级启动。

#### 1) 打包为独立的 `.exe` 可执行文件
你可以使用 `PyInstaller` 将 Python 脚本打包为不依赖 Python 环境的独立 `.exe` 文件（二进制打包产物已被 `.gitignore` 忽略，以保持仓库整洁）。

* **打包守护进程版（无控制台黑窗口）**：
  ```bash
  pyinstaller -F -w jxnu_wifi.py
  pyinstaller -F -w local_index.py
  ```
* **打包调试版（有控制台黑窗口，方便观察实时日志）**：
  ```bash
  pyinstaller -F -n jxnu_wifi_debug jxnu_wifi.py
  pyinstaller -F -n local_index_debug local_index.py
  ```
编译完成后的程序会生成在 `dist/` 目录下。

#### 2) 配置 Windows 任务计划程序实现开机自启
以管理员身份打开终端（cmd/PowerShell），执行以下命令可**一键创建**开机启动任务（运行在最高权限的 `SYSTEM` 账户下，无需人工登录）：

```cmd
schtasks /create /tn "SrunAutoLogin" /tr "\"C:\path\to\auto-login\dist\jxnu_wifi.exe\"" /sc onstart /ru "SYSTEM" /rl HIGHEST
```

*若想在图形界面中手动配置：*
1. 按下 `Win + R` 键，输入 `taskschd.msc`，右键选择 **“以管理员身份运行”** 打开任务计划程序。
2. 右侧操作栏点击 **“创建任务...”**。
3. **「常规」** 选项卡：名称设为 `SrunAutoLogin`，安全选项中点击 **“更改用户或组...”** 并输入 `SYSTEM`，检查名称并确定。勾选 **“使用最高权限运行”**。
4. **「触发器」** 选项卡：新建触发器，“开始任务”设为 **“在启动时”**。
5. **「操作」** 选项卡：新建操作，选择“启动程序”，“程序或脚本”选择 `dist/jxnu_wifi.exe`，**“起始于(可选)”** 必须填入该 exe 所在的绝对目录（例如 `C:\path\to\auto-login\dist`）。
6. **「条件」** 选项卡：**取消勾选** “只有在计算机使用交流电源时才启动此任务”。
7. **「设置」** 选项卡：勾选 “如果任务失败，重新启动每隔” 并设为 `1 分钟`；**取消勾选** “如果任务运行时间超过以下时间，请停止任务”。
8. 点击“确定”保存任务。

### 5. 在 OpenWrt (ImmortalWrt / LEDE) 上部署 (极简 Lua 版)

针对路由器（如斐讯 K2 等仅有 16MB 闪存、无法运行 Python 环境的嵌入式设备），项目提供了纯 Lua 实现的版本 `campus_login.lua`。
该脚本**零外部库依赖**，用纯 Lua 重写了定制 Base64、XXTEA (XEncode)、HMAC-MD5、SHA1 等所有算法，且体积仅为 **15KB** 左右，且内置了 `wget -4`（仅使用 IPv4）以及静默诊断输出等优化，完美适应各类精简版 OpenWrt 固件。

#### 1) 配置脚本中的账号凭据
打开 `campus_login.lua`，修改位于文件头部的参数配置（`username`、`password`）。

#### 2) 将脚本上传至路由器
在你的 Windows 电脑终端中运行以下命令，将本地修改好的脚本安全上传到路由器的 `/etc/` 目录中：
```powershell
ssh root@192.168.1.1 "cat > /etc/campus_login.lua" < campus_login.lua
```

#### 3) 配置开机与网线插拔自启 (Hotplug 触发)
在路由器 SSH 中，创建一个热插拔事件触发脚本，当 `wan` 接口联网启动（`ifup`）时自动触发登录：
```bash
cat << 'EOF' > /etc/hotplug.d/iface/99-srun-autologin
#!/bin/sh
if [ "$ACTION" = "ifup" ] && [ "$INTERFACE" = "wan" ]; then
    /usr/bin/lua /etc/campus_login.lua > /dev/null 2>&1
fi
EOF
chmod +x /etc/hotplug.d/iface/99-srun-autologin
```

#### 4) 配置断网自动检测与重连 (Cron 定时任务)
让路由器定期自动检测网络，一旦检测到掉线就自动重连：

* **方案一：每分钟检测一次（标准推荐）**：
  ```bash
  # 将检测计划任务追加写入系统的 crontabs 中
  echo "* * * * * /usr/bin/lua /etc/campus_login.lua > /dev/null 2>&1" >> /etc/crontabs/root

  # 重启 cron 定时任务服务使之生效
  /etc/init.d/cron restart
  ```

* **方案二：每 30 秒检测一次（高频毫秒级守护）**：
  *由于标准 Linux Cron 最小时间单位为 1 分钟，可以通过结合 `sleep 30` 组合两条定时任务实现每 30 秒高频检测：*
  ```bash
  # 追加两条定时任务（第二条延迟 30 秒触发）
  echo "* * * * * /usr/bin/lua /etc/campus_login.lua > /dev/null 2>&1" >> /etc/crontabs/root
  echo "* * * * * sleep 30 && /usr/bin/lua /etc/campus_login.lua > /dev/null 2>&1" >> /etc/crontabs/root

  # 重启 cron 服务使之生效
  /etc/init.d/cron restart
  ```

---

## 📊 服务管理与日志查看

部署为 Systemd 服务后，你可以通过以下常用命令进行管理：

* **查看服务后台运行状态**（可以看到内存和 CPU 占用）：
  ```bash
  sudo systemctl status campus-login.service
  ```
* **查看实时运行日志**（可查看 IP 获取、Token 加密、网关响应等详细过程）：
  ```bash
  sudo journalctl -u campus-login.service -f -n 50
  ```
* **重启登录服务**：
  ```bash
  sudo systemctl restart campus-login.service
  ```
* **停止服务**（停止后断网不会再自动连接）：
  ```bash
  sudo systemctl stop campus-login.service
  ```

---

## 🔒 安全说明
本仓库不含任何真实账号密码，仅供学习与部署参考。
填写个人校园网学号与密码后，**请勿将修改后的脚本或打包产物推送到公开仓库**，以防个人敏感信息泄露！
