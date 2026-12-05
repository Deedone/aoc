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


const TREE: u8 = '#';
fn isSquare(grid: [][]const u8, y: usize, x:usize, size: usize) bool {

    if (y + size >= grid.len) return false;
    if (x + size >= grid[0].len) return false;

    return grid[y][x] == TREE and
           grid[y][x + size] == TREE and
           grid[y + size][x] == TREE and
           grid[y + size][x + size] == TREE;

}

fn part1(input: []const u8, gpa: std.mem.Allocator) !u32 {
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(gpa);


    var it = std.mem.tokenizeScalar(u8, input, '\n');
    
    while (it.next()) |line| try rows.append(gpa, line);
    const grid = rows.items;


    var count: u32 = 0;

    for (0..grid.len) |y| {
        for (0..grid[0].len) |x| {
            if (grid[y][x] != TREE) continue;

            for (1..grid.len) |size| {
                if (isSquare(grid, y, x, size)) {
                    // print("Found square at ({d}, {d}) with size {d}\n", .{y, x, size});
                    count += 1;
                }
            }
        }
    }

    return count;

}

fn isSquareRot(grid: [][]const u8, y: usize, x:usize, size: usize, rot:usize) bool {

    if (y + rot >= grid.len) return false;
    if (x + size < rot) return false;
    if (x + size - rot >= grid[0].len) return false;

    if (y + size < rot) return false;
    if (y + size - rot >= grid.len) return false;
    if (rot > x) return false;

    if (y + size >= grid.len) return false;
    if (x + size < rot*2) return false;
    if (x + size - rot*2 >= grid[0].len) return false;


    return grid[y][x] == TREE and
           grid[y + rot][x + size - rot] == TREE and
           grid[y + size - rot][x - rot] == TREE and
           grid[y + size][x + size - rot*2] == TREE;

}

fn part2(input: []const u8, gpa: std.mem.Allocator) !u32 {
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(gpa);


    var it = std.mem.tokenizeScalar(u8, input, '\n');
    
    while (it.next()) |line| try rows.append(gpa, line);
    const grid = rows.items;


    var count: u32 = 0;

    for (0..grid.len) |y| {
        for (0..grid[0].len) |x| {
            if (grid[y][x] != TREE) continue;

            for (1..grid.len) |size| {
                for (0..size) |rot| {
                    if (isSquareRot(grid, y, x, size, rot)) {
                        // print("Found square at ({d}, {d}) with size {d} rot {d}\n", .{y, x, size, rot});
                        count += 1;
                    }
                }
            }
        }
    }

    return count;
}

pub fn main(init: std.process.Init) !void {
    const arena: std.mem.Allocator = init.arena.allocator();
    const io = init.io;

    const input = try readInput("input.txt", arena, io);

    const p1 = try part1(input, arena);
    const p2 = try part2(input, arena);

    print("Part 1: {d}\nPart 2: {d}\n", .{p1, p2});
}


test "p1" {
    const gpa = testing.allocator;
    const Case = struct {in: []const u8, want: u32};
    const cases = [_]Case {
        .{
            .in = 
                \\#...#
                \\.....
                \\.....
                \\.....
                \\#...#
                ,
            .want = 1
        },
        .{
            .in = 
                \\#.###
                \\.##.#
                \\##.##
                \\.#.#.
                \\.##.#
                ,
            .want = 1
        },
        .{
            .in = 
                \\.##..
                \\.##.#
                \\.....
                \\#.##.
                \\..##.
                ,
            .want = 2
        },
        .{
            .in = 
                \\#.#.#
                \\.....
                \\#.#.#
                \\.....
                \\#.#.#
                ,
            .want = 5
        },
    };

    for (cases, 0..) |c, i| {
        errdefer print("Case {d} failed\n", .{i});
        try testing.expectEqual(c.want, part1(c.in, gpa));
    }
}

test "p2" {
    const gpa = testing.allocator;
    const Case = struct {in: []const u8, want: u32};
    const cases = [_]Case {
        .{
            .in = 
                \\#...#
                \\.....
                \\.....
                \\.....
                \\#...#
                ,
            .want = 1
        },
        .{
            .in = 
                \\.#...
                \\....#
                \\.....
                \\#....
                \\...#.
                ,
            .want = 1
        },
        .{
            .in = 
                \\..#..
                \\.....
                \\#...#
                \\.....
                \\..#..
                ,
            .want = 1
        },
        .{
            .in = 
                \\....#..
                \\.......
                \\#......
                \\.......
                \\......#
                \\.......
                \\..#....
                ,
            .want = 1
        },
        .{
            .in = 
                \\#..#..#
                \\.......
                \\.......
                \\#..#..#
                \\.......
                \\.......
                \\#..#..#
                ,
            .want = 6
        },
        .{
            .in = 
                \\..#....
                \\....#..
                \\.#....#
                \\...#...
                \\#....#.
                \\..#....
                \\....#..
                ,
            .want = 6
        },
        .{
            .in = 
                \\#######
                \\#######
                \\#######
                \\#######
                \\#######
                \\#######
                \\#######
                ,
            .want = 196
        },
    };

    for (cases, 0..) |c, i| {
        errdefer print("Case {d} failed\n", .{i});
        try testing.expectEqual(c.want, part2(c.in, gpa));
    }
}
