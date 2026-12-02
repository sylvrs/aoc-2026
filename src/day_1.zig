/// https://adventofcode.com/2026/day/1
const std = @import("std");
const Logger = @import("utils.zig").Logger;

const input = @embedFile("assets/day_1_input.txt");

const KeyValueMap = std.array_hash_map.Auto(usize, usize);

const RequestedKeys = 3;

// 1. Iterate through list and create KV pairs for ID -> instances
// 2. Sort list
// 3. Get 3 largest instances and multiply keys together
pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();

    var terminal_buf: [32]u8 = undefined;
    var terminal = Logger.init(init.io, &terminal_buf);

    // Create a map
    var map: KeyValueMap = .empty;
    defer map.deinit(allocator);

    // Iterate over all lines in our input file
    var iterator = std.mem.splitAny(u8, input, "\r\n");
    while (iterator.next()) |line| {
        if (line.len == 0) continue;

        const value = try std.fmt.parseInt(usize, line, 0);

        const instances = map.get(value) orelse 0;
        try map.put(allocator, value, instances + 1);
    }

    // Create a context type to pass to our map sorting function
    const C = struct {
        values: []usize,
        // `map.sort` requires `lessThan` to be defined for sorting
        // In this case, we're sorting from largest -> smallest
        pub fn lessThan(ctx: @This(), a_index: usize, b_index: usize) bool {
            return ctx.values[a_index] > ctx.values[b_index];
        }
    };

    map.sort(C{ .values = map.values() });

    // Step 1: Calculate the multiplication of the three _most_ common keys
    var most_common_result: usize = 1;
    const most_common_keys = map.keys()[0..RequestedKeys];
    for (most_common_keys) |key| {
        most_common_result *= key;
    }

    // Step 2: Calculate the multiplication of the three _least_ common keys
    var least_common_result: usize = 1;
    const least_common_keys = map.keys()[(map.count() - RequestedKeys)..];
    for (least_common_keys) |key| {
        least_common_result *= key;
    }

    try terminal.info("Most common multiplication result is: {d}\n", .{most_common_result});
    try terminal.info("Least common multiplication result is: {d}\n", .{least_common_result});
}
