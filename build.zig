const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});

    const optimize = b.standardOptimizeOption(.{});

    const run_step = b.step("day", "Runs a specific day's code");

    const day = b.option(u8, "day", "The day number to target") orelse {
        return error.InvalidDay;
    };

    var day_buf: [32]u8 = @splat(0);
    const day_name = std.fmt.bufPrint(&day_buf, "day_{d}", .{day}) catch return error.FormatFailed;

    var path_buf: [32]u8 = @splat(0);
    const day_path = std.fmt.bufPrint(&path_buf, "src/day_{d}.zig", .{day}) catch return error.FormatFailed;

    const cwd: std.Io.Dir = .cwd();

    const exists = blk: {
        cwd.access(b.graph.io, day_path, .{}) catch {
            break :blk false;
        };
        break :blk true;
    };

    if (!exists) {
        return error.DayNotFound;
    }

    const exe = b.addExecutable(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path(day_path),
            .target = target,
            .optimize = optimize,
        }),
        .name = day_name,
    });

    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());
}
