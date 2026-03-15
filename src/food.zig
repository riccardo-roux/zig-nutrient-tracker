const std = @import("std");
const Interval = @import("interval.zig");
const Toxins = @import("toxins/toxins.zig");
const Vitamins = @import("vitamins/vitamins.zig");
const Minerals = @import("minerals/minerals.zig");
const Carbs = @import("carbs/carbs.zig");
const Lipids = @import("lipids/lipids.zig");
const Proteins = @import("proteins/proteins.zig");
const RDI = @import("rdi.zig").RDI;

const Self = @This();

///in grams
mass: f64,
///Key = unit name (e.g. 'medium egg')
///
///Value = unit_to_gram_coef (mass_in_custom_unit * unit_to_gram_coef = mass_in_grams)
additional_units: ?f32 = null,

///In €
price: ?Interval = null,
water: ?Interval = null,
///In kcal
energy: ?Interval = null,
salt: ?Interval = null,
choline: ?Interval = null,
creatine: ?Interval = null,
toxins: Toxins = .{},
vitamins: Vitamins = .{},
minerals: Minerals = .{},
carbs: Carbs = .{},
lipids: Lipids = .{},
proteins: Proteins = .{},

pub fn init_empty(mass: f64) Self {
    return .{
        .mass = mass,
    };
}

pub fn add(a: Self, b: Self) Self {
    return .{
        .mass = a.mass + b.mass,
        .additional_units = null,
        .price = Interval.add(a.price, b.price),
        .water = Interval.add(a.water, b.water),
        .energy = Interval.add(a.energy, b.energy),
        .salt = Interval.add(a.salt, b.salt),
        .choline = Interval.add(a.choline, b.choline),
        .creatine = Interval.add(a.creatine, b.creatine),
        .toxins = a.toxins.add(b.toxins),
        .vitamins = a.vitamins.add(b.vitamins),
        .minerals = a.minerals.add(b.minerals),
        .carbs = a.carbs.add(b.carbs),
        .lipids = a.lipids.add(b.lipids),
        .proteins = a.proteins.add(b.proteins),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .mass = a.mass * coef,
        .additional_units = a.additional_units,
        .price = Interval.times_scalar(a.price, coef),
        .water = Interval.times_scalar(a.water, coef),
        .energy = Interval.times_scalar(a.energy, coef),
        .salt = Interval.times_scalar(a.salt, coef),
        .choline = Interval.times_scalar(a.choline, coef),
        .creatine = Interval.times_scalar(a.creatine, coef),
        .toxins = a.toxins.times_scalar(coef),
        .vitamins = a.vitamins.times_scalar(coef),
        .minerals = a.minerals.times_scalar(coef),
        .carbs = a.carbs.times_scalar(coef),
        .lipids = a.lipids.times_scalar(coef),
        .proteins = a.proteins.times_scalar(coef),
    };
}

pub fn for_mass(a: Self, new_mass: f64) Self {
    const coef = new_mass / a.mass;

    return a.times_scalar(coef);
}

pub fn addArray(values: []const Self) Self {
    if (values.len == 0) return .init_empty(0);

    var base_value = values[0];

    if (values.len == 1) return base_value;

    for (values[1..]) |value| {
        base_value = base_value.add(value); //TODO not sure
    }

    return base_value;
}

pub fn compareToRDIAndTUL(self: Self, rdiAndTul: Self, writer: *std.Io.Writer, isMale: ?bool) !void {
    try writer.print("Mass : {d:.2} g\n", .{self.mass});
    try Interval.printWithRDIAndTUL(self.price, "Price", "€", writer, rdiAndTul.price, true);
    try Interval.printWithRDIAndTUL(self.water, "Water", "g", writer, rdiAndTul.water, true);
    try Interval.printWithRDIAndTUL(self.energy, "Energy", "kcal", writer, rdiAndTul.energy, true);
    try Interval.printWithRDIAndTUL(self.salt, "Salt", "g", writer, rdiAndTul.salt, true);
    try Interval.printWithRDIAndTUL(self.choline, "Choline", "g", writer, rdiAndTul.choline, true);
    try Interval.printWithRDIAndTUL(self.creatine, "Creatine", "g", writer, rdiAndTul.creatine, true);
    try self.toxins.compareToRDIAndTUL(rdiAndTul.toxins, writer);
    try self.vitamins.compareToRDIAndTUL(rdiAndTul.vitamins, writer);
    try self.minerals.compareToRDIAndTUL(rdiAndTul.minerals, writer);
    try self.carbs.compareToRDIAndTUL(rdiAndTul.carbs, writer);
    try self.lipids.compareToRDIAndTUL(rdiAndTul.lipids, writer, isMale);
    try self.proteins.compareToRDIAndTUL(rdiAndTul.proteins, writer);
}

test compareToRDIAndTUL {
    const foods_mod = @import("foods/foods.zig");

    var full_food_csv = try foods_mod.getFoods(std.testing.allocator);
    defer full_food_csv.deinit();

    var final_food = Self.init_empty(0);

    const values = full_food_csv.map.map.values();

    for (0..@min(7, values.len)) |i| {
        const next_food = values[i];

        final_food = final_food.add(next_food);
    }

    const rdi = RDI{ .age = 20, .genderData = .pregnantFemale, .proneToKidneyStones = false, .weight = null };

    var stdout = std.fs.File.stdout().writer(&.{});

    try Self.compareToRDIAndTUL(final_food, rdi.getRDI(), &stdout.interface);
}
