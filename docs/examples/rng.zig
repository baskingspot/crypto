const crypto = @import("crypto");

pub fn main() !void {
    try crypto.rng.warm();
}

test "warm the selected backend before the first request" {
    try main();
}
