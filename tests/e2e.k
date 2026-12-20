import std;
import device_serial from "..";
fn main() {
    var p = device_serial::Port { .. }; var other = device_serial::Port { .. };
    assert(device_serial::serial_diagnostic(device_serial::open_port(p, 0, 4)) == "invalid parameters");
    let h = device_serial::open_port(p, 7, 2); let side = device_serial::open_port(other, 9, 3);
    assert(h > 0 && side > 0 && device_serial::open_port(p, 8, 2) == -2);
    assert(device_serial::on_receive(other, side, "XYZ") == 3);
    var buf: u8[8] = [0; 8];
    for i in 350 {
        assert(device_serial::write_port(p, h, "abc") == 3);
        assert(device_serial::take_tx(p, h, buf[..]) == 2 && buf[0..2] == "ab");
        assert(device_serial::on_receive(p, h, buf[0..2]) == 2);
        assert(device_serial::take_tx(p, h, buf[..]) == 1 && buf[0] == 99);
        assert(device_serial::on_receive(p, h, buf[0..1]) == 1);
        assert(device_serial::read_port(p, h, buf[..]) == 2 && buf[0..2] == "ab");
        assert(device_serial::read_port(p, h, buf[..]) == 1 && buf[0] == 99);
    }
    var full: u8[1024] = [1; 1024];
    assert(device_serial::on_receive(p, h, full[..]) == 1024 && device_serial::on_receive(p, h, "x") == -4);
    assert(device_serial::write_port(p, h, "pending") == 7 && device_serial::close_port(p, h));
    assert(device_serial::read_port(p, h, buf[..]) == -3);
    let again = device_serial::open_port(p, 7, 4);
    assert(again > h && !device_serial::close_port(p, h));
    assert(device_serial::on_receive(p, h, "late") == -3 && device_serial::write_port(p, h, "late") == -3);
    assert(device_serial::read_port(p, again, buf[..]) == 0 && device_serial::take_tx(p, again, buf[..]) == 0);
    assert(device_serial::read_port(other, side, buf[..]) == 3 && buf[0..3] == "XYZ");
    assert(device_serial::close_port(other, side) && device_serial::close_port(p, again));
    assert(device_serial::serial_diagnostic(-2) == "busy" && device_serial::serial_diagnostic(-3) == "stale handle" && device_serial::serial_diagnostic(-4) == "queue full" && device_serial::serial_diagnostic(0) == "ok");
    print("E2E OK");
}
