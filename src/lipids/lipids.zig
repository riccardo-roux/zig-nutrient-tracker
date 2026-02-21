const Interval = @import("../interval.zig");
const Omega3 = @import("omega3.zig");

const Self = @This();

cholesterol: ?Interval = null,
total: ?Interval = null,
saturated: ?Interval = null,
monounsaturated: ?Interval = null,
polyunsaturated: ?Interval = null,
omega3: Omega3 = .{},
omega6: ?Interval = null,
trans: ?Interval = null,

pub fn add(a: Self, b: Self) Self {
    return .{
        .cholesterol = Interval.add(a.cholesterol, b.cholesterol),
        .total = Interval.add(a.total, b.total),
        .saturated = Interval.add(a.saturated, b.saturated),
        .monounsaturated = Interval.add(a.monounsaturated, b.monounsaturated),
        .polyunsaturated = Interval.add(a.polyunsaturated, b.polyunsaturated),
        .omega3 = a.omega3.add(b.omega3),
        .omega6 = Interval.add(a.omega6, b.omega6),
        .trans = Interval.add(a.trans, b.trans),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .cholesterol = Interval.times_scalar(a.cholesterol, coef),
        .total = Interval.times_scalar(a.total, coef),
        .saturated = Interval.times_scalar(a.saturated, coef),
        .monounsaturated = Interval.times_scalar(a.monounsaturated, coef),
        .polyunsaturated = Interval.times_scalar(a.polyunsaturated, coef),
        .omega3 = a.omega3.times_scalar(coef),
        .omega6 = Interval.times_scalar(a.omega6, coef),
        .trans = Interval.times_scalar(a.trans, coef),
    };
}
