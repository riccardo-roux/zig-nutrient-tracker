const Interval = @import("../interval.zig");

heme: ?Interval = null,
nonHeme: ?Interval = null,

const Self = @This();

pub fn add(a: Self, b: Self) Self {
    return .{
        .heme = Interval.add(a.heme, b.heme),
        .nonHeme = Interval.add(a.nonHeme, b.nonHeme),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .heme = Interval.times_scalar(a.heme, coef),
        .nonHeme = Interval.times_scalar(a.nonHeme, coef),
    };
}
