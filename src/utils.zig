const std = @import("std");
const Terminal = std.Io.Terminal;

pub const Logger = struct {
    const Level = enum {
        err,
        info,
        debug,
        warn,

        pub fn color(self: Level) Terminal.Color {
            return switch (self) {
                .err => .red,
                .info => .blue,
                .debug => .green,
                .warn => .yellow,
            };
        }
    };
    io: std.Io,
    buf: []u8,

    pub fn init(io: std.Io, buf: []u8) Logger {
        return .{ .io = io, .buf = buf };
    }

    pub fn info(self: *Logger, comptime fmt: []const u8, args: anytype) !void {
        try self.log(.info, fmt, args);
    }

    pub fn log(self: *Logger, comptime level: Level, comptime fmt: []const u8, args: anytype) !void {
        const stderr = try self.io.lockStderr(self.buf, null);
        defer self.io.unlockStderr();

        const tty = stderr.terminal();
        const writer = stderr.file_writer;

        try tty.setColor(level.color());
        try tty.setColor(.bold);
        try writer.interface.writeAll(@tagName(level) ++ ": ");
        try tty.setColor(.reset);

        try writer.interface.print(fmt, args);
        try writer.flush();
    }
};
