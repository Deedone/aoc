const std = @import("std");
const Io = std.Io;
const print = std.debug.print;
const testing = std.testing;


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
const ANY: u8 = '?';



fn checkModify(input: []const u8, pattern: []u8) bool {

    var start:usize = 0;
    const size = pattern.len;

    while (start < input.len) {
        for (0..size) |i| {
            if (start + i >= input.len) continue; //Trailing end whatever

            if (input[start + i] == pattern[i]) continue; // All good matching

            if (input[start + i] != ANY and pattern[i] != ANY) return false; // Not gonna work, bail out

            if (input[start + i] != ANY) pattern[i] = input[start + i]; // Commit to one letter
        }

        start += size;
    }

    return true;
}

fn findMinSubset(input: []const u8) u32 {

    var buf: [2048]u8 = undefined;

    for (1..input.len) |size| {
        const pattern = buf[0..size];
        @memset(pattern, ANY);

        const res = checkModify(input, pattern);

        if (res) {
            print("Input {s} pattern {s} of size {d}\n", .{input, pattern, size});
            return @intCast(size);
        }
    }

    return @intCast(input.len);

}

fn part1(input: []const u8, gpa: std.mem.Allocator) !u32 {
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(gpa);


    var it = std.mem.tokenizeScalar(u8, input, '\n');
    var sum:u32 = 0;
    
    while (it.next()) |line| {
        sum += findMinSubset(line);
    }

    return sum;
}


// fn part2(input: []const u8, gpa: std.mem.Allocator) !u32 {
// }

pub fn main(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const io = init.io;

    const input = try readInput("input.txt", arena, io);

    const p1 = try part1(input, arena);
    // const p2 = try part2(input, arena);

    print("Part 1: {d}\nPart 2: {d}\n", .{p1, 0});
}


test "p2" {
    const Case = struct {in: []const u8, want: u32};
    const cases = [_]Case {
        .{
            .in = "rgbrgbrgbr" ,
            .want = 3
        },
        .{
            .in = "?rv" ,
            .want = 2
        },
        .{
            .in = "o??v???y",
            .want = 5
        },
        .{
            .in = "??bg?v??",
            .want = 4
        },
        .{
            .in = "??b?????",
            .want = 1
        },
        .{
            .in = "???",
            .want = 1
        },
        .{
            .in = "rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r",
            .want = 16
        },
    };

    for (cases, 0..) |c, i| {
        errdefer print("Case {d} failed\n", .{i});
        try testing.expectEqual(c.want, findMinSubset(c.in));
    }
}

