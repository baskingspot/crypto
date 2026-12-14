//! NIST ACVP ML-DSA signature verification vectors for FIPS 204.
//!
//! The vectors use the external pure interface with a context string. The
//! facade now carries the context through to every provider, so this test
//! exercises `crypto.mldsa.verifyWithContext` on every lane, not the std
//! primitive behind the native backend.
//!
//! FIPS 204 §5.3 binds the context into the verified message. A case marked
//! `expected = false` must be rejected.

const std = @import("std");
const mem = std.mem;
const testing = std.testing;

const fixtures = @import("fixtures");

const acvp = @import("../acvp.zig");
const backend = @import("../backend.zig");
const MldsaParameterSet = @import("../mldsa_parameters.zig").ParameterSet;

const max_message = 8192;
const max_context = 255;

fn expectRejected(result: backend.mldsa.VerifyError!void) !void {
    result catch |err| switch (err) {
        error.SignatureVerificationFailed, error.InvalidEncoding => return,
        else => return err,
    };
    return error.ExpectedRejection;
}

fn runSet(comptime set: MldsaParameterSet, text: []const u8) !usize {
    var count: usize = 0;
    var blocks = mem.splitSequence(u8, text, "\n\n");
    while (blocks.next()) |block| {
        if (mem.trim(u8, block, " \r\n").len == 0) continue;

        var public_key: [set.publicKeyLen()]u8 = undefined;
        var signature: [set.signatureLen()]u8 = undefined;
        var message: [max_message]u8 = undefined;
        var context: [max_context]u8 = undefined;
        try acvp.decodeField(&public_key, block, "pk");
        try acvp.decodeField(&signature, block, "signature");
        const message_len = try acvp.decodeVariable(&message, block, "message");
        const context_len = try acvp.decodeVariable(&context, block, "context");
        const expected = acvp.textField(block, "expected") orelse return error.MissingField;

        const expected_ok = mem.eql(u8, expected, "true");
        if (!expected_ok and !mem.eql(u8, expected, "false")) return error.InvalidExpected;

        const verified = backend.mldsa.verifyWithContext(
            set,
            &public_key,
            message[0..message_len],
            &signature,
            context[0..context_len],
        );
        if (expected_ok) {
            try verified;
            if (context_len > 0) {
                var wrong_context = context;
                wrong_context[0] ^= 1;
                try testing.expectError(
                    error.SignatureVerificationFailed,
                    backend.mldsa.verifyWithContext(
                        set,
                        &public_key,
                        message[0..message_len],
                        &signature,
                        wrong_context[0..context_len],
                    ),
                );
            }
        } else {
            try expectRejected(verified);
        }
        count += 1;
    }
    return count;
}

test "mldsa: matches ACVP FIPS 204 vectors" {
    const archive = fixtures.mldsa_acvp;
    try testing.expectEqual(@as(usize, 2), try runSet(.mldsa44, archive.get("mldsa44.txt")));
    try testing.expectEqual(@as(usize, 2), try runSet(.mldsa65, archive.get("mldsa65.txt")));
    try testing.expectEqual(@as(usize, 2), try runSet(.mldsa87, archive.get("mldsa87.txt")));
}
