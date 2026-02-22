const std = @import("std");
const Food = @import("../food.zig");
const Interval = @import("../interval.zig");
const comptime_foods_mod = @import("comptime_foods.zig");
const Nutrient = @import("nutrient.zig").Nutrient;

pub const FoodCSVValue = struct {
    name: []const u8,
    food_category: u8,
    publication_year: u64,
    publication_month: u8,
    publication_day: u8,
};

pub fn getFoodCSV(allocator: std.mem.Allocator) !std.AutoHashMap(u32, FoodCSVValue) {
    const full_food_csv_array = comptime try comptime_foods_mod.getFoodCSVArray();

    var foods = std.AutoHashMap(u32, FoodCSVValue).init(allocator);

    for (full_food_csv_array) |food| {
        try foods.put(food.id, food.value);
    }

    return foods;
}

///Caller must free returned memory
pub fn getNutrientCSV(allocator: std.mem.Allocator) !std.AutoHashMap(u16, Nutrient) {
    const nutrients_array = comptime try comptime_foods_mod.getNutrientCSVArray();

    var nutrients = std.AutoHashMap(u16, Nutrient).init(allocator);

    for (nutrients_array) |line| {
        try nutrients.put(line.id, line.value);
    }

    return nutrients;
}

///Caller must free returned memory
pub fn getFoodNutrientCSV(allocator: std.mem.Allocator, isMale: ?bool) !std.AutoHashMap(u32, Food) {
    const food_nutrients_array = if (isMale) |unwrap| switch (unwrap) {
        inline else => |value| try comptime_foods_mod.getFoodNutrientCSVArray(value),
    } else try comptime_foods_mod.getFoodNutrientCSVArray(null);

    var food_nutrients = std.AutoHashMap(u32, Food).init(allocator);

    for (food_nutrients_array) |food| {
        try food_nutrients.put(food.id, food.value);
    }

    return food_nutrients;
}

pub fn getFoodNutrientStringCSV(allocator: std.mem.Allocator, isMale: ?bool) !std.StringArrayHashMap(Food) {
    const full_foods_array = try comptime_foods_mod.getFoodNutrientStringCSVArray(isMale);

    var full_foods = std.StringArrayHashMap(Food).init(allocator);

    for (full_foods_array) |full_food| {
        try full_foods.put(full_food.name, full_food.value);
    }

    return full_foods;
}

test "Print foods" {
    var foods = try getFoodNutrientStringCSV(std.testing.allocator, null);
    defer foods.deinit();

    const stderr = std.fs.File.stderr();
    var stderr_writer = stderr.writer(&.{});

    var food_iterator = foods.data.iterator();

    while (food_iterator.next()) |entry| {
        std.debug.print("{s} :\n", .{entry.key_ptr.*});

        try std.json.Stringify.value(entry.value_ptr.*, .{ .emit_null_optional_fields = false, .whitespace = .indent_4 }, &stderr_writer.interface);

        std.debug.print("\n", .{});
    }
}
