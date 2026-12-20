namespace archive_pax_core;

import std;

fn parse_len_prefix(buf: const u8[:], pos: i64) -> i64, i64, bool {
    var i = pos;
    var acc:    i64 = 0;
    var digits: i64 = 0;
    while i < buf.len && buf[i] >= 48 && buf[i] <= 57 {
        acc = acc * 10 + (buf[i] as i64 - 48);
        digits += 1;
        i += 1;
    }
    if digits == 0 || i >= buf.len || buf[i] != 32 {
        return 0, 0, false;
    }
    return acc, i + 1, true;
}
