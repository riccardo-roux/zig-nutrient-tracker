const Interval = @import("../interval.zig");

const std = @import("std");

retinol_equivalent: ?Interval = null,

const Self = @This();

pub const BETA_CAROTENE_TO_RETINOL_COEF = 1.0 / 12.0;

pub fn addBetaCarotene(self: Self, value: Interval) Self {
    return .{
        .retinol_equivalent = Interval.add(
            self.retinol_equivalent,
            Interval.times_scalar(value, BETA_CAROTENE_TO_RETINOL_COEF),
        ),
    };
}

pub fn add(a: Self, b: Self) Self {
    return .{
        .retinol_equivalent = Interval.add(a.retinol_equivalent, b.retinol_equivalent),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .retinol_equivalent = Interval.times_scalar(a.retinol_equivalent, coef),
    };
}

pub fn compareToRDIAndTUL(self: Self, rdiAndTul: Self, writer: *std.Io.Writer) !void {
    try Interval.printWithRDIAndTUL(self.retinol_equivalent, "Vitamin A (RAE)", "g", writer, rdiAndTul.retinol_equivalent, true);
}
