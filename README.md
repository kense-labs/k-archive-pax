# k-archive-pax

K0296 · 扩展头处理 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

POSIX.1-2001 PAX 扩展头 (<length> <key>=<value>\n) 解析器，严格校验自描述记录字节长度、等号分隔符与结尾换行。

## 架构与安装

根门面 [`archive_pax.k`](archive_pax.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import archive_pax;`：

```sh
k add kense-labs/k-archive-pax --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](archive_pax.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖合法 path/size 属性、长度声明偏大/偏小、缺少等号与缺少换行共 24 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
