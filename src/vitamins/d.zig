const Interval = @import("../interval.zig");

const Self = @This();

const D2_TO_D3_COEF = 1.0 / 1.7;

d2: ?Interval = null,
d3: ?Interval = null,

pub fn getD3Equivalent(self: Self) Interval {
    return Interval.add(self.d3, Interval.times_scalar(self.d2, D2_TO_D3_COEF));
}

pub fn add(a: Self, b: Self) Self {
    return .{
        .d2 = Interval.add(a.d2, b.d2),
        .d3 = Interval.add(a.d3, b.d3),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .d2 = Interval.times_scalar(a.d2, coef),
        .d3 = Interval.times_scalar(a.d3, coef),
    };
}
