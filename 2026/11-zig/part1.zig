const std = @import("std");
const mem = std.mem;

const Op = union(enum) { add: i64, sub: i64 };

const TokenIter = @TypeOf(mem.tokenizeScalar(u8, "", ' '));

fn parseOp(it: *TokenIter) !Op {
    if (mem.eql(u8, it.peek().?, "acc")) {
        // acc = acc + X

        // Skip "acc +"
        _ = it.next();
        _ = it.next();

        const num = try parseImm(it.next().?);

        return Op{ .add = num };
    } else {
        // acc = X - acc
        const num = try parseImm(it.next().?);

        // Skip "- acc"
        _ = it.next();
        _ = it.next();

        return Op{ .sub = num };
    }
}

fn parseImm(val: []const u8) !i64 {
    return std.fmt.parseInt(i64, val, 10);
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var reader = std.Io.File.stdin().reader(init.io, &buf);
    const stdin = &reader.interface;

    var acc: i64 = 2026;

    while (try stdin.takeDelimiter('\n')) |line| {
        var it = mem.tokenizeScalar(u8, line, ' ');

        // Skip "acc ="
        _ = it.next();
        _ = it.next();

        const op: Op = try parseOp(&it);

        if (it.peek() != null) {
            // skip "if acc"
            _ = it.next();
            _ = it.next();

            const compOp = it.next().?;
            const rhs = try parseImm(it.next().?);

            if (mem.eql(u8, compOp, "<")) {
                if (acc >= rhs) continue;
            } else {
                if (acc <= rhs) continue;
            }
        }

        switch (op) {
            .add => |val| acc += val,
            .sub => |val| acc = val - acc,
        }
    }

    std.debug.print("{}\n", .{acc});
}
