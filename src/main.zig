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

    var stdout = std.fs.File.stdout().writer(&.{});
    var stdout_writer = &stdout.interface;

    for (foods.map.map.keys(), foods.map.map.values(), 1..) |food_category_name, food_category_foods, count| {
        try stdout_writer.print("{d}. {s}\n", .{ count, food_category_name });

        for (food_category_foods.map.keys(), 1..) |food_name, food_category_food_count| {
            try stdout_writer.print("{d}. {d}. {s}\n", .{ count, food_category_food_count, food_name });
        }

        try stdout_writer.print("\n", .{});
    }

    try stdout_writer.print("\n\n", .{});

    var finalFood = Food.init_empty(0);

    {
        const egg = foods.map.map.values()[0].map.get("Eggs, Grade A, Large, egg whole").?;
        const sardine = foods.map.map.values()[1].map.get("Fish, sardine, Atlantic, canned in oil, drained solids with bone").?;
        const chickenLiver = foods.map.map.values()[1].map.get("Chicken, liver, all classes, raw").?;
        const chickenHeart = foods.map.map.values()[1].map.get("Chicken, heart, all classes, raw").?;
        // const ground_beef = foods.map.map.values()[1].map.get("Beef, ground, 85% lean meat / 15% fat, raw (Includes foods for USDA's Food Distribution Program)").?;

        finalFood = Food.addArray(&.{ egg.for_mass(300), sardine.for_mass(200), chickenLiver.for_mass(50), chickenHeart });
    }

    const rdi = RDI{ .age = 40, .genderData = .female, .preferredWeightUnit = "kg", .proneToKidneyStones = false, .weight = null };

    try Food.compareToRDIAndTUL(finalFood, rdi.getRDI(), stdout_writer);
}
