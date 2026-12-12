import std;
import device_serial from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for state in 3 { for key in 4 { for count in 5 { for cap in 4 {
        var p = device_serial::Port { .. }; let h = device_serial::open_port(p, 8, 2);
        if state >= 1 { assert(device_serial::close_port(p, h)); }
        if state == 2 { assert(device_serial::open_port(p, 8, 2) == 2); }
        let live = if state == 0 { 1 } else { if state == 2 { 2 } else { 0 } };
        if live > 0 { assert(device_serial::on_receive(p, live, "abcd"[0..count]) == count); }
        var buf: u8[4] = [255; 4]; let n = device_serial::read_port(p, key, buf[0..cap]);
        let want = live > 0 && live == key;
        var consumed = 0;
        var ok = true;
        for j in 4 { if want && j < count && j < 2 && j < cap { consumed += 1; ok = ok && buf[j] == 97 + j; } else { ok = ok && buf[j] == 255; } }
        law(k, want, n >= 0, ok && n == (if want { consumed } else { -3 }) && p.rx.used == (if live > 0 { count - consumed } else { 0 }) && p.tx.used == 0); k += 1;
    } } } }
}
