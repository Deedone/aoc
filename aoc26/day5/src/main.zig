const std = @import("std");
const Io = std.Io;
const print = std.debug.print;
const testing = std.testing;


pub fn readInput(filename: []const u8, gpa: std.mem.Allocator, io: Io) ![]u8 {


    const input = try Io.Dir.cwd().readFileAlloc(io, filename, gpa, .limited(1 << 20));

    return input;
}

//COMMON STUFF END


const OpType = enum {
    num,
    mul,
    div,
    swap,
    oct,
    bksp
};

const Op = struct {
    t: OpType,
    arg1: u8,
    arg2: u8,

    pub fn init(t: OpType, a: u8, b:u8) Op {
        return .{
            .t = t,
            .arg1 = a,
            .arg2 = b
        };
    }

    fn replace(self: Op, input:u32) u32 {
        var buf: [256]u8 = undefined;
        
        const s = std.fmt.bufPrint(&buf, "{d}", .{input}) catch unreachable;
        std.mem.replaceScalar(u8, s, '0' + self.arg1, '0' + self.arg2);

        return std.fmt.parseInt(u32, s, 10) catch 0;

    }

    fn oct(input:u32) u32 {
        var buf: [256]u8 = undefined;
        
        const s = std.fmt.bufPrint(&buf, "{o}", .{input}) catch unreachable;

        return std.fmt.parseInt(u32, s, 10) catch 0;

    }

    pub fn apply(self: Op, input: u32)  u32 {
        return switch (self.t) {
            .num  => input * 10 + self.arg1,
            .mul  => input * self.arg1,
            .div  => input / self.arg1,
            .swap => self.replace(input),
            .oct  => Op.oct(input),
            .bksp => input / 10,
        };
    }

    pub fn format(self: Op, w: *std.Io.Writer) !void {
        switch (self.t) {
            .num => try w.print("{d}", .{self.arg1}),
            .mul => try w.print("*{d}", .{self.arg1}),
            .div => try w.print("/{d}", .{self.arg1}),
            .swap => try w.print("{d}=>{d}", .{self.arg1, self.arg2}),
            .oct => try w.print("oct", .{}),
            .bksp => try w.print("bksp", .{}),
        }
    }
};

fn parseOps(gpa: std.mem.Allocator, input: []const u8) !std.ArrayList(Op) {

    var list: std.ArrayList(Op) = .empty;

    var bits = std.mem.tokenizeScalar(u8, input, ' ');

    while (bits.next()) |bit| {
        const real = bit[1..bit.len-1]; //Remove braces

        if (real.len == 1) {
            const arg1 = real[0] - '0';
            try list.append(gpa, Op.init(.num, arg1, 0));
            continue;
        }
        if (real[0] == '*') {
            const arg1 = real[1] - '0';
            try list.append(gpa, Op.init(.mul, arg1, 0));
            continue;
        }
        if (real[0] == '/') {
            const arg1 = real[1] - '0';
            try list.append(gpa, Op.init(.div, arg1, 0));
            continue;
        }
        if (real[0] == 'o') {
            try list.append(gpa, Op.init(.oct, 0, 0));
            continue;
        }
        if (real[0] == 'b') {
            try list.append(gpa, Op.init(.bksp, 0, 0));
            continue;
        }

        const arg1 = real[0] - '0';
        const arg2 = real[3] - '0';
        try list.append(gpa, Op.init(.swap, arg1, arg2));
    }

    return list;
}

fn getAllMutations(ops: std.ArrayList(Op), start: u32, depth: u32, maxdepth: u32, results: *std.AutoHashMap(u32, void)) !void {
    if (depth == maxdepth) return;

    for (ops.items) |op| {
        const res = op.apply(start);
        if (res > 9999) continue; //Skip >4 digits
        //Stop loops, only for small depth because we are doing dfs
        if (results.contains(res) and maxdepth > 10) continue;

        try results.put(res, {});

        try getAllMutations(ops, res, depth + 1, maxdepth, results);
    }
}

fn part1(input: []const u8, gpa: std.mem.Allocator) !u32 {

    const ops = try parseOps(gpa, input);
    var map :std.AutoHashMap(u32, void) = .init(gpa);

    print("Parsed ops:\n", .{});

    for (ops.items) |op| {
        print("{f} ", .{op});
    }
    print("\n", .{});


    try getAllMutations(ops, 0, 0, 3,&map);

    var it = map.keyIterator();

    var sum: u32 = 0;
    while (it.next()) |val| {
        sum += val.*;
    }

    return sum;
}


fn part2(input: []const u8, gpa: std.mem.Allocator) !u32 {
    const ops = try parseOps(gpa, input);
    var map :std.AutoHashMap(u32, void) = .init(gpa);

    print("Parsed ops:\n", .{});

    for (ops.items) |op| {
        print("{f} ", .{op});
    }
    print("\n", .{});


    // Go brrr
    try getAllMutations(ops, 0, 0, 9999,&map);

    var it = map.keyIterator();

    var sum: u32 = 0;
    while (it.next()) |val| {
        sum += val.*;
    }

    return sum;
}

pub fn main(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const io = init.io;

    const input = try readInput("input.txt", arena, io);

    const p1 = try part1(input, arena);
    const p2 = try part2(input, arena);

    print("Part 1: {d}\nPart 2: {d}\n", .{p1, p2});
}


test "p2" {
    const Case = struct {op: Op, in:u32, want: u32};
    const cases = [_]Case {
        .{
            .op = Op.init(.num, 1, 0),
            .in = 0,
            .want = 1,
        },
        .{
            .op = Op.init(.num, 1, 0),
            .in = 1,
            .want = 11,
        },
        .{
            .op = Op.init(.mul, 2, 0),
            .in = 3,
            .want = 6,
        },
        .{
            .op = Op.init(.div, 7, 0),
            .in = 118,
            .want = 16,
        },
        .{
            .op = Op.init(.swap, 0, 8),
            .in = 808,
            .want = 888,
        },
        .{
            .op = Op.init(.swap, 0, 8),
            .in = 0,
            .want = 8,
        },
        .{
            .op = Op.init(.oct, 0, 8),
            .in = 123,
            .want = 173,
        },
        .{
            .op = Op.init(.bksp, 0, 8),
            .in = 26,
            .want = 2,
        },
        .{
            .op = Op.init(.bksp, 0, 8),
            .in = 2,
            .want = 0,
        },
    };

    for (cases, 0..) |c, i| {
        errdefer print("Case {d} failed\n", .{i});
        try testing.expectEqual(c.want, c.op.apply(c.in));
    }
}

