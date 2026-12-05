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


const colors = "roygbv";
const SIZE:u32 = colors.len;
fn pos(c: u8) u32 {
    return @intCast(std.mem.indexOfScalar(u8, colors, c).?);
}

fn distance(from: u8, to: u8) u32 {
    
    if (from == to) return SIZE;
    return (pos(to) + SIZE - pos(from)) % SIZE;
}

fn part1(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const io = init.io;

    const inp = try readInput("input.txt", arena, io);


    var prev: u8 = 'r';
    var dist: u32 = 0;

    for (inp) |next|  {
        const d = distance(prev, next);
        dist += d;

        print("Dist from {c} to {c} is {d}\n", .{prev, next, d});
        prev = next;
    }

    print("Total dist {d}\n", .{dist});
}

//==========================================
const optimal = "rvbgyo";

fn cmp(_: void, a: u8, b: u8) bool {
    return std.mem.indexOfScalar(u8, optimal, a).? < std.mem.indexOfScalar(u8, optimal, b).?;
}

fn part2(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const io = init.io;

    const inp = try readInput("input.txt", arena, io);
    const trimmed = std.mem.trimEnd(u8, inp, "\n ");

    const line = inp[0..trimmed.len];


    std.mem.sort(u8, line, {}, cmp);

    print("Sorted program is {s}\n", .{line});
    var prev: u8 = 'r';
    var dist: u32 = 0;

    for (line) |next|  {
        const d = distance(prev, next);
        dist += d;

        // print("Dist from {c} to {c} is {d}\n", .{prev, next, d});
        prev = next;
    }

    print("Total dist {d}\n", .{dist});
}

pub fn main(init: std.process.Init) !void {
    // try part1(init);
    try part2(init);
}

