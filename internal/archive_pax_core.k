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
    if digits == 0 || i >= buf.len || _k_at(buf[..], i) != 32 {
        return 0, 0, false;
    }
    return acc, i + 1, true;
}
