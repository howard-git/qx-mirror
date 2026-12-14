# qx-mirror — Quantumult X 稳定订阅镜像

上游脚本仓库（羊毛脚本、墨鱼、Qure 图标…）经常改文件名 / 换目录 / 换分支，QX 订阅就 404。
这里把「上游当前文件」按**名字**自动找回并固定成本仓库里的**永久不变路径**，QX 只订这里。

- 清单：`sources.list`（稳定名 | 上游仓库 | 找回正则 | 可选分支）
- 同步器：`sync.sh`（按名字匹配，自动试 HEAD/main/master，写到 `out/<稳定名>`）
- 定时：`.github/workflows/mirror.yml`（每天北京 04:17 自动跑，也可手动 Run workflow）

QX 里只用这个形式（永远不用改）：

```
https://raw.githubusercontent.com/<你的用户名>/qx-mirror/main/out/<稳定名>
```

当前上游真实位置 + 版本快照见 [`out/INDEX.md`](out/INDEX.md)。
任何一项 MISS 时，`out/` 里的旧副本**不会被删**，QX 继续用上一个好版本（不会当场失效）。
