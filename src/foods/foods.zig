const std = @import("std");
const csv = @import("comptime_csv.zig");
const SeekableReader = @import("seekable_reader.zig");
const Food = @import("../food.zig");
const Interval = @import("../interval.zig");

const RAW_FOOD_CSV = @embedFile("FoodData_Central_sr_legacy_food_csv_2018-04/food.csv");
// const RAW_FOOD_CSV = @embedFile("test_food.csv");
const RAW_NUTRIENT_CSV = @embedFile("FoodData_Central_sr_legacy_food_csv_2018-04/nutrient.csv");
// const RAW_NUTRIENT_CSV = @embedFile("test_nutrient.csv");
const RAW_FOOD_NUTRIENT_CSV = @embedFile("FoodData_Central_sr_legacy_food_csv_2018-04/food_nutrient.csv");
// const RAW_FOOD_NUTRIENT_CSV = @embedFile("test_food_nutrient.csv");

///In grams
pub const REFERENCE_MASS = 100;

pub const food_csv_field_names: []const []const u8 = &.{ "fdc_id", "description", "food_category_id", "publication_date" };
pub const nutrient_csv_field_names: []const []const u8 = &.{ "id", "name", "unit_name" };

pub const FoodCSVValue = struct {
    name: []const u8,
    food_category: u8,
    publication_year: u64,
    publication_month: u8,
    publication_day: u8,
};

pub const FoodCSV = struct {
    allocator: std.mem.Allocator,
    data: std.AutoHashMap(u32, FoodCSVValue),

    const Self = @This();

    pub fn deinit(self: *Self) void {
        self.data.deinit();
    }
};

pub fn getFoodCSV(allocator: std.mem.Allocator) !FoodCSV {
    comptime var reader = SeekableReader.init(std.Io.Reader.fixed(RAW_FOOD_CSV));

    const base_csv = blk: {
        const tmp_csv = comptime try csv.parse(&reader);

        break :blk try tmp_csv.toSlice(food_csv_field_names);
    };

    var foods = std.AutoHashMap(u32, FoodCSVValue).init(allocator);

    for (base_csv) |line| {
        const id = try std.fmt.parseInt(u32, line[0], 10);
        const name = line[1];
        const food_category = try std.fmt.parseInt(u8, line[2], 10);
        const raw_date = line[3];

        var split = std.mem.splitScalar(u8, raw_date, '-');
        const year = try std.fmt.parseInt(u64, split.next() orelse return error.MissingYear, 10);
        const month = try std.fmt.parseInt(u8, split.next() orelse return error.MissingMonth, 10);
        const day = try std.fmt.parseInt(u8, split.next() orelse return error.MissingDay, 10);

        try foods.put(id, .{
            .name = name,
            .food_category = food_category,
            .publication_year = year,
            .publication_month = month,
            .publication_day = day,
        });
    }

    return .{ .allocator = allocator, .data = foods };
}

pub const Unit = enum(u8) {
    KCAL,
    G,
    MG,
    UG,

    const Self = @This();

    pub fn parse(value: []const u8) ?Self {
        inline for (std.meta.tags(Self)) |tag| {
            if (std.mem.eql(u8, @tagName(tag), value)) return tag;
        }

        return null;
    }
};

