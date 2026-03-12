const std = @import("std");
const Interval = @import("../interval.zig");

pub const Unit = enum(u8) {
    kcal,
    g,
    mg,
    @"µg",

    const Self = @This();

    pub fn parse(value: []const u8) ?Self {
        inline for (std.meta.tags(Self)) |tag| {
            if (std.mem.eql(u8, @tagName(tag), value)) return tag;
        }

        return null;
    }

    pub fn getRealValue(self: Self, interval: Interval) Interval {
        const powerOfTen: f64 = switch (self) {
            .g, .kcal => 0.0,
            .mg => -3.0,
            .@"µg" => -6.0,
        };

        const coef = std.math.pow(f64, 10, powerOfTen);

        return Interval.times_scalar(interval, coef).?;
    }
};
