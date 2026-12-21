namespace device_serial;
import std;
struct Queue {
    data: u8[1024] = [0; 1024], head: i64 = 0, used: i64 = 0,
}
root struct Port {
    generation: i64 = 0, device: i64 = 0, chunk: i64 = 0, rx: Queue = Queue { .. }, tx: Queue = Queue { .. },
}
inline fn serial_diagnostic(rc: i64) -> const u8[:] {
    if rc == -1 { return "invalid parameters"; }
    if rc == -2 { return "busy"; }
    if rc == -3 { return "stale handle"; }
    if rc == -4 { return "queue full"; }
    return "ok";
}
inline fn open_port(p: Port&, device: i64, chunk: i64) -> i64 {
    if device <= 0 || chunk < 1 || chunk > 1024 || p.generation == 9223372036854775807 { return -1; }
    if p.device != 0 { return -2; }
    p.generation += 1; p.device = device; p.chunk = chunk; return p.generation;
}
inline fn active(p: Port&, handle: i64) -> bool {
    return p.device > 0 && handle == p.generation;
}
inline fn close_port(p: Port&, handle: i64) -> bool {
    if !active(p, handle) { return false; }
    p.device = 0; p.chunk = 0; p.rx = Queue { .. }; p.tx = Queue { .. }; return true;
}
inline fn enqueue(q: Queue&, data: const u8[:]) -> i64 {
    let n = data.len;
    if n > 1024 - q.used { return -4; }
    let base = (q.head + q.used) & 1023;
    for i in n { q.data[(base + i) & 1023] = data[i]; }
    q.used += n; return n;
}
inline fn drain(q: Queue&, out: u8[:], limit: i64) -> i64 {
    let n = min(limit, min(out.len, q.used));
    let base = q.head & 1023;
    let d = out[0..n];
    for i in n { d[i] = q.data[(base + i) & 1023]; }
    q.used -= n; q.head = if q.used == 0 { 0 } else { (base + n) & 1023 }; return n;
}
inline fn on_receive(p: Port&, handle: i64, data: const u8[:]) -> i64 {
    if !active(p, handle) { return -3; } return enqueue(p.rx, data);
}
inline fn read_port(p: Port&, handle: i64, out: u8[:]) -> i64 {
    if !active(p, handle) { return -3; } return drain(p.rx, out, p.chunk);
}
inline fn write_port(p: Port&, handle: i64, data: const u8[:]) -> i64 {
    if !active(p, handle) { return -3; } return enqueue(p.tx, data);
}
inline fn take_tx(p: Port&, handle: i64, out: u8[:]) -> i64 {
    if !active(p, handle) { return -3; } return drain(p.tx, out, p.chunk);
}
