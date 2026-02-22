const std = @import("std");
const Interval = @import("../interval.zig");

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

    pub fn getRealValue(self: Self, interval: Interval) Interval {
        const powerOfTen: f64 = switch (self) {
            .G, .KCAL => 0.0,
            .MG => -3.0,
            .UG => -6.0,
        };

        const coef = std.math.pow(f64, 10, powerOfTen);

        return Interval.times_scalar(interval, coef).?;
    }
};
