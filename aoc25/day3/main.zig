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

pub fn get_joltage(input: []const u8) !u32 {
    var max: u8 = 0;
    var imax: usize = 0;

    for (input[0..input.len - 1], 0..) |c, i| {
        const jolt = c - '0';

        if (jolt > max) {
            max = jolt;
            imax = i;
        }
    }

    var max2: u8 = 0;
    for (input[imax+1..]) |c| {
        const jolt = c - '0';

        if (jolt > max2) {
            max2 = jolt;
        }
    }

    const final = [_]u8{'0' + max, '0' + max2};


    return std.fmt.parseInt(u32, &final, 10);
}

pub fn part1() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    var sum: u64 = 0;

    const input = try readInput(allocator, "day3/input");

    std.debug.print("Input size: {d} bytes\n", .{input.len});

    var it = std.mem.splitAny(u8, input, "\n");
    while (it.next()) |line| {
        std.debug.print("Line: {s}\n", .{line});

        const line2 = std.mem.trimEnd(u8, line, " \n");
        if (line.len < 2)
            continue;

        const jolt = try get_joltage(line2);

        std.debug.print("Joltage: {d}\n", .{jolt});
        sum += jolt;
    }

    std.debug.print("Final: {d}\n", .{sum});
}

pub fn get_joltage2(input: []const u8) !u64 {
    const steps = 12;
    var buf: [steps]u8 = undefined;


    var imax: usize = 0;
    for (0..steps) |step| {
        var max: u8 = 0;

        for (input[imax..input.len - 11 + step], imax..) |c, i| {
            const jolt = c - '0';

            if (jolt > max) {
                max = jolt;
                imax = i;
            }
        }

        buf[step] = '0' + max;
        imax += 1;
    }

    return std.fmt.parseInt(u64, &buf, 10);
}

pub fn part2() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    var sum: u64 = 0;

    const input = try readInput(allocator, "day3/input");

    std.debug.print("Input size: {d} bytes\n", .{input.len});

    var it = std.mem.splitAny(u8, input, "\n");
    while (it.next()) |line| {
        std.debug.print("Line: {s}\n", .{line});

        const line2 = std.mem.trimEnd(u8, line, " \n");
        if (line.len < 2)
            continue;

        const jolt = try get_joltage2(line2);

        std.debug.print("Joltage: {d}\n", .{jolt});
        sum += jolt;
    }

    std.debug.print("Final: {d}\n", .{sum});
}

pub fn main() !void {
    try part1();
    try part2();
}
