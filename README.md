# k-device-serial

K1121 · 串口流 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

串口流与设备模拟接口。每个 Port 独立分配代号，调用者须按端口配对，串行分发设备事件。模拟双向收发、短读、缓冲绕回、移除、重连、迟到的关闭与数据回调。未接入硬件或配置波特率，未验证多线程并发。

## 使用与验证

在消费项目运行 `k add kense-labs/k-device-serial` 和 `k lock`，然后在源码中使用 `import device_serial;`。

[实现](device_serial.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

初次连接、移除、重连 × 票号 0–3 × 输入 0–4 字节 × 目标容量 0–3，分块上限 2。逐字节判定读取与未写区域，验证拒绝旧票时不消耗新连接数据，发送队列保持为空。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
