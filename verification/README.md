# 有限域契约验证

- 实现提交 `7397758d9d165a59b283dc3ba9a06b0ced24bc7a`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为tus v1.0.0 可续传协议 PATCH 校验：强制协议版本 1.0.0、偏移精确匹配、校验和验证及完成态原子推进。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 1 个，为假的有 31 个。
- 输入边界为tus 版本头、当前/请求偏移、分块长度、校验和匹配与总长完成边界。
- 契约文件 SHA-256 为 `1f2da68e38f2469e27b7372bb0827e4649536b178b5334f4e5eb46ac00b3e71d`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `req_offset != st.offset` 改为 `req_offset > st.offset` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
