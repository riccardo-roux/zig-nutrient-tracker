const Food = @import("food.zig");
const Interval = @import("interval.zig");
const std = @import("std");
const RDIs = @import("rdis.zig");
const Vitamins = @import("vitamins/vitamins.zig");
const VitaminA = @import("vitamins/a.zig");
const VitaminD = @import("vitamins/d.zig");
const Minerals = @import("minerals/minerals.zig");
const Carbs = @import("carbs/carbs.zig");
const Sugars = @import("carbs/sugars.zig");
const Lipids = @import("lipids/lipids.zig");
const Omega3 = @import("lipids/omega3.zig");
const Proteins = @import("proteins/proteins.zig");

const MIN_PROTEIN_PER_KG_OF_BODY_WEIGHT = 1.6;

pub const GenderData = enum {
    male,
    female,
    pregnantFemale,
    lactatingFemale,

    const Self = @This();

    pub fn parse(raw: []const u8) ?Self {
        inline for (std.meta.tags(Self)) |tag| {
            if (std.mem.eql(u8, raw, @tagName(tag))) return tag;
        }

        return null;
    }
};

pub const RDI = struct {
    ///in years
    age: f32,
    genderData: GenderData,
    ///in kg
    weight: ?u16,
    proneToKidneyStones: bool,

    const Self = @This();

    pub fn parse(age: []const u8, genderData: []const u8, proneToKidneyStones: []const u8, weight: []const u8) !Self {
        const actual_age = try std.fmt.parseFloat(f32, age);
        const actual_gender_data = GenderData.parse(genderData) orelse return error.InvalidGenderData;
        const actual_prone_to_kidney_stones = if (std.mem.eql(u8, proneToKidneyStones, "true")) true else if (std.mem.eql(u8, proneToKidneyStones, "false")) false else return error.InvalidProneToKidneyStones;
        const actual_weight = if (std.mem.eql(u8, weight, "null")) null else try std.fmt.parseInt(u16, weight, 10);

        return .{
            .age = actual_age,
            .genderData = actual_gender_data,
            .proneToKidneyStones = actual_prone_to_kidney_stones,
            .weight = actual_weight,
        };
    }

    pub fn getRDI(self: Self) Food {
        return Food{
            .mass = 0,
            .additional_units = null,
            .price = null,
            .salt = null,
            .energy = null,
            .water = RDIs.WATER.getInterval(self.age, self.genderData),
            .choline = RDIs.CHOLINE.getInterval(self.age, self.genderData),
            .toxins = .{
                .oxalates = if (self.proneToKidneyStones)
                    Interval{ .min = 0, .max = 0.100 }
                else
                    null,
            },
            .vitamins = Vitamins{
                .a = VitaminA{ .retinol_equivalent = RDIs.VITAMIN_A.getInterval(self.age, self.genderData) },
                .c = RDIs.VITAMIN_C.getInterval(self.age, self.genderData),
                .d = VitaminD{ .d3 = RDIs.VITAMIN_D.getInterval(self.age, self.genderData) },
                .e = RDIs.VITAMIN_E.getInterval(self.age, self.genderData),
                .k = .{ .k2 = RDIs.VITAMIN_K.getInterval(self.age, self.genderData) }, //TODO not sure it's K2
                .b1 = RDIs.B1.getInterval(self.age, self.genderData),
                .b2 = RDIs.B2.getInterval(self.age, self.genderData),
                .b3 = RDIs.B3.getInterval(self.age, self.genderData),
                .b6 = RDIs.B6.getInterval(self.age, self.genderData),
                .b9 = RDIs.FOLATE.getInterval(self.age, self.genderData),
                .b12 = RDIs.B12.getInterval(self.age, self.genderData),
                .b5 = RDIs.B5.getInterval(self.age, self.genderData),
                .b7 = RDIs.B7.getInterval(self.age, self.genderData),
            },
            .minerals = Minerals{
                .calcium = RDIs.CALCIUM.getInterval(self.age, self.genderData),
                .chromium = RDIs.CHROMIUM.getInterval(self.age, self.genderData),
                .copper = RDIs.COPPER.getInterval(self.age, self.genderData),
                .iodine = RDIs.IODINE.getInterval(self.age, self.genderData),
                .iron = .{ .nonHeme = RDIs.IRON.getInterval(self.age, self.genderData) }, //TODO not really true, there RDI is for the heme+nonheme total
                .magnesium = RDIs.MAGNESIUM.getInterval(self.age, self.genderData),
                .manganese = RDIs.MANGANESE.getInterval(self.age, self.genderData),
                .phosphorus = RDIs.PHOSPHORUS.getInterval(self.age, self.genderData),
                .selenium = RDIs.SELENIUM.getInterval(self.age, self.genderData),
                .zinc = RDIs.ZINC.getInterval(self.age, self.genderData),
                .potassium = RDIs.POTASSIUM.getInterval(self.age, self.genderData),
                .sodium = RDIs.SODIUM.getInterval(self.age, self.genderData),
            },
            .carbs = Carbs{
                .sugars = Sugars{},
            },
            .lipids = Lipids{
                .omega3 = Omega3{
                    .EPA = Interval{ .min = 0.250, .max = std.math.inf(f64) },
                    .DHA = Interval{ .min = 0.250, .max = std.math.inf(f64) },
                },
                //TODO total
            },
            .proteins = Proteins{
                .@"Total proteins" = if (self.weight == null)
                    null
                else
                    Interval{
                        .min = @as(f64, @floatFromInt(self.weight.?)) * MIN_PROTEIN_PER_KG_OF_BODY_WEIGHT,
                        .max = std.math.inf(f64),
                    },
                //TODO
            },
        };
    }
};

