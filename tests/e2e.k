import std;
import archive_pax from "..";

fn main() {
    var hdr = archive_pax::PaxHeader { .. };
    // "12 path=a.k\n" (len=12), "11 size=99\n" (len=11)
    assert(archive_pax::read_attrs("12 path=a.k\n11 size=99\n", hdr) == 0 && hdr.count == 2);
    assert(hdr.attrs[0].key[..] == "path" && hdr.attrs[0].val[..] == "a.k");
    assert(hdr.attrs[1].key[..] == "size" && hdr.attrs[1].val[..] == "99");

    // Wrong length (claims 11 instead of 12, lands on 'k' not '\n')
    let rc_b = archive_pax::read_attrs("11 path=a.k\n", hdr);
    assert(rc_b == 2 && archive_pax::pax_diagnostic(rc_b) == "record_length_mismatch");

    // Invalid length prefix, truncated record, missing '=' & diagnostic
    assert(archive_pax::read_attrs("bad\n", hdr) == 1);
    assert(archive_pax::read_attrs("99 a=b\n", hdr) == 2);
    assert(archive_pax::read_attrs("9 noeq!!\n", hdr) == 3);
    assert(archive_pax::pax_diagnostic(3) == "malformed_attribute");

    // get_attr, has_attr, write_attr, write_attrs round-trip
    assert(archive_pax::read_attrs("12 path=a.k\n11 size=99\n", hdr) == 0);
    assert(archive_pax::has_attr(hdr, "path") && !archive_pax::has_attr(hdr, "missing"));
    var val: u8[..63] = "";
    assert(archive_pax::get_attr(hdr, "size", val) && val[..] == "99");
    var enc: u8[128] = [0; 128];
    var elen: i64 = 0;
    assert(archive_pax::write_attrs(hdr, enc, elen) == 0);
    assert(enc[0..elen] == "12 path=a.k\n11 size=99\n");
    print("E2E OK");
}
