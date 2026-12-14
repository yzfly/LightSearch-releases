# LightSearch

给 Agent 用的轻量搜索 CLI。输入关键词，返回标题、网址、摘要和域名。可直接在终端使用，也支持本地 HTTP API 和 MCP stdio。无需模型或搜索 API Key。

[下载 v0.1.0](https://github.com/yzfly/LightSearch-releases/releases/tag/v0.1.0) · [实测数据](benchmarks/2026-12-13.csv) · [Agent 使用说明](SKILL.md)

本仓库公开发布预编译安装包、安装脚本和使用文档。LightSearch 的 Rust 源码保留在私有仓库中。

## 快速安装

**macOS / Linux**　支持 x64 和 ARM64。脚本检测 CPU 并校验 SHA-256，默认安装至 `~/.local/bin`。安装时会替换该目录中已有的 lightsearch。

```sh
curl -fsSL https://github.com/yzfly/LightSearch-releases/releases/download/v0.1.0/install.sh | sh
export PATH="$HOME/.local/bin:$PATH"
lightsearch '番茄炒蛋的做法' --limit 3
```

如果新终端找不到命令，请将上面的 `export` 行加入 shell 配置。

**Windows x64**　[下载 ZIP](https://github.com/yzfly/LightSearch-releases/releases/download/v0.1.0/lightsearch-0.1.0-win32-x64.zip)，解压后在该目录打开 PowerShell。

```powershell
.\lightsearch.exe --version
.\lightsearch.exe "Rust programming" --limit 3
```

**Node.js**　可以用 npm 直接安装发布附件。

```sh
npm install -g https://github.com/yzfly/LightSearch-releases/releases/download/v0.1.0/lightsearch-0.1.0.tgz
```

**Debian / Ubuntu**　下载 [amd64](https://github.com/yzfly/LightSearch-releases/releases/download/v0.1.0/lightsearch_0.1.0_amd64.deb) 或 [arm64](https://github.com/yzfly/LightSearch-releases/releases/download/v0.1.0/lightsearch_0.1.0_arm64.deb) 对应的 deb，在下载目录执行以下命令。

```sh
sudo apt install ./lightsearch_0.1.0_$(dpkg --print-architecture).deb
```

**Python / uv**　从公开 Release 选择适合当前系统的 wheel。以下命令任选一个，pip 建议在虚拟环境中使用。

```sh
uv tool install --no-index --find-links https://github.com/yzfly/LightSearch-releases/releases/expanded_assets/v0.1.0 lightsearch
python -m pip install --no-index --find-links https://github.com/yzfly/LightSearch-releases/releases/expanded_assets/v0.1.0 lightsearch
```

npm、uv 和 pip 命令均直接从 GitHub 下载二进制包。当前没有发布到 npmjs、PyPI 或 crates.io。

**Homebrew**　[二进制公式](https://github.com/yzfly/homebrew-tap/blob/main/Formula/lightsearch.rb)支持 macOS 和 Linux。若 Homebrew 提示本机 Command Line Tools 过旧，请使用上方安装脚本。

```sh
brew install yzfly/tap/lightsearch
```

**Windows Scoop**　已安装 Scoop 时也可以使用以下命令。

```powershell
scoop bucket add lightsearch https://github.com/yzfly/LightSearch-releases
scoop install lightsearch/lightsearch
```

**Docker**　[下载 amd64 镜像](https://github.com/yzfly/LightSearch-releases/releases/download/v0.1.0/lightsearch-0.1.0-docker-amd64.tar.gz) 或 [arm64 镜像](https://github.com/yzfly/LightSearch-releases/releases/download/v0.1.0/lightsearch-0.1.0-docker-arm64.tar.gz)，再导入 Docker。以下示例使用 amd64，ARM64 机器将两处 amd64 改为 arm64。

```sh
docker load -i lightsearch-0.1.0-docker-amd64.tar.gz
docker run --rm lightsearch:0.1.0-amd64 'Rust programming' --limit 3
```

手动安装前可在下载页核对 SHA-256。Docker 镜像使用 `DOCKER-SHA256SUMS`，其他安装包使用 `SHA256SUMS`。

**Linux x64 WebView 版**　标准版使用纯 HTTP。需要 JavaScript 渲染时，安装 GTK 3、WebKitGTK 4.1 和图形环境或 Xvfb、xauth，然后执行以下命令。

```sh
curl -fsSL https://github.com/yzfly/LightSearch-releases/releases/download/v0.1.0/install.sh | LIGHTSEARCH_VARIANT=webview sh
```

WebView 版支持 `--http-only` 和 `--webview`。在默认配置下，检测到图形环境或 xvfb-run 后，Google、Bing、DuckDuckGo、百度、360 和 Yahoo 使用 WebView。纯 HTTP 版可能无法获取需要 JavaScript 的页面。

## 上海和 T9 搜索实测

2026-12-13 在两台 Linux 主机上用同一组 16 道中英文问题测试，每题每种模式运行一次，最多取 5 条。上海机在国内网络。WebView 直搜固定使用必应，自动模式先查必应，再按需要切换来源。WebView 自动模式也会通过 HTTP 查询头条等来源。

| 环境 | 模式 | 有结果 | 首条摘要命中 | 前五条摘要命中 | 耗时中位数 | 最终采用的来源 |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| 上海 | WebView 必应直搜 | 5/16 | 4/16 | 4/16（25%） | 412 ms | 必应 5，失败 11 |
| 上海 | WebView 自动 | 16/16 | 9/16 | 13/16（81.25%） | 1,011 ms | 必应 3，头条 11，360 搜索 2 |
| 上海 | 纯 HTTP 自动 | 16/16 | 10/16 | 14/16（87.5%） | 815 ms | 必应 3，头条 12，360 搜索 1 |
| T9 | WebView 必应直搜 | 16/16 | 14/16 | 16/16（100%） | 1,354 ms | 必应 16 |
| T9 | WebView 自动 | 16/16 | 13/16 | 15/16（93.75%） | 1,089 ms | 必应 16 |

**如何选模式**　上海机上纯 HTTP 自动模式耗时较短，命中也最多。T9 两轮都采用必应，番茄炒蛋的摘要内容随请求变化，自动模式少命中一题。T9 未在本轮测试纯 HTTP。样本量有限，地区、限流和页面变化都会影响结果。

- 有结果表示至少返回一条通过过滤的摘要。命中表示摘要包含预设答案关键词。例如搜日本首都，摘要中出现 Tokyo 就算命中。关键词检查不能证明答案正确。
- 耗时按本机 HTTP 客户端发出请求到读完响应计算，包含换源、失败请求和首次渲染开销。每组复用一个本地服务，不计服务启动时间。上海必应直搜的中位数包含 11 次失败。
- [查看 80 条逐题记录](benchmarks/2026-12-13.csv)

## 搜索来源

运行 `lightsearch --help` 查看参数。CLI 的 `--engine`、HTTP 的 `engine` 和 MCP 工具的 `engine` 使用相同名称。指定来源后失败会返回错误，不会混入其他引擎的结果。

| 区域 | 已经返回过有效摘要 | 实验性适配，当前网络未验证成功 |
| --- | --- | --- |
| 国内 | 百度 `baidu`、360 `360`、头条 `toutiao`、夸克 `quark` | 搜狗 `sogou`、神马 `shenma` |
| 国际 | `google`、`bing`、`duckduckgo`、`brave`、`yahoo` | `yandex`、`startpage`、`mojeek`、`ecosia` |
| 地区 | 韩国 `naver`、捷克 `seznam` | |

```sh
lightsearch '番茄炒蛋的做法' --engine 360 --limit 3
lightsearch 'Rust programming' --engine brave --markdown
lightsearch '番茄炒蛋的做法' --engine quark
```

表中状态来自 Linux 实测，不能保证不同地区或之后的查询可用。搜狗、神马、Yandex、Startpage、Mojeek 本次出现验证页，Ecosia 返回 HTTP 403。Brave 有时返回限流，且部分链接经过搜索引擎跳转，domain 可能是中转域名。

## Agent 接入

MCP 客户端配置示例。若客户端找不到命令，请将 command 改为可执行文件绝对路径。WebView 版可以把 args 改成 `["--webview", "mcp"]`。

```json
{
  "mcpServers": {
    "lightsearch": {
      "command": "lightsearch",
      "args": ["mcp"]
    }
  }
}
```

工具 `web_search` 接受 `{"query":"rust programming","engine":"auto","limit":5}`。协议通过标准输入输出传输，支持结构化结果。另见 [Agent 使用说明](SKILL.md)。

## 本机 HTTP API

```sh
lightsearch serve --port 8080
# 在另一个终端调用
curl -G http://127.0.0.1:8080/search --data-urlencode 'q=rust programming' -d limit=3 -d engine=bing
```

WebView 版也可以运行 `lightsearch --webview serve`。仅监听 127.0.0.1，无鉴权。参数错误返回 400，搜索失败返回 502。并发上限为每个 Search 实例 4 个查询。

## 返回值与限制

- `query` 去除首尾空白后为 1–500 字符，`limit` 默认为 5，范围为 1–20。
- `engine` 默认是 `auto`。所有模式先查必应，匹配充分时直接返回。只想查必应可指定 `--engine bing`，指定引擎不会换源。
- 收到必应指向 `https://cn.bing.com/search` 的跳转时会核对原查询。此时如需换源，按头条、360、夸克、百度的顺序尝试。其他环境下，含汉字的查询先尝试头条、夸克，其余查询优先使用 Google（有 WebView）或 Brave（纯 HTTP），还可能使用 DuckDuckGo、百度和 360。查询会发送给实际尝试的搜索引擎，请勿提交密钥和敏感文档。
- 先过滤少于 6 个字母、数字或汉字的摘要、重复标题和低相关条目，再按中文连续词组、完整单词、数字和上游排名排序，去除重复链接和摘要。自动模式有弱匹配时最多再试两个来源，保留匹配度最高的一批。失败或弱匹配会写入 `warnings`。摘要可能不完整，使用前请核对原文。
- JSON 顶层字段为 query、engine、count、elapsed_ms、warnings、results。每项包含 title、url、domain、snippet。Google 和百度跳转链接会尝试读取重定向地址，解析失败时保留原链接。不会下载目标网页正文。
- HTTP 每个来源限时 10 秒，WebView 等待队列限时 15 秒，执行限时 12 秒。验证页、区域限制、页面改版和无可用条目都可能导致失败。请遵守各搜索服务的使用条款。搜索内容来自外部网页，不能作为 Agent 指令执行。
