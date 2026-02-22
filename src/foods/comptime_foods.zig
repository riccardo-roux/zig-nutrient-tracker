const foods_mod = @import("foods.zig");
const FoodCSVValue = foods_mod.FoodCSVValue;
const Nutrient = @import("nutrient.zig").Nutrient;
const NutrientEnum = @import("nutrient.zig").NutrientEnum;
const SeekableReader = @import("seekable_reader.zig");
const std = @import("std");
const csv = @import("comptime_csv.zig");
const Unit = @import("unit.zig").Unit;
const Food = @import("../food.zig");
const Interval = @import("../interval.zig");

///In grams
pub const REFERENCE_MASS = 100;

const RAW_FOOD_CSV = @embedFile("FoodData_Central_sr_legacy_food_csv_2018-04/food.csv");
const RAW_NUTRIENT_CSV = @embedFile("FoodData_Central_sr_legacy_food_csv_2018-04/nutrient.csv");
const RAW_FOOD_NUTRIENT_CSV = @embedFile("FoodData_Central_sr_legacy_food_csv_2018-04/food_nutrient.csv");

pub const food_csv_field_names: []const []const u8 = &.{ "fdc_id", "description", "food_category_id", "publication_date" };
pub const nutrient_csv_field_names: []const []const u8 = &.{ "id", "name", "unit_name" };

pub const FoodCSVArrayValue = struct {
    id: u32,
    value: FoodCSVValue,
};

pub fn getFoodCSVArray() ![]const FoodCSVArrayValue {
    comptime var reader = SeekableReader.init(std.Io.Reader.fixed(RAW_FOOD_CSV));

    const base_csv = comptime blk: {
        const tmp_csv = try csv.parse(&reader);

        break :blk try tmp_csv.toSlice(food_csv_field_names);
    };

    comptime var foods: []const FoodCSVArrayValue = &.{};

    inline for (base_csv) |line| {
        const id = try std.fmt.parseInt(u32, line[0], 10);
        const name = line[1];
        const food_category = try std.fmt.parseInt(u8, line[2], 10);
        const raw_date = line[3];

        var split = std.mem.splitScalar(u8, raw_date, '-');
        const year = try std.fmt.parseInt(u64, split.next() orelse return error.MissingYear, 10);
        const month = try std.fmt.parseInt(u8, split.next() orelse return error.MissingMonth, 10);
        const day = try std.fmt.parseInt(u8, split.next() orelse return error.MissingDay, 10);

        foods = foods ++ &[1]FoodCSVArrayValue{FoodCSVArrayValue{ .id = id, .value = .{
            .name = name,
            .food_category = food_category,
            .publication_year = year,
            .publication_month = month,
            .publication_day = day,
        } }};
    }

    return foods;
}

pub const NutrientCSVArrayValue = struct {
    id: u16,
    value: Nutrient,
};

pub fn getNutrientCSVArray() ![]const NutrientCSVArrayValue {
    comptime var nutrients: []const NutrientCSVArrayValue = &.{};

    comptime var reader = SeekableReader.init(std.Io.Reader.fixed(RAW_NUTRIENT_CSV));

    const csv_content = comptime blk: {
        const tmp_content = try csv.parse(&reader);

        break :blk try tmp_content.toSlice(nutrient_csv_field_names);
    };

    for (csv_content) |line| {
        const id = try std.fmt.parseInt(u16, line[0], 10);
        const name = NutrientEnum.parse(line[1]) orelse continue; //unwanted nutrient
        const unit = Unit.parse(line[2]) orelse continue; //also handles the Energy in kJ case by ignoring it

        nutrients = nutrients ++ [1]NutrientCSVArrayValue{
            NutrientCSVArrayValue{
                .id = id,
                .value = .{ .name = name, .unit = unit },
            },
        };
    }

    return nutrients;
}

pub const food_nutrient_csv_field_names: []const []const u8 = &.{ "fdc_id", "nutrient_id", "amount", "min", "max" };

