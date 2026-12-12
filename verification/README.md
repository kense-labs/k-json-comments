# 有限域契约验证

- 实现提交 `6d8cecbe9b391ab55d914ef4c7733693265ca999`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为支持行注释和块注释。用 JSON Pointer 定位单个节点，替换为严格 JSON，并复核结果深度。选中范围外保留原始字节，失败不追加。深度限制 0–128，不接受尾逗号。偏移按报错阶段对应原文、指针、替换值或拼接结果。
- [独立判据及枚举](model.k) 生成 144 个观察值，期望为真的有 56 个，为假的有 88 个。
- 输入边界为四种注释布局、四类替换值、三个下标和三档深度，核对逐字节输出及失败路径。端到端另测指针转义、注释未闭合、多值注入、Unicode 和重放。未穷举注释交错。
- 契约文件 SHA-256 为 `9f55e1c77075b34fded6814ed64e3675e3c4c5106cddc3a6db1e299e8816dfab`。

## 结果

```text
states: 287 generated, 144 distinct, 0 left on queue, depth 2
actions (times enabled): Done=143 Evaluate=143
VERDICT: PASS
states: 289 generated, 145 distinct, 0 left on queue, depth 2
actions (times enabled): Done=144 Evaluate=144
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `out.append(src[0..n.start])` 改为 `out.append(clean[0..n.start])` 后，第 37 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
