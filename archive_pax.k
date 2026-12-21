namespace archive_pax;

import std;
import .internal.archive_pax_core;

struct PaxAttr {
    key: u8[..31] = "",
    val: u8[..63] = "",
}

struct PaxHeader {
    attrs: PaxAttr[16] = [PaxAttr { .. }; 16],
    count: i64         = 0,
}

inline fn pax_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_length_prefix"; }
    if rc == 2 { return "record_length_mismatch"; }
    return "malformed_attribute";
}

inline fn read_attrs(buf: const u8[:], out: PaxHeader&) -> i64 {
    var next = PaxHeader { .. };
    var pos: i64 = 0;
    while pos < buf.len {
        let rec_len, kv_start, ok_l = archive_pax_core::parse_len_prefix(buf, pos);
        if !ok_l || rec_len <= (kv_start - pos) + 1 {
            return 1;
        }
        if pos + rec_len > buf.len {
            return 2;
        }
        if buf[pos + rec_len - 1] != 10 {
            return 2;
        }
        let body = archive_pax_core::_k_sub(buf[..], kv_start, pos + rec_len - 1);
        let k, v, ok_eq = split_once(body, '=');
        if !ok_eq || k.len == 0 || k.len > 31 || v.len > 63 || next.count >= 16 {
            return 3;
        }
        next.attrs[(next.count) & 15] = PaxAttr { key: k, val: v };
        next.count += 1;
        pos += rec_len;
    }
    out = next;
    return 0;
}