pub const NutrientEnum = enum(u8) {
    Water,
    ///Must ensure it's the KCAL one, not kJ
    Energy,
    @"Salt, NaCl",
    @"Choline, total",
    @"Oxalic acid",
    ///Retinol-equivalent
    @"Vitamin A, RAE",
    ///vitamin B1
    Thiamin,
    ///vitamin B2
    Riboflavin,
    ///vitamin B3
    Niacin,
    ///vitamin B5
    @"Pantothenic acid",
    ///pyridoxine
    @"Vitamin B-6",
    ///vitamin B7
    Biotin,
    ///vitamin B9
    @"Folate, total",
    @"Vitamin B-12",
    @"Vitamin C, total ascorbic acid",
    @"Vitamin D2 (ergocalciferol)",
    @"Vitamin D3 (cholecalciferol)",
    @"Vitamin E (alpha-tocopherol)",
    @"Vitamin K (Menaquinone-4)",
    @"Vitamin K (Dihydrophylloquinone)",
    @"Vitamin K (phylloquinone)",
    Calcium,
    @"Chromium, Cr",
    @"Copper, Cu",
    @"Iron, Fe",
    @"Iron, heme",
    @"Iron, non-heme",
    @"Iodine, I",
    @"Magnesium, Mg",
    @"Manganese, Mn",
    @"Phosphorus, P",
    @"Potassium, K",
    @"Selenium, Se",
    @"Sodium, Na",
    @"Zinc, Zn",
    @"Fiber, total dietary",
    Starch,
    Carbohydrates,
    @"Sugars, Total",
    Fructose,
    Galactose,
    Glucose,
    Maltose,
    Sucrose,
    Cholesterol,
    @"Total lipid (fat)",
    @"Fatty acids, total saturated",
    @"Fatty acids, total monounsaturated",
    @"Fatty acids, total polyunsaturated",
    // ///linoleic acid (omega-6)
    // @"PUFA 18:2 c",
    // ///arachidonic acid (omega-6)
    // @"PUFA 20:4c",
    @"PUFA 20:2 n-6 c,c",
    @"PUFA 18:2 n-6 c,c",
    @"PUFA 18:3 n-6 c,c,c",
    @"PUFA 20:4 n-6",
    @"PUFA 2:4 n-6",
    @"PUFA 22:6 n-3 (DHA)",
    @"PUFA 20:5 n-3 (EPA)",
    @"PUFA 22:5 n-3 (DPA)",
    @"PUFA 18:3 n-3 c,c,c (ALA)",
    @"Fatty acids, total trans",
    Protein,
    Cystine,
    Histidine,
    Isoleucine,
    Leucine,
    Lysine,
    Methionine,
    Phenylalanine,
    Threonine,
    Tryptophan,
    Tyrosine,
    Valine,

    const Self = @This();

    pub fn parse(value: []const u8) ?Self {
        inline for (std.meta.tags(Self)) |tag| {
            if (std.mem.eql(u8, @tagName(tag), value)) return tag;
        }

        return null;
    }
};

