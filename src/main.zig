const std = @import("std");
const Food = @import("food.zig");
const foods_mod = @import("foods/foods.zig");
const Foods = foods_mod.Foods;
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

    var root_dir = blk: {
        const root_dir_path = args.next() orelse return error.MissingRootDirPath;

        break :blk try std.fs.cwd().openDir(root_dir_path, .{ .iterate = true });
    };
    defer root_dir.close();

    if (args.next()) |fileName| {
        try handleStoredFoods(allocator, fileName, root_dir);
    } else {
        try printFoods(allocator, root_dir);
    }
}

fn printFoods(allocator: std.mem.Allocator, root_dir: std.fs.Dir) !void {
    var stdout = std.fs.File.stdout().writer(&.{});
    var stdout_writer = &stdout.interface;

    var iter = root_dir.iterate();

    var food_category_count: usize = 1;

    while (try iter.next()) |category_dir_data| : (food_category_count += 1) {
        if (category_dir_data.kind != .directory) continue;

        try stdout_writer.print("{d}. {s}\n", .{ food_category_count, category_dir_data.name });

        const category_dir = try root_dir.openDir(category_dir_data.name, .{ .iterate = true });

        var category_dir_iter = category_dir.iterate();

        var food_count: usize = 1;

        while (try category_dir_iter.next()) |food_file_data| : (food_count += 1) {
            const food_name = (try foods_mod.getFoodFromDescription(allocator, category_dir, food_file_data.name)).description;
            defer allocator.free(food_name);

            try stdout_writer.print("{s}. {d}. {s}\n", .{ category_dir_data.name, food_count, food_name });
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
    root_dir: std.fs.Dir,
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

    const category_dir = try root_dir.openDir(foodCategory, .{});

    const base_food = try foods_mod.getFoodFromDescription(allocator, category_dir, foodDescription);
    defer base_food.deinit();

    return base_food.food.for_mass(amount);
}

fn handleStoredFoods(allocator: std.mem.Allocator, fileName: []const u8, root_dir: std.fs.Dir) !void {
    var stdout = std.fs.File.stdout().writer(&.{});

    var finalFood = Food.init_empty(0);

    var file = try std.fs.cwd().openFile(fileName, .{});
    defer file.close();

    var file_reader = file.reader(&readBuffer);

    const rdi = try getRDIFromFileReader(allocator, &file_reader.interface);

    while (try readStoredFoodBodyLine(allocator, &file_reader.interface, root_dir)) |food| {
        const old_food = finalFood;
        finalFood = old_food.add(food);
    }

    try Food.compareToRDIAndTUL(finalFood, rdi.getRDI(), &stdout.interface);
}