pub const RDIAndTULTable = struct {
    rdi: RDITable,
    tul: RDITable,

    const Self = @This();

    pub fn getInterval(self: Self, age: f32, genderData: GenderData) Interval {
        const rdiValue = self.rdi.getRDIValue(age, genderData);
        const tulValue = self.tul.getRDIValue(age, genderData);

        return Interval{ .min = rdiValue, .max = tulValue };
    }
};

pub const RDITable = struct {
    const Self = @This();

    pub fn init(
        child: [4]f64,
        male: [6]f64,
        female: [6]f64,
        pregnant_female: [3]f64,
        lactating_female: [3]f64,
        powerOfTen: i8,
    ) Self {
        return .{
            .child = child,
            .male = male,
            .female = female,
            .pregnantFemale = pregnant_female,
            .lactatingFemale = lactating_female,
            .powerOfTen = powerOfTen,
        };
    }

    pub fn infinity() Self {
        var self: Self = undefined;
        @memset(&self.child, std.math.inf(f64));
        @memset(&self.male, std.math.inf(f64));
        @memset(&self.female, std.math.inf(f64));
        @memset(&self.pregnantFemale, std.math.inf(f64));
        @memset(&self.lactatingFemale, std.math.inf(f64));
        self.powerOfTen = 0;

        return self;
    }

    ///0-6 months
    ///6-12 months
    ///1-3y
    ///4-8y
    child: [4]f64,

    ///9-13y
    ///14-18y
    ///19-30y
    ///31-50y
    ///51-70y
    ///>70y
    male: [6]f64,

    ///9-13y
    ///14-18y
    ///19-30y
    ///31-50y
    ///51-70y
    ///>70y
    female: [6]f64,

    ///14-18y
    ///19-30y
    ///31-50y
    pregnantFemale: [3]f64,

    ///14-18y
    ///19-30y
    ///31-50y
    lactatingFemale: [3]f64,

    powerOfTen: i8,

    pub fn getRDIValue(self: Self, age: f32, genderData: GenderData) f64 {
        return self.getRDIValueWithoutPower(age, genderData) * std.math.pow(f64, 10, @floatFromInt(self.powerOfTen));
    }

    pub fn getRDIValueWithoutPower(self: Self, age: f64, genderData: GenderData) f64 {
        if (age < 0.5) return self.child[0];
        if (age < 1) return self.child[1];
        if (age < 4) return self.child[2];
        if (age < 9) return self.child[3];
        if (age < 14) return if (genderData == .male) self.male[0] else self.female[0];
        if (age < 19) {
            return switch (genderData) {
                .male => self.male[1],
                .female => self.female[1],
                .pregnantFemale => self.pregnantFemale[0],
                .lactatingFemale => self.lactatingFemale[0],
            };
        }

        if (age < 31) {
            return switch (genderData) {
                .male => self.male[2],
                .female => self.female[2],
                .pregnantFemale => self.pregnantFemale[1],
                .lactatingFemale => self.lactatingFemale[1],
            };
        }

        if (age < 51) {
            return switch (genderData) {
                .male => self.male[3],
                .female => self.female[3],
                .pregnantFemale => self.pregnantFemale[2],
                .lactatingFemale => self.lactatingFemale[2],
            };
        }

        if (age < 70) return if (genderData == .male) self.male[4] else self.female[4];

        return if (genderData == .male) self.male[5] else self.female[5];
    }
};
