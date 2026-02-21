const std = @import("std");

comptime {
    _ = @import("foods/foods.zig");
}

pub fn main() !void {
    var GPA = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = GPA.deinit();

    const allocator = GPA.allocator();
    _ = allocator;
}
