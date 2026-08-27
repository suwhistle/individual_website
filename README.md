# Aiben Portfolio

Aiben 的个人作品集网站，使用 React、Vite 和 Motion 构建，包含项目、技能、经历、个人介绍、简历与联系方式等页面。

## 地址

- GitHub 仓库：https://github.com/suwhistle/individual_website
- 本地固定地址：http://127.0.0.1:4174/
- 本地总控台：http://127.0.0.1:9600/
- 线上地址：在 Cloudflare Workers & Pages 项目 `individual-website` 的 **Domains & Routes** 中查看

> `127.0.0.1` 只在运行网站的这台电脑上可访问，不是公网域名。

## 最简单的本地使用方法

### 单独启动网站

1. 首次使用先安装 [Node.js](https://nodejs.org/) 20 或更高版本。
2. 在仓库目录运行 `npm install` 和 `npm run build`。
3. 双击根目录的 `启动网站.vbs`。
4. 浏览器会自动打开 http://127.0.0.1:4174/。
5. 需要关闭时双击 `停止网站.vbs`。

重复双击启动脚本不会创建多个服务，只会打开已运行的网站。

### 从“本地网站总控台”启动

完整配置见 [总控台安装与使用说明](docs/LOCAL_CONTROL_CONSOLE.md)。配置完成后：

1. 双击桌面的“本地网站总控台”。
2. 在“个人网站”卡片点击“启动”。
3. 总控台会启动网站、等待 4174 端口就绪，并自动打开网站。
4. 卡片会准确显示“运行中”或“已停止”。

该方案不会开机自启动；只有点击快捷方式或启动按钮时才运行。

## 开发

```powershell
npm install
npm run dev
```

常用命令：

```powershell
npm run build      # 生成生产版本到 dist/
npm run preview    # Vite 本地预览
npm run deploy     # 构建并发布到 Cloudflare
```

## 在 GitHub 上完成日常操作

- 修改文字或代码：进入文件，点击铅笔图标，修改后点击 **Commit changes**。
- 检查构建：打开仓库的 **Actions** 页面，查看 `Build website`。
- 提交问题或新需求：打开 **Issues**，选择对应模板。
- 更新线上网站：提交到 `main` 后，由已连接的 Cloudflare Git 部署自动构建；也可在本地运行 `npm run deploy`。
- 恢复到新电脑：克隆仓库，运行 `tools/local-control/setup.ps1`。

更完整的说明见 [GitHub 操作手册](docs/GITHUB_OPERATIONS.md)。

## 项目结构

```text
src/                         网站 React 源码
public/assets/               图片、视频和简历等静态资源
scripts/local-server.cjs     固定 4174 端口的本地服务器
启动网站.vbs / 停止网站.vbs  Windows 双击入口
tools/local-control/         总控台安装、补丁和恢复工具
docs/                        使用与维护文档
wrangler.jsonc               Cloudflare 部署配置
```

## 安全与仓库约定

以下内容不会上传：`node_modules/`、`dist/`、`.local-server.pid`、临时目录、Cloudflare/GitHub 密钥。不要把 API Token、密码或个人隐私文件直接提交到仓库。

## 相关项目

本地总控台基于 [laogou717/local-ops](https://github.com/laogou717/local-ops)。本仓库只保存 Windows/WSL 适配补丁与安装脚本；上游代码和许可证仍归原项目管理。