pub const Nutrient = struct {
    name: NutrientEnum,
    unit: Unit,

    const Self = @This();

    pub fn setValue(self: Self, food: *Food, value: Interval, isMale: ?bool) void {
        const ptr: *?Interval = switch (self.name) {
            .Water => &food.water,
            .Energy => &food.energy,
            .@"Salt, NaCl" => &food.salt,
            .@"Choline, total" => &food.choline,
            .@"Oxalic acid" => &food.toxins.oxalates,
            .@"Vitamin A, RAE" => &food.vitamins.a.retinol_equivalent,
            .Thiamin => &food.vitamins.b1,
            .Riboflavin => &food.vitamins.b2,
            .Niacin => &food.vitamins.b3,
            .@"Pantothenic acid" => &food.vitamins.b5,
            .@"Vitamin B-6" => &food.vitamins.b6,
            .Biotin => &food.vitamins.b7,
            .@"Folate, total" => &food.vitamins.folate,
            .@"Vitamin B-12" => &food.vitamins.b12,
            .@"Vitamin C, total ascorbic acid" => &food.vitamins.c,
            .@"Vitamin D2 (ergocalciferol)" => {
                food.vitamins.d = .addD2(food.vitamins.d, value);
                return;
            },
            .@"Vitamin D3 (cholecalciferol)" => &food.vitamins.d.D3_equivalent,
            .@"Vitamin E (alpha-tocopherol)" => &food.vitamins.e,
            .@"Vitamin K (Menaquinone-4)" => &food.vitamins.k,
            .@"Vitamin K (Dihydrophylloquinone)" => &food.vitamins.k,
            .@"Vitamin K (phylloquinone)" => &food.vitamins.k,
            .Calcium => &food.minerals.calcium,
            .@"Chromium, Cr" => &food.minerals.chromium,
            .@"Copper, Cu" => &food.minerals.copper,
            .@"Iron, Fe" => &food.minerals.iron,
            //TODO
            .@"Iron, heme" => return,
            //TODO
            .@"Iron, non-heme" => return,
            .@"Iodine, I" => &food.minerals.iodine,
            .@"Magnesium, Mg" => &food.minerals.magnesium,
            .@"Manganese, Mn" => &food.minerals.manganese,
            .@"Phosphorus, P" => &food.minerals.phosphorus,
            .@"Potassium, K" => &food.minerals.potassium,
            .@"Selenium, Se" => &food.minerals.selenium,
            .@"Sodium, Na" => &food.minerals.sodium,
            .@"Zinc, Zn" => &food.minerals.zinc,
            .@"Fiber, total dietary" => &food.carbs.fiber,
            .Starch => &food.carbs.starch,
            .Carbohydrates => &food.carbs.net,
            .@"Sugars, Total" => &food.carbs.sugars.total,
            .Fructose => &food.carbs.sugars.fructose,
            .Galactose => &food.carbs.sugars.galactose,
            .Glucose => &food.carbs.sugars.glucose,
            .Maltose => &food.carbs.sugars.maltose,
            .Sucrose => &food.carbs.sugars.sucrose,
            .Cholesterol => &food.lipids.cholesterol,
            .@"Total lipid (fat)" => &food.lipids.total,
            .@"Fatty acids, total saturated" => &food.lipids.saturated,
            .@"Fatty acids, total monounsaturated" => &food.lipids.monounsaturated,
            .@"Fatty acids, total polyunsaturated" => &food.lipids.polyunsaturated,
            .@"PUFA 20:2 n-6 c,c" => &food.lipids.omega6,
            .@"PUFA 18:2 n-6 c,c" => &food.lipids.omega6,
            .@"PUFA 18:3 n-6 c,c,c" => &food.lipids.omega6,
            .@"PUFA 20:4 n-6" => &food.lipids.omega6,
            .@"PUFA 2:4 n-6" => &food.lipids.omega6,
            .@"PUFA 22:6 n-3 (DHA)" => &food.lipids.omega3.DHA_equivalent,
            .@"PUFA 20:5 n-3 (EPA)" => &food.lipids.omega3.EPA_equivalent,
            .@"PUFA 22:5 n-3 (DPA)" => {
                food.lipids.omega3 = .addDPA(food.lipids.omega3, value);
                return;
            },
            .@"PUFA 18:3 n-3 c,c,c (ALA)" => {
                food.lipids.omega3 = .addALA(food.lipids.omega3, value, isMale);
                return;
            },
            .@"Fatty acids, total trans" => &food.lipids.trans,
            .Protein => &food.proteins.total,
            .Cystine => &food.proteins.cystine,
            .Histidine => &food.proteins.histidine,
            .Isoleucine => &food.proteins.isoleucine,
            .Leucine => &food.proteins.leucine,
            .Lysine => &food.proteins.lysine,
            .Methionine => &food.proteins.methionine,
            .Phenylalanine => &food.proteins.phenylalanine,
            .Threonine => &food.proteins.threonine,
            .Tryptophan => &food.proteins.tryptophan,
            .Tyrosine => &food.proteins.tyrosine,
            .Valine => &food.proteins.valine,
        };

        const powerOfTen: f64 = switch (self.unit) {
            .G, .KCAL => 0.0,
            .MG => -3.0,
            .UG => -6.0,
        };

        const coef = std.math.pow(f64, 10, powerOfTen);

        ptr.* = Interval.times_scalar(value, coef).?;
    }
};

