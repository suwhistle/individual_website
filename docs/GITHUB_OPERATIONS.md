# GitHub 操作手册

仓库地址：https://github.com/suwhistle/individual_website

## 1. 直接在 GitHub 修改网站

1. 打开仓库并进入要修改的文件，例如 `src/App.jsx`。
2. 点击右上角铅笔图标。
3. 修改内容后点击 **Commit changes**。
4. 简单修改可直接提交到 `main`；较大修改建议选择新分支并创建 Pull Request。
5. 打开 **Actions**，确认 `Build website` 为绿色。

如果 Cloudflare 已通过 Git 集成连接此仓库，`main` 的新提交会自动发布。

## 2. 本地修改后上传

```powershell
git pull
npm install
npm run dev
git add .
git commit -m "描述本次修改"
git push origin main
```

提交前至少运行：

```powershell
npm run build
```

## 3. 发布到 Cloudflare

项目配置位于 `wrangler.jsonc`，Cloudflare 项目名是 `individual-website`。

首次手动发布：

```powershell
npx wrangler login
npm run deploy
```

线上地址可以在 Cloudflare 控制台的 **Workers & Pages → individual-website → Domains & Routes** 查看。不要把 Cloudflare API Token 写入仓库。

如果使用 GitHub 自动部署：

1. 在 Cloudflare 新建或打开 `individual-website`。
2. 连接 GitHub 仓库 `suwhistle/individual_website`。
3. 生产分支选择 `main`。
4. 构建命令填写 `npm run build`。
5. 输出目录填写 `dist`。

## 4. Issues、Pull Requests 与 Actions

- **Issues**：记录故障、改版需求和待办事项。
- **Pull Requests**：在合并前查看改动、预览 Cloudflare 部署并等待构建通过。
- **Actions**：每次推送自动安装依赖并构建网站，用于发现代码或依赖问题。
- **Dependabot**：每月检查 npm 与 GitHub Actions 依赖更新，并生成更新 PR。

## 5. 新电脑恢复

```powershell
git clone https://github.com/suwhistle/individual_website.git
cd individual_website
npm install
npm run build
powershell -ExecutionPolicy Bypass -File .\tools\local-control\setup.ps1
```

一键脚本会安装总控台适配、注册按需任务、写入“个人网站”卡片并创建快捷方式。它不会设置开机启动。

## 6. 回退错误提交

优先使用可追踪的回退提交：

```powershell
git log --oneline
git revert <需要撤销的提交SHA>
git push origin main
```

不要使用强制推送覆盖公开历史，除非明确知道影响范围。

## 7. 不应上传的内容

- `.local-server.pid`
- `node_modules/` 和 `dist/`
- GitHub、Cloudflare 或其他平台的 Token
- 本机绝对路径、浏览器缓存和临时文件
- 未确认可以公开的个人资料
