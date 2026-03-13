const Nutrient = @import("nutrient.zig").Nutrient;
const NutrientEnum = @import("nutrient.zig").NutrientEnum;
const std = @import("std");
const Unit = @import("unit.zig").Unit;
const Food = @import("../food.zig");
const Interval = @import("../interval.zig");

const FOOD_FILES_CONTENT = [_][]const u8{
    @embedFile("FoodData_Central_foundation_food_json_2025-12-18.json"),
    @embedFile("FoodData_Central_sr_legacy_food_json_2018-04.json"),
};

///In grams
pub const REFERENCE_MASS = 100;

pub const JSONStructure = std.json.ArrayHashMap([]JSONFoodStructure);

pub const JSONFoodStructure = struct {
    foodClass: []const u8,
    description: []const u8,
    foodNutrients: []struct {
        nutrient: struct {
            id: u64,
            number: []const u8,
            name: []const u8,
            unitName: []const u8,
        },
        max: ?f64 = null,
        min: ?f64 = null,
        median: ?f64 = null,
        amount: ?f64 = null,
    },
    // foodAttributes: std.ArrayList(void),
    // nutrientConversionFactors: std.ArrayList(void),
    dataType: []const u8,
    foodCategory: struct {
        description: []const u8,
    },
    // foodPortions: undefined,
    publicationDate: []const u8,
    // inputFoods: std.ArrayList(void),
};

pub const Foods = struct {
    map: std.json.ArrayHashMap(std.json.ArrayHashMap(Food)),
    arena: std.heap.ArenaAllocator,

    const Self = @This();

    pub fn deinit(self: Self) void {
        self.arena.deinit();
    }
};

pub fn getFoods(allocator: std.mem.Allocator, isMale: ?bool) !Foods {
    var arena = std.heap.ArenaAllocator.init(allocator);
    errdefer arena.deinit();

    var finalMap = std.json.ArrayHashMap(std.json.ArrayHashMap(Food)){};

    for (FOOD_FILES_CONTENT) |file_content| {
        const JSONContent: std.json.Parsed(JSONStructure) = try std.json.parseFromSlice(JSONStructure, allocator, file_content, .{
            .ignore_unknown_fields = true,
        });
        defer JSONContent.deinit();

        const foodCategory = blk: {
            const keys = JSONContent.value.map.keys();
            if (keys.len != 1) return error.InvalidFoodFileKeysCount;
            break :blk try arena.allocator().dupe(u8, std.mem.trim(u8, keys[0], &.{' '}));
        };

        const foodCategoryEntry = try finalMap.map.getOrPut(arena.allocator(), foodCategory);
        if (foodCategoryEntry.found_existing) return error.DupplicateFoodCategory;

        const value_ptr = foodCategoryEntry.value_ptr;

        value_ptr.* = std.json.ArrayHashMap(Food){};

        const values = JSONContent.value.map.values();

        for (values) |foods| {
            for (foods) |food| {
                _ = food.dataType;
                var highLevelFood = Food.init_empty(REFERENCE_MASS);

                for (food.foodNutrients) |nutrient| {
                    const value =
                        if (nutrient.min != null and nutrient.max != null) Interval{ .min = nutrient.min.?, .max = nutrient.max.? } else if (nutrient.median) |median| Interval.exact(median) else if (nutrient.amount) |amount| Interval.exact(amount) else continue;

                    const nutrient_name = NutrientEnum.parse(nutrient.nutrient.name) orelse continue; //skip nutrient
                    const nutrient_unit = Unit.parse(nutrient.nutrient.unitName) orelse continue; //skip unknown unit (IU, kJ, sp gr)

                    const high_level_nutrient = Nutrient{ .name = nutrient_name, .unit = nutrient_unit };

                    high_level_nutrient.setValue(&highLevelFood, value, isMale);
                }

                if (value_ptr.map.contains(food.description)) {
                    return error.DupplicateFood;
                }

                const owned_food_description = try arena.allocator().dupe(u8, std.mem.trim(u8, food.description, &.{' '}));

                try value_ptr.map.put(arena.allocator(), owned_food_description, highLevelFood);
            }
        }
    }

    return Foods{ .map = finalMap, .arena = arena };
}

test getFoods {
    var foods = try getFoods(std.testing.allocator, null);
    defer foods.deinit();

    const stderr = std.fs.File.stderr();
    var stderr_writer = stderr.writer(&.{});

    try std.json.Stringify.value(foods.map, .{ .emit_null_optional_fields = false, .whitespace = .indent_4 }, &stderr_writer.interface);
    try stderr.writeAll("\n");
}

// test "Get unique units" {
//     var units = std.ArrayList([]const u8){};
//     defer units.deinit(std.testing.allocator);

//     const JSONContent: std.json.Parsed(JSONStructure) = try std.json.parseFromSlice(JSONStructure, std.testing.allocator, @embedFile("FoodData_Central_foundation_food_json_2025-12-18.json"), .{
//         .ignore_unknown_fields = true,
//     });
//     defer JSONContent.deinit();

//     const values = JSONContent.value.map.values();

//     for (values) |value| {
//         for (value) |food| {
//             blk: for (food.foodNutrients) |nutrient| {
//                 const unit_name = nutrient.nutrient.unitName;

//                 for (units.items) |already_stored_unit| {
//                     if (std.mem.eql(u8, already_stored_unit, unit_name)) {
//                         continue :blk;
//                     }
//                 }

//                 try units.append(std.testing.allocator, unit_name);
//             }
//         }
//     }

//     std.debug.print("Units :\n", .{});

//     for (units.items, 1..) |unit, count| {
//         std.debug.print("{d}. {s}\n", .{ count, unit });
//     }
// }