///Caller must free returned memory
pub fn getNutrientCSV(allocator: std.mem.Allocator) !std.AutoHashMap(u16, Nutrient) {
    var nutrients = std.AutoHashMap(u16, Nutrient).init(allocator);

    comptime var reader = SeekableReader.init(std.Io.Reader.fixed(RAW_NUTRIENT_CSV));

    const csv_content = blk: {
        const tmp_content = comptime try csv.parse(&reader);

        break :blk try tmp_content.toSlice(nutrient_csv_field_names);
    };

    for (csv_content) |line| {
        const id = try std.fmt.parseInt(u16, line[0], 10);
        const name = NutrientEnum.parse(line[1]) orelse continue; //unwanted nutrient
        const unit = Unit.parse(line[2]) orelse continue; //also handles the Energy in kJ case by ignoring it

        try nutrients.put(id, .{ .name = name, .unit = unit });
    }

    return nutrients;
}

pub const food_nutrient_csv_field_names: []const []const u8 = &.{ "fdc_id", "nutrient_id", "amount", "min", "max" };

///Caller must free returned memory
pub fn getFoodNutrientCSV(allocator: std.mem.Allocator, nutrients: std.AutoHashMap(u16, Nutrient), isMale: ?bool) !std.AutoHashMap(u32, Food) {
    var food_nutrients = std.AutoHashMap(u32, Food).init(allocator);

    comptime var reader = SeekableReader.init(std.Io.Reader.fixed(RAW_FOOD_NUTRIENT_CSV));

    const csv_content = blk: {
        const tmp_content = comptime try csv.parse(&reader);

        break :blk try tmp_content.toSlice(food_nutrient_csv_field_names);
    };

    for (csv_content) |line| {
        const food_id = try std.fmt.parseInt(u32, line[0], 10);
        const nutrient = nutrients.get(try std.fmt.parseInt(u16, line[1], 10)) orelse continue;

        const interval_amount = blk: {
            const amount = try std.fmt.parseFloat(f64, line[2]);
            const min: ?f64 = std.fmt.parseFloat(f64, line[3]) catch null;
            const max: ?f64 = std.fmt.parseFloat(f64, line[4]) catch null;
            // const median: ?f64 = std.fmt.parseFloat(f64, line[5]) catch null;

            if (min == null or max == null) break :blk Interval.exact(amount);

            break :blk Interval{ .min = min.?, .max = max.? };
        };

        const entry = try food_nutrients.getOrPut(food_id);
        if (!entry.found_existing) {
            entry.value_ptr.* = .init_empty(REFERENCE_MASS);
        }

        nutrient.setValue(entry.value_ptr, interval_amount, isMale);
    }

    return food_nutrients;
}

pub const FoodCSVString = struct {
    allocator: std.mem.Allocator,
    data: std.StringArrayHashMap(Food),

    const Self = @This();

    pub fn deinit(self: *Self) void {
        self.data.deinit();
    }
};

pub fn getFoodNutrientStringCSV(allocator: std.mem.Allocator, isMale: ?bool) !FoodCSVString {
    var full_foods = std.StringArrayHashMap(Food).init(allocator);

    var foods_with_ids = try getFoodCSV(allocator);
    defer foods_with_ids.deinit();

    var food_nutrients_with_ids = blk: {
        var nutrients = try getNutrientCSV(allocator);
        defer nutrients.deinit();

        break :blk try getFoodNutrientCSV(allocator, nutrients, isMale);
    };
    defer food_nutrients_with_ids.deinit();

    var foods_iter = foods_with_ids.data.iterator();

    while (foods_iter.next()) |food_entry| {
        const food_nutrients = food_nutrients_with_ids.get(food_entry.key_ptr.*) orelse Food.init_empty(REFERENCE_MASS);

        const food_name = food_entry.value_ptr.name;

        try full_foods.put(food_name, food_nutrients);
    }

    return .{ .allocator = allocator, .data = full_foods };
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
