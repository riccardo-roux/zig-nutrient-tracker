const Unit = @import("unit.zig").Unit;
const std = @import("std");
const Food = @import("../food.zig");
const Interval = @import("../interval.zig");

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
    @"Calcium, Ca",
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
    Lactose,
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

    pub fn setValue(self: Self, food: *Food, value: Interval) void {
        const real_value = self.unit.getRealValue(value);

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
            .@"Folate, total" => &food.vitamins.b9,
            .@"Vitamin B-12" => &food.vitamins.b12,
            .@"Vitamin C, total ascorbic acid" => &food.vitamins.c,
            .@"Vitamin D2 (ergocalciferol)" => &food.vitamins.d.d2,
            .@"Vitamin D3 (cholecalciferol)" => &food.vitamins.d.d3,
            .@"Vitamin E (alpha-tocopherol)" => &food.vitamins.e,
            //K2
            .@"Vitamin K (Menaquinone-4)" => &food.vitamins.k.k2,
            //K1'
            .@"Vitamin K (Dihydrophylloquinone)" => &food.vitamins.k.k1_derivate,
            //K1
            .@"Vitamin K (phylloquinone)" => &food.vitamins.k.k1,
            .@"Calcium, Ca" => &food.minerals.calcium,
            .@"Chromium, Cr" => &food.minerals.chromium,
            .@"Copper, Cu" => &food.minerals.copper,
            //TODO perhaps handle the case where the iron kind is unknown
            .@"Iron, Fe" => return,
            .@"Iron, heme" => &food.minerals.iron.heme,
            .@"Iron, non-heme" => &food.minerals.iron.nonHeme,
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
            .@"Sugars, Total" => &food.carbs.sugars.@"Total Sugars",
            .Fructose => &food.carbs.sugars.fructose,
            .Galactose => &food.carbs.sugars.galactose,
            .Glucose => &food.carbs.sugars.glucose,
            .Maltose => &food.carbs.sugars.maltose,
            .Sucrose => &food.carbs.sugars.sucrose,
            .Lactose => &food.carbs.sugars.lactose,
            .Cholesterol => &food.lipids.cholesterol,
            .@"Total lipid (fat)" => &food.lipids.@"Total fat",
            .@"Fatty acids, total saturated" => &food.lipids.saturated,
            .@"Fatty acids, total monounsaturated" => &food.lipids.monounsaturated,
            .@"Fatty acids, total polyunsaturated" => &food.lipids.polyunsaturated,
            .@"PUFA 20:2 n-6 c,c" => &food.lipids.omega6,
            .@"PUFA 18:2 n-6 c,c" => &food.lipids.omega6,
            .@"PUFA 18:3 n-6 c,c,c" => &food.lipids.omega6,
            .@"PUFA 20:4 n-6" => &food.lipids.omega6,
            .@"PUFA 2:4 n-6" => &food.lipids.omega6,
            .@"PUFA 22:6 n-3 (DHA)" => &food.lipids.omega3.DHA,
            .@"PUFA 20:5 n-3 (EPA)" => &food.lipids.omega3.EPA,
            .@"PUFA 22:5 n-3 (DPA)" => &food.lipids.omega3.DPA,
            .@"PUFA 18:3 n-3 c,c,c (ALA)" => &food.lipids.omega3.ALA,
            .@"Fatty acids, total trans" => &food.lipids.trans,
            .Protein => &food.proteins.@"Total proteins",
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

        ptr.* = real_value;
    }
};
