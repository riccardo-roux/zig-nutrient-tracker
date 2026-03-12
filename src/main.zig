const std = @import("std");
const Foods = @import("foods/foods.zig");
const Food = @import("food.zig");
const RDI = @import("rdi.zig").RDI;

comptime {
    _ = @import("foods/foods.zig");
}

pub fn main() !void {
    var GPA = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = GPA.deinit();

    const allocator = GPA.allocator();

    var foods = try Foods.getFoods(allocator, null);
    defer foods.deinit();

    for (foods.map.map.keys(), 1..) |food_name, count| {
        std.debug.print("{d}. {s}\n", .{ count, food_name });
    }

    std.debug.print("\n\n", .{});

    const egg = foods.map.map.get("Eggs, Grade A, Large, egg whole").?;

    const rdi = RDI{ .age = 30, .genderData = .pregnantFemale, .preferredWeightUnit = "kg", .proneToKidneyStones = false, .weight = null };

    Food.compareToRDIAndTUL(egg, rdi.getRDI());
}
