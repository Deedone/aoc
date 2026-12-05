const std = @import("std");
const Io = std.Io;
const print = std.debug.print;


pub fn readInput(filename: []const u8, gpa: std.mem.Allocator, io: Io) ![]u8 {


    const input = try Io.Dir.cwd().readFileAlloc(io, filename, gpa, .limited(1 << 20));

    return input;
}


pub fn splitInto(comptime T: type, contents: []const u8, gpa: std.mem.Allocator) ![]T {

    var lines = std.mem.tokenizeScalar(u8, contents, '\n');
    var count: usize = 0;

    while(lines.next()) |_| {
        count+=1;
    }

    const buf = try gpa.alloc(T, count);

    lines.reset();

    var i: usize = 0;
    while(lines.next()) |line| : (i += 1) {
        buf[i] = try std.fmt.parseInt(T, line, 10);
    }

    return buf;
}

//COMMON STUFF END

const Count = struct {
    val: u32 = 0,
    count: usize = 0
};


fn byCountAsc (_: void, a: Count, b: Count) bool {
    return a.count < b.count;
}

fn byCountDesc (_: void, a: Count, b: Count) bool {
    return a.count > b.count;
}

fn part1(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const io = init.io;

    const inp = try readInput("input.txt", arena, io);
    const values = try splitInto(u32, inp, arena);

    std.mem.sort(u32, values, {},std.sort.asc(u32));

    const counts: []Count = try arena.alloc(Count, values.len);
    @memset(counts, .{});
    var c: Count = .{.val = values[0], .count = 0};
    var i: usize = 0;
    for (values) |v| {

        if (c.val == v) {
            c.count += 1;
        } else {
            counts[i] = c;
            i += 1;
            c.val = v;
            c.count = 1;
        }
    }

    counts[i] = c;

    std.mem.sort(Count, counts, {}, byCountDesc);

    for (counts) |cc| {
        if (cc.val == 0) break;
        print("Val {d}, count {d}\n", .{cc.val, cc.count});
    }

    const answer: u32 = counts[0].val * counts[1].val * counts[2].val;

    print("Answer {d}\n", .{answer});
}

fn part2(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const io = init.io;

    const inp = try readInput("input.txt", arena, io);
    const values = try splitInto(u32, inp, arena);

    std.mem.sort(u32, values, {},std.sort.asc(u32));

    const counts: []Count = try arena.alloc(Count, values.len);
    @memset(counts, .{});
    var c: Count = .{.val = values[0], .count = 0};
    var i: usize = 0;
    for (values) |v| {

        if (c.val == v) {
            c.count += 1;
        } else {
            counts[i] = c;
            i += 1;
            c.val = v;
            c.count = 1;
        }
    }

    counts[i] = c;

    std.mem.sort(Count, counts[0..i], {}, byCountAsc);

    for (counts[0..i]) |cc| {
        if (cc.val == 0) break;
        print("Val {d}, count {d}\n", .{cc.val, cc.count});
    }

    const answer: u32 = counts[0].val * counts[1].val * counts[2].val;

    print("Answer {d}\n", .{answer});
}

pub fn main(init: std.process.Init) !void {
    // try part1(init);
    try part2(init);
}

