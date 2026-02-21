const Interval = @import("../interval.zig");

const Self = @This();

oxalates: ?Interval = null,
phytates: ?Interval = null,

pub fn add(a: Self, b: Self) Self {
    return .{
        .oxalates = Interval.add(a.oxalates, b.oxalates),
        .phytates = Interval.add(a.phytates, b.phytates),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .oxalates = Interval.times_scalar(a.oxalates, coef),
        .phytates = Interval.times_scalar(a.phytates, coef),
    };
}
