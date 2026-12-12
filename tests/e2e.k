import std;
import json_comments from "..";
fn main() {
    let s = "/*中*/{\"a/~\":[\"//\",/*note*/null]}//end";
    var out = str(""); var p = str(""); var off = 0;
    assert(json_comments::replace_value(s, "/a~1~0/1", "42", 2, out, p, off) == 0 && out[..] == "/*中*/{\"a/~\":[\"//\",/*note*/42]}//end");
    let size = out.len;
    assert(json_comments::comments_diagnostic(json_comments::replace_value(s, "/a~1~0/0", "[]", 2, out, p, off)) == "depth limit" && p[..] == "/a~1~0/0");
    assert(json_comments::replace_value(s, "/a~2", "0", 2, out, p, off) == 6);
    assert(json_comments::replace_value("[]/*", "", "0", 2, out, p, off) == 8 && off == 2);
    assert(json_comments::replace_value(s, "/a~1~0/1", "1,2", 2, out, p, off) == 1 && out.len == size);
    var other = str(""); assert(json_comments::replace_value(s, "/a~1~0/1", "42", 2, other, p, off) == 0 && out[..] == other[..]);
    print("E2E OK");
}
