import std;
import transfer_tus from "..";

fn main() {
    // 01: upload 8 bytes in two tus 1.0.0 PATCHes with checksum verification
    var s = transfer_tus::new_session(8);
    let h1 = transfer_tus::chunk_hash("abcd");
    let r1 = transfer_tus::resume_upload(s, "1.0.0", 0, "abcd", h1);
    assert(r1.ok && r1.new_offset == 4 && !r1.completed);
    let h2 = transfer_tus::chunk_hash("efgh");
    let r2 = transfer_tus::resume_upload(s, "1.0.0", 4, "efgh", h2);
    assert(r2.ok && r2.new_offset == 8 && r2.completed);

    // 02: diagnostics for bad version, 409 conflict, 460 checksum mismatch, overshoot
    var s2 = transfer_tus::new_session(8);
    assert(transfer_tus::resume_upload(s2, "1.0.0", 0, "abcd", h1).ok);
    let e1 = transfer_tus::resume_upload(s2, "0.2.2", 4, "efgh", h2);
    assert(!e1.ok && e1.rc == 1 && transfer_tus::tus_diagnostic(e1.rc) == "unsupported_tus_version");
    let e2 = transfer_tus::resume_upload(s2, "1.0.0", 2, "efgh", h2);
    assert(!e2.ok && e2.rc == 2 && transfer_tus::tus_diagnostic(e2.rc) == "upload_offset_conflict_409");
    let e3 = transfer_tus::resume_upload(s2, "1.0.0", 4, "efgh", h2 ^ 1);
    assert(!e3.ok && e3.rc == 4 && transfer_tus::tus_diagnostic(e3.rc) == "checksum_mismatch_460");
    assert(s2.offset == 4 && !s2.completed);

    // 03: isolated replay
    let r3 = transfer_tus::resume_upload(s2, "1.0.0", 4, "efgh", h2);
    assert(r3.ok && r3.completed);
    // diagnostic coverage
    assert(transfer_tus::tus_diagnostic(0) == "ok");
    assert(transfer_tus::tus_diagnostic(1) == "unsupported_tus_version");
    assert(transfer_tus::tus_diagnostic(2) == "upload_offset_conflict_409");
    assert(transfer_tus::tus_diagnostic(3) == "patch_exceeds_upload_length");
    assert(transfer_tus::tus_diagnostic(4) == "checksum_mismatch_460");
    assert(transfer_tus::tus_diagnostic(99) == "unknown_tus_error");
    assert(transfer_tus::tus_diagnostic(-1) == "unknown_tus_error");
    // edge coverage
    let e4 = transfer_tus::resume_upload(s2, "1.0.0", 8, "x", 0);
    assert(!e4.ok && e4.rc == 3 && transfer_tus::tus_diagnostic(e4.rc) == "patch_exceeds_upload_length");
    print("E2E OK");
}
