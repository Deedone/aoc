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

const PERIOD = 100;
fn turnDial(pos:u32, cmd: []const u8, zerocount: *u32) !u32 {

    if (cmd.len == 0)
        return pos;

    const dir = cmd[0];
    const amountstr = cmd[1..];
    const amount = try std.fmt.parseInt(i32, amountstr, 10);

    var i:u32 = 0;


    var newpos:i32 = @intCast(pos);
    while (i < amount) : (i += 1) {
        if (dir == 'L')
            newpos -= 1;
        if (dir == 'R')
            newpos += 1;

        if (newpos == 100) {
            newpos = 0;
            zerocount.* += 1;
        } else if (newpos == -1) {
            newpos = 99;
        } else if (newpos == 0) {
            zerocount.* += 1;
        }
    }

    return @intCast(newpos);
}

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    std.debug.print("All your {s} are belong to us.\n", .{"codebase"});

    const input = try readInput(allocator, "day1/input");

    std.debug.print("Input size: {d} bytes\n", .{input.len});
    // std.debug.print("Input preview: {s}\n", .{input});

    var pos:u32 = 50;
    var zerocounter:u32 = 0;
    var it = std.mem.splitAny(u8, input, "\n");
    while (it.next()) |line| {
        pos = try turnDial(pos, line, &zerocounter);
        std.debug.print("New pos is {}\n", .{pos});
    }

    std.debug.print("Final pos is {}, zero hit count is {}\n", .{pos, zerocounter});
}
