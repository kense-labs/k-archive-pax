import std;
import archive_pax from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for len_delta in 3 {
        for has_eq in 2 {
            for has_nl in 2 {
                for two_recs in 2 {
                    // Single record base: "k=v\n" (4 bytes) + "7 " (2 bytes) = 6? Wait: "6 k=v\n" has length 6!
                    let decl_char: u8 = if len_delta == 0 { 54 } else if len_delta == 1 { 53 } else { 55 }; // '6', '5', '7'
                    var s = str("");
                    s.push(decl_char);
                    s.append(" ");
                    s.append(if has_eq == 1 { "k=v" } else { "k:v" });
                    s.append(if has_nl == 1 { "\n" } else { " " });
                    if two_recs == 1 {
                        s.append("6 a=b\n");
                    }
                    let expected = len_delta == 0 && has_eq == 1 && has_nl == 1;
                    var hdr = archive_pax::PaxHeader { .. };
                    let rc = archive_pax::read_attrs(s[..], hdr);
                    let actual = rc == 0;
                    let post = if expected {
                        hdr.count == 1 + two_recs && hdr.attrs[0].key[..] == "k"
                    } else {
                        hdr.count == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
