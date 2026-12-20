import std;
import transfer_tus from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let vers = ["1.0.0", "2.0.0"];
    let offs = [0, 2, 4, 5];
    let chunks = ["abcd", "abcde"];
    for vi in 2 {
        for oi in 4 {
            for ci in 2 {
                for bad_h in 2 {
                    var s = transfer_tus::new_session(8);
                    assert(transfer_tus::resume_upload(s, "1.0.0", 0, "1234", 0).ok);
                    let h = transfer_tus::chunk_hash(chunks[ci]) ^ (bad_h as u64);
                    let r = transfer_tus::resume_upload(s, vers[vi], offs[oi], chunks[ci], h);
                    let exp = vi == 0 && offs[oi] == 4 && ci == 0 && bad_h == 0;
                    let post = if exp {
                        r.rc == 0 && s.offset == 8 && s.completed
                    } else {
                        r.rc != 0 && s.offset == 4 && !s.completed
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
