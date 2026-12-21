namespace transfer_tus;
import std;
import .internal.transfer_tus_core;

struct TusSession {
    upload_length: i64  = 0,
    offset:        i64  = 0,
    completed:     bool = false,
}

struct TusResult {
    ok:         bool = false,
    rc:         i64  = 0,
    new_offset: i64  = 0,
    completed:  bool = false,
}

inline fn new_session(upload_length: i64) -> TusSession {
    return TusSession { upload_length: upload_length, offset: 0, completed: upload_length == 0 };
}

inline fn tus_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported_tus_version"; }
    if rc == 2 { return "upload_offset_conflict_409"; }
    if rc == 3 { return "patch_exceeds_upload_length"; }
    if rc == 4 { return "checksum_mismatch_460"; }
    return "unknown_tus_error";
}

inline fn resume_upload(
    st:            TusSession&,
    tus_version:   const u8[:],
    req_offset:    i64,
    payload:       const u8[:],
    expected_hash: u64,
) -> TusResult {
    if tus_version != "1.0.0" {
        return TusResult { ok: false, rc: 1, new_offset: st.offset, completed: st.completed };
    }
    if req_offset != st.offset {
        return TusResult { ok: false, rc: 2, new_offset: st.offset, completed: st.completed };
    }
    if st.offset + payload.len > st.upload_length {
        return TusResult { ok: false, rc: 3, new_offset: st.offset, completed: st.completed };
    }
    if expected_hash != 0 && transfer_tus_core::fnv1a(payload) != expected_hash {
        return TusResult { ok: false, rc: 4, new_offset: st.offset, completed: st.completed };
    }
    st.offset += payload.len;
    st.completed = st.offset == st.upload_length;
    return TusResult { ok: true, rc: 0, new_offset: st.offset, completed: st.completed };
}

inline fn chunk_hash(payload: const u8[:]) -> u64 {
    return transfer_tus_core::fnv1a(payload);
}
