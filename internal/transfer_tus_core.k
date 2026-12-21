namespace transfer_tus_core;
import std;

inline fn fnv1a(data: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in data.len { h = (h ^ (data[i] as u64)) * 1099511628211; }
    return h;
}
