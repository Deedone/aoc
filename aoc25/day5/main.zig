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

const InvalidInput = error{InvalidString};

const Range = struct {
    start: u64,
    end: u64,

    fn fromString(str: []const u8) !Range {

        var it = std.mem.splitAny(u8, str, "-");

        const s = it.next() orelse return InvalidInput.InvalidString;
        const e = it.next() orelse return InvalidInput.InvalidString;

        const start = try std.fmt.parseInt(u64, s, 10);
        const end = try std.fmt.parseInt(u64, e, 10);

        return Range{
            .start = start,
            .end = end,
        };
    }

    fn checkId(self:  Range, id: u64) bool {
       return id >= self.start and id <= self.end;
    }
};

const Ranges = std.ArrayList(Range);

pub fn part1() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    const input = try readInput(allocator, "day5/input");
    std.debug.print("Input size: {d} bytes\n", .{input.len});

    var ranges = try Ranges.initCapacity(allocator, 0);
    var it = std.mem.splitAny(u8, input, "\n");
    var sum: u64 = 0;

    var filling = true;
    outer: while (it.next()) |line| {

        if (line.len == 0) {
            filling = false;
            continue;
        }

        if (filling) {
            const range = try Range.fromString(line);
            try ranges.append(allocator, range);
        } else {
            const id = try std.fmt.parseInt(u64, line, 10);
            std.debug.print("Checking ID: {s}\n", .{line});

            for (ranges.items) |range| {
                if (range.checkId(id)) {
                    std.debug.print("Fresh ID: {d} is in range {d}-{d}\n", .{id, range.start, range.end});
                    sum += 1;
                    continue :outer;
                }
            }
        }
    }

    std.debug.print("Sum: {}\n", .{sum});
}

fn comparator(_:@TypeOf(.{}), lhs: Range, rhs: Range) bool {
    return lhs.start < rhs.start;
}

//Fuck this
fn merge(ranges: *Ranges) void {
    var elems = ranges.items;

    std.debug.print("Merging {d} ranges\n", .{elems.len});
    std.mem.sort(Range,  elems, .{}, comparator);

    for (elems[1..], 1..) |*elem, i| {
        const prev = &elems[i - 1];

        if (prev.start < elem.start and prev.end > elem.end) {
            elem.start = prev.start;
            elem.end = prev.end;
            prev.start = 0;
            prev.end = 0;
            continue;
        }

        if (prev.end == elem.end and prev.start == elem.start) {
            prev.end = 0;
            prev.start = 0;
            continue;
        }

        if (prev.start == elem.start) {
            elem.end = @max(prev.end, elem.end);
            prev.end = 0;
            prev.start = 0;
        }
        if (prev.end >= elem.start) {
            prev.end = elem.start - 1;
        }
    }
}

pub fn part2() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    const input = try readInput(allocator, "day5/input");
    std.debug.print("Input size: {d} bytes\n", .{input.len});

    var ranges = try Ranges.initCapacity(allocator, 0);
    var it = std.mem.splitAny(u8, input, "\n");
    var sum: u64 = 0;

    var filling = true;
    outer: while (it.next()) |line| {

        if (line.len == 0) {
            filling = false;
            merge(&ranges);
            continue;
        }

        if (filling) {
            const range = try Range.fromString(line);
            try ranges.append(allocator, range);
        } else {
            for (ranges.items) |range| {
                std.debug.print("Range: {d}-{d}\n", .{range.start, range.end});
                if (range.start == 0 and range.end == 0) {
                    continue;
                }
                sum += (range.end - range.start) + 1;
            }
            break :outer;
        }
    }

    std.debug.print("Sum: {}\n", .{sum});
}

pub fn main() !void {
    // try part1();
    try part2();
}
