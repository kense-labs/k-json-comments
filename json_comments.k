namespace json_comments;
import std;
import .internal.tree;
import .internal.text_utf8;
fn comments_diagnostic(rc: i64) -> const u8[:] { if rc == 6 { return "invalid pointer"; } if rc == 7 { return "missing node"; } if rc == 8 { return "unclosed comment"; } return tree::message(rc); }
fn mask(s: const u8[:], buf: u8[>..]&, offset: i64&) -> i64 {
    buf.append(s); var i = 0;
    while i < s.len {
        if s[i] == 34 {
            i += 1; while i < s.len { let c = s[i]; i += 1; if c == 34 { break; } if c == 92 && i < s.len { i += 1; } }
        } else if s[i] == 47 && i + 1 < s.len && (s[i + 1] == 47 || s[i + 1] == 42) {
            let first = i; let multiline = s[i + 1] == 42; i += 2;
            if multiline {
                while i + 1 < s.len && !(s[i] == 42 && s[i + 1] == 47) { i += 1; }
                if i + 1 >= s.len { offset = first; return 8; } i += 2;
            } else { while i < s.len && s[i] != 10 && s[i] != 13 { i += 1; } }
            if !text_utf8::valid(s[first..i]) { offset = first; return 4; }
            for j in first..i { buf[j] = 32; }
        } else { i += 1; }
    }
    return 0;
}
fn replace_value(src: const u8[:], pointer: const u8[:], value: const u8[:], limit: i64, out: u8[>..]&, path: u8[>..]&, offset: i64&) -> i64 {
    path.clear(); var clean = str(""); let m = mask(src, clean, offset); if m != 0 { return m; }
    var nodes: tree::Node[>..] = []; var keys = str("");
    let rc = tree::parse(clean, limit, nodes, keys, path, offset); if rc != 0 { return rc; }
    var id = 0; var p = 0; var key = str("");
    while p < pointer.len {
        offset = p; if pointer[p] != 47 { return 6; } p += 1; key.clear();
        while p < pointer.len && pointer[p] != 47 {
            if pointer[p] == 126 { p += 1; if p >= pointer.len || (pointer[p] != 48 && pointer[p] != 49) { offset = p; return 6; }
                if pointer[p] == 48 { key.push(126); } else { key.push(47); }
            } else { key.push(pointer[p]); } p += 1;
        }
        tree::segment(path, key);
        id = tree::find(nodes, keys, id, nodes[id].next, key); if id < 0 { return 7; }
    }
    let n = nodes[id];
    let val = tree::parse(value, limit, nodes, keys, path, offset); if val != 0 { return val; }
    var test = str(""); test.append(clean[0..n.start]); test.append(value); test.append(clean[n.stop..clean.len]);
    let check = tree::parse(test, limit, nodes, keys, path, offset); if check != 0 { return check; }
    out.append(src[0..n.start]); out.append(value); out.append(src[n.stop..src.len]); return 0;
}
