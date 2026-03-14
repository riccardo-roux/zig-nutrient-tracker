const std = @import("std");
const Food = @import("food.zig");
const foods = blk: {
    const tmp_foods = @import("options").foods;

    const CATEGORY_HASHMAP_KV = std.StaticStringMap(Food).KV;
    const HASHMAP_KV = std.StaticStringMap(CATEGORY_HASHMAP_KV).KV;

    const CATEGORY_HASHMAP = std.StaticStringMap(Food);
    const HASHMAP = std.StaticStringMap(CATEGORY_HASHMAP);

    var kv: []const HASHMAP.KV = &.{};

    // var array_map = HASHMAP.initComptime();

    for (tmp_foods.keys, tmp_foods.values) |food_category_name, category_foods| {
        // // var category_array = std.json.ArrayHashMap(Food){};

        // var category_kv: []const CATEGORY_HASHMAP.KV = &.{};

        // for (category_foods.keys, category_foods.values) |food_name, food_data| {
        //     category_kv = category_kv ++ &[_]CATEGORY_HASHMAP.KV{.{ .key = food_name, .value = food_data }};
        // }

        kv = kv ++ &[1]HASHMAP.KV{.{
            .key = food_category_name,
            .value = CATEGORY_HASHMAP.initComptime(category_foods),
        }};
    }

    break :blk HASHMAP.initComptime(kv);
};
const RDI = @import("rdi.zig").RDI;
const constants = @import("constants.zig");

var readBuffer: [1024]u8 = undefined;

comptime {
    _ = @import("foods/foods.zig");
}

pub fn main() !void {
    var GPA = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = GPA.deinit();

    const allocator = GPA.allocator();

    var args = try std.process.argsWithAllocator(allocator);
    defer args.deinit();

    _ = args.skip();

    if (args.next()) |fileName| {
        try handleStoredFoods(allocator, fileName);
    } else {
        try printFoods();
    }
}

fn printFoods() !void {
    var stdout = std.fs.File.stdout().writer(&.{});
    var stdout_writer = &stdout.interface;

    for (foods.map.map.keys(), foods.map.map.values(), 1..) |food_category_name, food_category_foods, count| {
        try stdout_writer.print("{d}. {s}\n", .{ count, food_category_name });

        for (food_category_foods.map.keys(), 1..) |food_name, food_category_food_count| {
            try stdout_writer.print("{s}. {d}. {s}\n", .{ food_category_name, food_category_food_count, food_name });
        }

        try stdout_writer.print("\n", .{});
    }

    try stdout_writer.print("\n\n", .{});
}

///Read until any of the delimiters is reached (consumes the delimiter but do not return it)
fn readUntilDelimiters(allocator: std.mem.Allocator, reader: *std.Io.Reader, delimiters: []const u8) ![]u8 {
    var line = std.Io.Writer.Allocating.init(allocator);
    defer line.deinit();

    var byte: [1]u8 = undefined;
    while (true) {
        reader.readSliceAll(&byte) catch |err| {
            if (err == error.EndOfStream) break;
        };
        if (std.mem.containsAtLeastScalar(u8, delimiters, 1, byte[0])) {
            break;
        }

        try line.writer.writeByte(byte[0]);
    }

    return try line.toOwnedSlice();
}

fn getRDIFromFileReader(allocator: std.mem.Allocator, reader: *std.Io.Reader) !RDI {
    const line = try readUntilDelimiters(allocator, reader, &.{constants.STORED_FOOD_DELIMITER});
    defer allocator.free(line);

    var split = std.mem.splitScalar(u8, line, constants.STORED_FOOD_FIELD_DELIMITER);

    const age = split.next() orelse return error.MissingRDIAge;
    const genderData = split.next() orelse return error.MissingRDIGenderData;
    const proneToKidneyStones = split.next() orelse return error.MissingRDIProneToKidneyStones;
    const weight = split.next() orelse return error.MissingRDIWeight;

    if (split.peek() != null) return error.TooManyRDIFields;

    return try RDI.parse(
        trimSpaces(age),
        trimSpaces(genderData),
        trimSpaces(proneToKidneyStones),
        trimSpaces(weight),
    );
}

fn trimSpaces(input: []const u8) []const u8 {
    return std.mem.trim(u8, input, &.{ ' ', '\t', '\r', '\n' });
}

fn readStoredFoodBodyLine(
    allocator: std.mem.Allocator,
    reader: *std.Io.Reader,
) !?Food {
    const line = try readUntilDelimiters(allocator, reader, &.{constants.STORED_FOOD_DELIMITER});
    defer allocator.free(line);

    var split = std.mem.splitScalar(u8, line, constants.STORED_FOOD_FIELD_DELIMITER);

    const foodCategory = trimSpaces(split.next() orelse return null); //end of file
    if (foodCategory.len == 0) {
        if (split.next() != null) return error.EmptyFoodCategory;

        return null; //end of file
    }
    const foodDescription = trimSpaces(split.next() orelse return error.MissingFoodDescription);
    const amount = blk: {
        const raw = split.next() orelse return error.MissingFoodAmount;
        break :blk try std.fmt.parseFloat(f64, trimSpaces(raw));
    };

    if (split.peek() != null) return error.TooManyFoodFields;

    const categoryFoods = foods.map.map.getPtr(foodCategory) orelse return error.InvalidFoodCategory;

    const base_food = categoryFoods.map.get(foodDescription) orelse return error.InvalidFoodDescription;

    return base_food.for_mass(amount);
}

fn handleStoredFoods(allocator: std.mem.Allocator, fileName: []const u8) !void {
    var stdout = std.fs.File.stdout().writer(&.{});

    var finalFood = Food.init_empty(0);

    var file = try std.fs.cwd().openFile(fileName, .{});
    defer file.close();

    var file_reader = file.reader(&readBuffer);

    const rdi = try getRDIFromFileReader(allocator, &file_reader.interface);

    while (try readStoredFoodBodyLine(allocator, &file_reader.interface)) |food| {
        const old_food = finalFood;
        finalFood = old_food.add(food);
    }

    try Food.compareToRDIAndTUL(finalFood, rdi.getRDI(), &stdout.interface);
}
