# 有限域契约验证

- 实现提交 `681f77379b82d8c50f0d98f2986ad16f1a07f60f`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为串口流与设备模拟接口。每个 Port 独立分配代号，调用者须按端口配对，串行分发设备事件。模拟双向收发、短读、缓冲绕回、移除、重连、迟到的关闭与数据回调。未接入硬件或配置波特率，未验证多线程并发。
- [独立判据及枚举](model.k) 生成 240 个观察值，期望为真的有 40 个，为假的有 200 个。
- 输入边界为初次连接、移除、重连 × 票号 0–3 × 输入 0–4 字节 × 目标容量 0–3，分块上限 2。逐字节判定读取与未写区域，验证拒绝旧票时不消耗新连接数据，发送队列保持为空。
- 契约文件 SHA-256 为 `9f0dea2e0b3fb9ee6d813303de2aec71658bb1ee916b0ae35e1830f81c5558af`。

## 结果

```text
states: 479 generated, 240 distinct, 0 left on queue, depth 2
actions (times enabled): Done=239 Evaluate=239
VERDICT: PASS
states: 481 generated, 241 distinct, 0 left on queue, depth 2
actions (times enabled): Done=240 Evaluate=240
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `handle == p.generation` 改为 `handle > 0` 后，第 40 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
