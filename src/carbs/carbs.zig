const Interval = @import("../interval.zig");
const Sugars = @import("sugars.zig");

const Self = @This();

fiber: ?Interval = null,
starch: ?Interval = null,
net: ?Interval = null,
sugars: Sugars = .{},

pub fn add(a: Self, b: Self) Self {
    return .{
        .fiber = Interval.add(a.fiber, b.fiber),
        .starch = Interval.add(a.starch, b.starch),
        .net = Interval.add(a.net, b.net),
        .sugars = a.sugars.add(b.sugars),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .fiber = Interval.times_scalar(a.fiber, coef),
        .starch = Interval.times_scalar(a.starch, coef),
        .net = Interval.times_scalar(a.net, coef),
        .sugars = a.sugars.times_scalar(coef),
    };
}
