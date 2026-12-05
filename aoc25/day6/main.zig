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

const Mem = struct {
    add: u64,
    mul: u64,
};

pub fn getLen(nums: *std.mem.SplitIterator(u8)) !u64 {
    var len: u64 = 0;
    for (nums) |_| {
        len += 1;
    }
    nums.reset();
    return len;
}

pub fn part1() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    const input = try readInput(allocator, "day6/input");
    std.debug.print("Input size: {d} bytes\n", .{input.len});
    var sum: u64 = 0;

    const lines = std.mem.splitAny(u8, input, "\n");

    const nums_len = std.mem.splitAny(u8, lines.next(), " ");
    lines.reset();
    const len = try getLen(nums_len);


    var mem = try allocator.alloc(Mem, len);

    for (mem) |*m| {
        m.add = 0;
        m.mul = 1;
    }

    for (lines) |line| {
        if (line.len == 0) continue;

        const nums = std.mem.splitAny(u8, line, " ");

        for (nums, 0..) |num, i| {
            const n = try std.fmt.parseInt(u64, num, 10);

            mem[i].add += n;
            mem[i].mul *= n;
        }


    }


    std.debug.print("Sum: {}\n", .{sum});
}

pub fn part2() !void {

}

pub fn main() !void {
    try part1();
    try part2();
}
