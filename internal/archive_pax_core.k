namespace archive_pax_core;

import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn parse_len_prefix(buf: const u8[:], pos: i64) -> i64, i64, bool {
    var i = pos;
    var acc:    i64 = 0;
    var digits: i64 = 0;
    while i >= 0 && i < buf.len && buf[i] >= 48 && buf[i] <= 57 {
        acc = acc * 10 + (buf[i] as i64 - 48);
        digits += 1;
        i += 1;
    }
    if digits == 0 || i >= buf.len || buf[i] != 32 {
        return 0, 0, false;
    }
    return acc, i + 1, true;
}

inline fn dec_digits(n: i64) -> i64 {
    if n < 10 { return 1; }
    if n < 100 { return 2; }
    if n < 1000 { return 3; }
    return 4;
}

inline fn write_dec(buf: u8[:], off: i64, v: i64) -> i64 {
    var tmp: u8[10] = [0; 10];
    var n: i64 = 0;
    var x = v;
    if x == 0 {
        tmp[0] = 48;
        n = 1;
    } else {
        while x > 0 && n < 10 {
            let q = x / 10;
            tmp[n] = (48 + (x - q * 10)) as! u8;
            n += 1;
            x = q;
        }
    }
    for i in n {
        buf[off + i] = tmp[n - 1 - i];
    }
    return n;
}
