# k-json-comments

K0230 · 带注释文档编辑 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

支持行注释和块注释。用 JSON Pointer 定位单个节点，替换为严格 JSON，并复核结果深度。选中范围外保留原始字节，失败不追加。深度限制 0–128，不接受尾逗号。偏移按报错阶段对应原文、指针、替换值或拼接结果。

## 使用与验证

在消费项目运行 `k add kense-labs/k-json-comments` 和 `k lock`，然后在源码中使用 `import json_comments;`。

[实现](json_comments.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四种注释布局、四类替换值、三个下标和三档深度，核对逐字节输出及失败路径。端到端另测指针转义、注释未闭合、多值注入、Unicode 和重放。未穷举注释交错。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
