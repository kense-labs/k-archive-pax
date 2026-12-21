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
    out.count = 0;
    var pos: i64 = 0;
    let blen = buf.len;
    while pos < blen {
        let rec_len, kv_start, ok_l = archive_pax_core::parse_len_prefix(buf, pos);
        if !ok_l || rec_len <= (kv_start - pos) + 1 {
            out.count = 0;
            return 1;
        }
        if pos + rec_len > blen || buf[pos + rec_len - 1] != 10 {
            out.count = 0;
            return 2;
        }
        let body = buf[kv_start..pos + rec_len - 1];
        var eq: i64 = -1;
        for i in body.len {
            if body[i] == 61 {
                eq = i;
                break;
            }
        }
        if eq <= 0 || eq > 31 || (body.len - eq - 1) > 63 || out.count >= 16 {
            out.count = 0;
            return 3;
        }
        let idx = out.count & 15;
        out.attrs[idx].key = body[0..eq];
        out.attrs[idx].val = body[eq + 1..body.len];
        out.count += 1;
        pos += rec_len;
    }
    return 0;
}

inline fn has_attr(hdr: const PaxHeader&, key: const u8[:]) -> bool {
    var i = hdr.count - 1;
    while i >= 0 {
        if hdr.attrs[i & 15].key[..] == key {
            return true;
        }
        i -= 1;
    }
    return false;
}

inline fn get_attr(hdr: const PaxHeader&, key: const u8[:], out_val: u8[..63]&) -> bool {
    var i = hdr.count - 1;
    while i >= 0 {
        if hdr.attrs[i & 15].key[..] == key {
            out_val = hdr.attrs[i & 15].val;
            return true;
        }
        i -= 1;
    }
    out_val = "";
    return false;
}

inline fn write_attr(key: const u8[:], val: const u8[:], out: u8[:], out_len: i64&) -> i64 {
    out_len = 0;
    if key.len == 0 || key.len > 31 || val.len > 63 {
        return 3;
    }
    // Format: "<total_len> <key>=<val>\n"
    let base = 1 + key.len + 1 + val.len + 1;
    var total = base + archive_pax_core::dec_digits(base);
    if archive_pax_core::dec_digits(total) != total - base {
        total = base + archive_pax_core::dec_digits(total);
    }
    if total > out.len {
        return 2;
    }
    var p = archive_pax_core::write_dec(out, 0, total);
    out[p] = 32;
    p += 1;
    for i in key.len {
        out[p + i] = key[i];
    }
    p += key.len;
    out[p] = 61;
    p += 1;
    for i in val.len {
        out[p + i] = val[i];
    }
    p += val.len;
    out[p] = 10;
    out_len = total;
    return 0;
}

inline fn write_attrs(hdr: const PaxHeader&, out: u8[:], out_len: i64&) -> i64 {
    out_len = 0;
    var pos: i64 = 0;
    for i in hdr.count {
        var rlen: i64 = 0;
        let rc = write_attr(hdr.attrs[i & 15].key[..], hdr.attrs[i & 15].val[..], out[pos..], rlen);
        if rc != 0 {
            return rc;
        }
        pos += rlen;
    }
    out_len = pos;
    return 0;
}