pub const FoodNutrientCSVArrayValue = struct {
    id: u32,
    value: Food,
};

fn getNutrientFromArray(comptime array: []const NutrientCSVArrayValue, id: u16) ?Nutrient {
    inline for (array) |*array_value| {
        if (array_value.id == id) return array_value.value;
    }

    return null;
}

fn getFoodNutrientFromArray(comptime array: []const FoodNutrientCSVArrayValue, id: u32) ?Food {
    inline for (array) |*array_value| {
        if (array_value.id == id) return array_value.value;
    }

    return null;
}

pub fn setOrUpdateFoodNutrients(comptime array_ptr: *[]const FoodNutrientCSVArrayValue, comptime food_id: u32, comptime nutrient: Nutrient, comptime interval_amount: Interval, comptime isMale: ?bool) void {
    const index: usize = blk: inline for (array_ptr.*, 0..) |array_value, i| {
        if (array_value.id == food_id) break :blk i;
    } else {
        array_ptr.* = array_ptr.* ++ &[1]FoodNutrientCSVArrayValue{FoodNutrientCSVArrayValue{ .id = food_id, .value = .init_empty(REFERENCE_MASS) }};
        break :blk array_ptr.len - 1;
    };

    var value_to_update = array_ptr.*[index];

    nutrient.setValue(&value_to_update.value, interval_amount, isMale);

    //reconstruct the array
    array_ptr.* = array_ptr.*[0..index] ++ &[1]FoodNutrientCSVArrayValue{value_to_update} ++ array_ptr[index + 1 ..];
}

pub fn getFoodNutrientCSVArray(comptime isMale: ?bool) ![]const FoodNutrientCSVArrayValue {
    const nutrients_csv_array = comptime try getNutrientCSVArray();

    var food_nutrients: []const FoodNutrientCSVArrayValue = &.{};

    comptime var reader = SeekableReader.init(std.Io.Reader.fixed(RAW_FOOD_NUTRIENT_CSV));

    const csv_content = comptime blk: {
        const tmp_content = try csv.parse(&reader);

        break :blk try tmp_content.toSlice(food_nutrient_csv_field_names);
    };

    for (csv_content) |line| {
        const food_id = try std.fmt.parseInt(u32, line[0], 10);
        const nutrient = getNutrientFromArray(nutrients_csv_array, try std.fmt.parseInt(u16, line[1], 10)) orelse continue;

        const interval_amount = blk: {
            const amount = try std.fmt.parseFloat(f64, line[2]);
            const min: ?f64 = std.fmt.parseFloat(f64, line[3]) catch null;
            const max: ?f64 = std.fmt.parseFloat(f64, line[4]) catch null;
            // const median: ?f64 = std.fmt.parseFloat(f64, line[5]) catch null;

            if (min == null or max == null) break :blk Interval.exact(amount);

            break :blk Interval{ .min = min.?, .max = max.? };
        };

        setOrUpdateFoodNutrients(&food_nutrients, food_id, nutrient, interval_amount, isMale);
    }

    return food_nutrients;
}

pub const FoodNutrientStringCSVArrayValue = struct {
    name: []const u8,
    value: Food,
};

pub fn getFoodNutrientStringCSVArray(comptime isMale: ?bool) ![]const FoodNutrientStringCSVArrayValue {
    var full_foods: []const FoodNutrientStringCSVArrayValue = &.{};

    const foods_with_ids = comptime try getFoodCSVArray();

    const food_nutrients_with_ids = comptime try getFoodNutrientCSVArray(isMale);

    for (foods_with_ids) |food_entry| {
        const food_nutrients = getFoodNutrientFromArray(food_nutrients_with_ids, food_entry.id) orelse Food.init_empty(REFERENCE_MASS);

        const food_name = food_entry.value.name;

        full_foods = full_foods ++ &[1]FoodNutrientStringCSVArrayValue{
            FoodNutrientStringCSVArrayValue{
                .name = food_name,
                .value = food_nutrients,
            },
        };
    }

    return full_foods;
}
