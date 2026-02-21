const Interval = @import("../interval.zig");

const Self = @This();

total: ?Interval = null,
fructose: ?Interval = null,
galactose: ?Interval = null,
glucose: ?Interval = null,
lactose: ?Interval = null,
maltose: ?Interval = null,
sucrose: ?Interval = null,

pub fn add(a: Self, b: Self) Self {
    return .{
        .total = Interval.add(a.total, b.total),
        .fructose = Interval.add(a.fructose, b.fructose),
        .galactose = Interval.add(a.galactose, b.galactose),
        .glucose = Interval.add(a.glucose, b.glucose),
        .lactose = Interval.add(a.lactose, b.lactose),
        .maltose = Interval.add(a.maltose, b.maltose),
        .sucrose = Interval.add(a.sucrose, b.sucrose),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .total = Interval.times_scalar(a.total, coef),
        .fructose = Interval.times_scalar(a.fructose, coef),
        .galactose = Interval.times_scalar(a.galactose, coef),
        .glucose = Interval.times_scalar(a.glucose, coef),
        .lactose = Interval.times_scalar(a.lactose, coef),
        .maltose = Interval.times_scalar(a.maltose, coef),
        .sucrose = Interval.times_scalar(a.sucrose, coef),
    };
}
