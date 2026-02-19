const Interval = @import("../interval.zig");

const Self = @This();

const D2_TO_D3_COEF = 1.0 / 1.7;

D3_equivalent: ?Interval = null,

pub fn addD2(self: Self, value: Interval) Self {
    return .{
        .D3_equivalent = Interval.add(self.D3_equivalent, Interval.times_scalar(value, D2_TO_D3_COEF)),
    };
}

pub fn add(a: Self, b: Self) Self {
    return .{
        .D3_equivalent = Interval.add(a.D3_equivalent, b.D3_equivalent),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .D3_equivalent = Interval.times_scalar(a.D3_equivalent, coef),
    };
}
