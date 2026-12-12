import std;
import json_comments from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for comment in ["", "/*x*/", "//y\n", "/*\"*/"] {
        for val in ["null", "[]", "42", "\"//\""] {
            for pos in 3 { for limit in 3 {
                var src = str("["); src.append(comment); src.append("1,2]");
                var pointer = str("/"); format(pointer, pos);
                var want = str("!["); want.append(comment);
                if pos == 0 { want.append(val); want.append(",2]"); } else { want.append("1,"); want.append(val); want.push(93); }
                let valid = limit > 0 && pos < 2 && (val != "[]" || limit >= 2);
                var out = str("!"); var p = str(""); var off = 0;
                let rc = json_comments::replace_value(src, pointer, val, limit, out, p, off);
                let ok = if valid { out[..] == want[..] } else { out[..] == "!" && (if limit == 0 { rc == 2 && p.len == 0 } else { p[..] == pointer[..] && rc == (if pos == 2 { 7 } else { 2 }) }) };
                law(k, valid, rc == 0, ok); k += 1;
            } } } }
}
