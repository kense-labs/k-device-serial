# k-device-serial

K1121 · 串口流 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

串口流与设备模拟接口。每个 Port 独立分配代号，调用者须按端口配对，串行分发设备事件。模拟双向收发、短读、缓冲绕回、移除、重连、迟到的关闭与数据回调。未接入硬件或配置波特率，未验证多线程并发。

## 架构与安装

公开接口与实现位于 [`device_serial.k`](device_serial.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import device_serial;`：

```sh
k add kense-labs/k-device-serial --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](device_serial.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：初次连接、移除、重连 × 票号 0–3 × 输入 0–4 字节 × 目标容量 0–3，分块上限 2。逐字节判定读取与未写区域，验证拒绝旧票时不消耗新连接数据，发送队列保持为空。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
