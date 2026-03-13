const Interval = @import("../interval.zig");

const Self = @This();

k1: ?Interval = null,
k1_derivate: ?Interval = null,
k2: ?Interval = null,

pub fn add(a: Self, b: Self) Self {
    return .{
        .k1 = Interval.add(a.k1, b.k1),
        .k1_derivate = Interval.add(a.k1_derivate, b.k1_derivate),
        .k2 = Interval.add(a.k2, b.k2),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .k1 = Interval.times_scalar(a.k1, coef),
        .k1_derivate = Interval.times_scalar(a.k1_derivate, coef),
        .k2 = Interval.times_scalar(a.k2, coef),
    };
}
