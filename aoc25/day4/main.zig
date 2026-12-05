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

fn is_roll(map: std.ArrayList([]u8), x: i32, y: i32) bool {
    if (x < 0 or y < 0)
        return false;
    if (x >= map.items.len or y >= map.items[0].len)
        return false;

    const cell = map.items[@intCast(x)][@intCast(y)];
    return cell == '@' or cell == 'x';
}

fn check_cell(map: std.ArrayList([]u8), x: usize, y: usize) bool {

    var count: usize = 0;

    if ( !is_roll(map, @intCast(x), @intCast(y)) )
        return false;

    for (0..3) |dx| {
        for (0..3) |dy| {
            const xx: i32 = @intCast(x);
            const yy: i32 = @intCast(y);

            const dxx: i32 = @intCast(dx);
            const dyy: i32 = @intCast(dy);

            if (is_roll(map, xx + dxx - 1, yy + dyy - 1)) {
                count += 1;
            }
        }
    }

    return count <= 4;
}

pub fn part1() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    const input = try readInput(allocator, "day4/input");
    std.debug.print("Input size: {d} bytes\n", .{input.len});

    var it = std.mem.splitAny(u8, input, "\n");
    var map = try std.ArrayList([]u8).initCapacity(allocator, 0);

    while (it.next()) |line| {
        if (line.len < 2)
            continue;
        const l: []u8 = try allocator.alloc(u8, line.len);
        std.mem.copyForwards(u8, l, line);
        map.append(allocator, l) catch unreachable;
    }

    std.debug.print("Map size is {} by {}\n", .{map.items.len, map.items[0].len});

    var sum: u32 = 0;

    for (map.items, 0..) |row, x| {
        for (row, 0..) |_, y| {
            if (check_cell(map, x, y)) {
                sum += 1;
            }
        }
    }

    for (map.items, 0..) |row, x| {
        for (row, 0..) |_, y| {
            if (check_cell(map, x, y)) {
                map.items[x][y] = 'x';
            }
        }
        std.debug.print("Row {}: {s}\n", .{x, row});
    }


    std.debug.print("Sum is {d}\n", .{sum});
}

pub fn part2() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    const input = try readInput(allocator, "day4/input");
    std.debug.print("Input size: {d} bytes\n", .{input.len});

    var it = std.mem.splitAny(u8, input, "\n");
    var map = try std.ArrayList([]u8).initCapacity(allocator, 0);

    while (it.next()) |line| {
        if (line.len < 2)
            continue;
        const l: []u8 = try allocator.alloc(u8, line.len);
        std.mem.copyForwards(u8, l, line);
        map.append(allocator, l) catch unreachable;
    }

    std.debug.print("Map size is {} by {}\n", .{map.items.len, map.items[0].len});

    var sum: u32 = 0;
    var found = true;

    var i: usize = 0;
    while (found) {
        // std.debug.print("Iteration {}\n\n\n", .{i});
        i += 1;
        found = false;
        for (map.items, 0..) |row, x| {
            for (row, 0..) |_, y| {
                if (check_cell(map, x, y)) {
                    sum += 1;
                    map.items[x][y] = 'x';
                    found = true;
                }
            }
            // std.debug.print("Row {}: {s}\n", .{x, row});
        }

        for (map.items, 0..) |row, x| {
            for (row, 0..) |c, y| {
                if (c == 'x') {
                    map.items[x][y] = '.';
                }
            }
        }
    }


    std.debug.print("Sum is {d}\n", .{sum});
}

pub fn main() !void {
    // try part1();
    try part2();
}
