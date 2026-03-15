const Nutrient = @import("nutrient.zig").Nutrient;
const NutrientEnum = @import("nutrient.zig").NutrientEnum;
const std = @import("std");
const Unit = @import("unit.zig").Unit;
const Food = @import("../food.zig");
const Interval = @import("../interval.zig");

const FoodWithDescription = struct {
    allocator: std.mem.Allocator,
    description: []u8,
    food: Food,

    const Self = @This();

    pub fn deinit(self: Self) void {
        self.allocator.free(self.description);
    }
};

///In grams
pub const REFERENCE_MASS = 100;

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
    foodCategory: ?struct {
        description: []const u8,
    } = null,
    // foodPortions: undefined,
    publicationDate: []const u8,
    // inputFoods: std.ArrayList(void),
};

///works with the actual file name too
pub fn getFoodFromDescription(allocator: std.mem.Allocator, category_dir: std.fs.Dir, description: []const u8) !FoodWithDescription {
    const valid_description_file_name = try @import("../json_to_dirs.zig").stringToFileName(allocator, description);
    defer allocator.free(valid_description_file_name);

    const actual_file = try category_dir.openFile(valid_description_file_name, .{});
    defer actual_file.close();

    const file_content = try actual_file.readToEndAlloc(allocator, 1_000_000);
    defer allocator.free(file_content);

    return try getFoodFromSlice(allocator, file_content);
}

pub fn getFoodFromSlice(allocator: std.mem.Allocator, slice: []const u8) !FoodWithDescription {
    const JSONContent: std.json.Parsed(JSONFoodStructure) = try std.json.parseFromSlice(JSONFoodStructure, allocator, slice, .{
        .ignore_unknown_fields = true,
    });
    defer JSONContent.deinit();

    const food = JSONContent.value;

    _ = food.dataType;
    var highLevelFood = Food.init_empty(REFERENCE_MASS);

    for (food.foodNutrients) |nutrient| {
        const value =
            if (nutrient.min != null and nutrient.max != null) Interval{ .min = nutrient.min.?, .max = nutrient.max.? } else if (nutrient.median) |median| Interval.exact(median) else if (nutrient.amount) |amount| Interval.exact(amount) else continue;

        const nutrient_name = NutrientEnum.parse(nutrient.nutrient.name) orelse {
            std.debug.print("Skipping unknown nutrient `{s}`\n", .{nutrient.nutrient.name});
            continue;
        }; //skip nutrient
        const nutrient_unit = Unit.parse(nutrient.nutrient.unitName) orelse continue; //skip unknown unit (IU, kJ, sp gr)

        const high_level_nutrient = Nutrient{ .name = nutrient_name, .unit = nutrient_unit };

        high_level_nutrient.setValue(&highLevelFood, value);
    }

    const owned_food_description = try allocator.dupe(u8, std.mem.trim(u8, food.description, &.{' '}));

    return .{ .allocator = allocator, .description = owned_food_description, .food = highLevelFood };
}
