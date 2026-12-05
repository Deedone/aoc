const std = @import("std");


fn readInput(allocator: std.mem.Allocator, path: []const u8) ![]u8 {
    const file = try std.fs.cwd().openFile(path, .{.mode = .read_only});
    defer file.close();
    const stat = try file.stat();
    const size = stat.size;

    const buf = try allocator.alloc(u8, size);

    _ = try file.read(buf);

    return buf;
}

// var b : usize = 0;
// var size : usize = 1;
// while (b < number.len - 1) : (b += 1) {
//     sizeloop: while (size <= (number.len - b) / 2 ) : (size += 1) {
//         var j: usize = 0;
//         while (j < size):(j += 1) {
//             if (number[b + j] != number[b + j + size]) {
//                 continue :sizeloop;
//             }
//             std.debug.print("Found fake id {s}\n", .{number});
//             count += 1;
//             continue :outer;
//         }
//     }
// }

fn check_range(start: u64, end: u64) u64 {
    var i = start;
    var count: u64 = 0;
    const max_len = 32;

    var buf: [max_len]u8 = undefined;

    outer: while (i <= end) : (i += 1) {
        const number = std.fmt.bufPrint(&buf, "{d}", .{i}) catch unreachable;

        // std.debug.print("Checking number {s}\n", .{number});

        // if (@mod(number.len, 2) == 1)
        //     continue;
        const half = number.len / 2;

        // sizeloop: while (size <= half) : (size += 1) {
        sizeloop: for (1..half+1) |size| {
            if (@mod(number.len, size) != 0)
                continue;
            const pats = number.len / size;

            // while (j < size) : (j += 1) {
            for (0..size) |j| {
                const c = number[j];
                for (0..pats) |pat| {
                    if (c != number[j + pat * size]) {
                        continue :sizeloop;
                    }
                }
            }

            std.debug.print("Found fake id {s}\n", .{number});
            count += i;
            continue :outer;
        }
    }

    return count;
}

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    var sum: u64 = 0;

    const input = try readInput(allocator, "day2/input");

    std.debug.print("Input size: {d} bytes\n", .{input.len});

    var it = std.mem.splitAny(u8, input, ",");
    while (it.next()) |line| {
        // std.debug.print("Line: {s}\n", .{line});
        var it2 = std.mem.splitAny(u8, line, "-");
        const a = it2.next().?;
        const b = it2.next().?;
        // std.debug.print("A: {s}, B: {s}\n", .{a, b});
        const start = std.fmt.parseInt(u64, a, 10) catch unreachable;
        const end = std.fmt.parseInt(u64, std.mem.trimEnd(u8, b, "\n "), 10) catch unreachable;
        std.debug.print("Start: {d}, End: {d}\n", .{start, end});

        const count = check_range(start, end);
        std.debug.print("Count: {d}\n", .{count});
        sum += count;
    }

    std.debug.print("Final: {d}\n", .{sum});
}
