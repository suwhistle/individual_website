# 本地网站总控台：安装与使用

## 能做什么

总控台运行在 http://127.0.0.1:9600/，用于统一启动、停止、查看状态和打开本地网站。个人网站固定使用 http://127.0.0.1:4174/。

本仓库保存了本次配置所需的全部可复现内容：

- 个人网站本地服务器及 4174 固定端口
- Windows 计划任务按需启动
- 总控台对 Windows/WSL 端口和计划任务的识别补丁
- 点击“启动”后等待端口并自动打开网站
- 正确的“运行中 / 已停止”状态
- 桌面和开始菜单快捷方式
- 不设置开机自启动

## 一键配置

用普通 PowerShell 打开仓库目录并运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\local-control\setup.ps1
```

可选参数示例：

```powershell
.\tools\local-control\setup.ps1 `
  -LocalOpsRoot E:\projects\fork\local-ops `
  -NodePath D:\Nodejs\node.exe `
  -WslDistro Ubuntu
```

脚本会：

1. 安装网站依赖并构建 `dist`。
2. 获取或检查上游 `local-ops`。
3. 应用 `local-ops-windows.patch`。
4. 注册 `LocalOps Console`、`LocalOps Launcher` 和 `LocalOps-IndividualWebsite` 三个无触发器任务。
5. 向总控台配置写入“个人网站”卡片。
6. 创建“本地网站总控台”快捷方式。

## 日常使用

1. 双击“本地网站总控台”。
2. 点击“个人网站”的“启动”。
3. 等待页面自动打开。
4. 需要关闭网站时点击卡片的“停止”。

电脑重启后网站和总控台都不会自行启动；重复上面的操作即可。

## 添加其他网站

在总控台点击“添加服务”，填写：

- 名称：便于识别的网站名称
- 工作目录：项目目录的 WSL 路径，如 `/mnt/e/projects/example`
- 启动命令：项目真实启动命令
- 端口：网站实际监听端口

普通静态网站可使用 `python3 -m http.server 8080 --bind 127.0.0.1`。Vite、Next.js 等项目应使用项目自己的启动命令，并确保配置端口与实际端口一致。

## 故障排查

- 总控台打不开：运行 `tools/local-control/open-console.ps1`，等待 9600 就绪。
- 网站显示等待端口：先确认 http://127.0.0.1:4174/ 是否可访问，再点击“刷新状态”。
- 4174 被占用：先用总控台停止个人网站；不要直接启动第二份服务器。
- 网站源码更新后：运行 `npm run build`，再停止并重新启动卡片。
- 补丁无法应用：上游 `local-ops` 版本发生变化；查看补丁头部的基础提交并在新版本上重新移植。

## 任务说明

所有计划任务均为手动按需运行，`Triggers` 数量应为 0。它们不会开机自启，也不会在后台无条件常驻。
