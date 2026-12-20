# k-schema-graphql

K0385 · 图查询类型定义 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

GraphQL SDL 类型定义解析器 (type Name { field: Type! })，支持标量/自定义引用类型、非空标记 ! 并检测未解析类型引用。

## 架构与安装

根门面 [`schema_graphql.k`](schema_graphql.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import schema_graphql;`：

```sh
k add kense-labs/k-schema-graphql --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](schema_graphql.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖标量类型、已定义自定义类型、未解析类型引用、重复字段与缺失花括号共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
