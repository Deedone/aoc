const std = @import("std");


pub fn build_one_day(b: *std.Build, day: []const u8) void {
    const src = std.fs.path.join(b.allocator, &.{day, "main.zig"}) catch unreachable;
    const exe = b.addExecutable(.{
        .name = day,
        .root_module = b.createModule(.{
            .root_source_file = b.path(src),
            .target = b.graph.host,
        })
    });

    b.installArtifact(exe);

    const run = b.addRunArtifact(exe);

    var desc: [128]u8 = undefined;
    const desc2 = std.fmt.bufPrint(&desc, "Run {s}", .{exe.name}) catch "";
    const run_step = b.step(day, desc2);
    run_step.dependOn(&run.step);
}

pub fn build(b: *std.Build) !void {
    
    var buf: [10]u8 = undefined;
    for (1..7) |day| {
        const dayname = try std.fmt.bufPrint(&buf, "day{d}", .{day});
        build_one_day(b, dayname);
    }
}
