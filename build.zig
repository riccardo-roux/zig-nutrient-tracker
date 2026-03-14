const std = @import("std");
const foods_mod = @import("src/foods/foods.zig");
const Food = @import("src/food.zig");

const CATEGORY_HASHMAP_KV = std.StaticStringMap(Food).KV;
const HASHMAP_KV = std.StaticStringMap([]const CATEGORY_HASHMAP_KV).KV;

// const FoodOptions = struct {
//     keys: []const []const u8,
//     values: []const FoodCategoryStructure,
// };

// const FoodCategoryStructure = struct {
//     keys: []const []const u8,
//     values: []const Food,
// };

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const exe = b.addExecutable(.{
        .name = "zig_nutrient_tracker",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    const options = b.addOptions();

    const foods = try foods_mod.getFoods(b.allocator);
    defer foods.deinit();

    var foodsArray: std.ArrayList(HASHMAP_KV) = .{};
    defer foodsArray.deinit(b.allocator);

    for (foods.map.map.keys(), foods.map.map.values()) |category_name, *category_foods| {
        var categoryFoods: std.ArrayList(CATEGORY_HASHMAP_KV) = .{};
        defer categoryFoods.deinit(b.allocator);

        for (category_foods.map.keys(), category_foods.map.values()) |food_name, food_data| {
            try categoryFoods.append(b.allocator, .{ .key = food_name, .value = food_data });
        }

        try foodsArray.append(b.allocator, .{ .key = category_name, .value = try categoryFoods.toOwnedSlice(b.allocator) });
    }

    // const foodOptions = FoodOptions{
    //     .keys = foodsArray.map.keys(),
    //     .values = foodsArray.map.values(),
    // };

    const foodsSlice = try foodsArray.toOwnedSlice(b.allocator);
    defer b.allocator.free(foodsSlice);

    options.addOption([]const struct {
        key: []const u8,
        value: []const struct {
            key: []const u8,
            value: []const Food,
        },
    }, "foods", @ptrCast(foodsSlice));

    exe.root_module.addOptions("options", options);

    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const exe_tests = b.addTest(.{
        .root_module = exe.root_module,
    });

    const run_exe_tests = b.addRunArtifact(exe_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_exe_tests.step);
}
