const Interval = @import("../interval.zig");

const std = @import("std");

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

pub fn getUnweightedTotal(self: Self) ?Interval {
    return Interval.add(self.k1, Interval.add(self.k1_derivate, self.k2));
}

pub fn compareToRDIAndTUL(self: Self, rdiAndTul: Self, writer: *std.Io.Writer) !void {
    try Interval.print(self.k1, "Vitamin K1", "g", writer, true);

    try Interval.print(self.k1_derivate, "Vitamin K1'", "g", writer, true);

    try Interval.print(self.k2, "Vitamin K2", "g", writer, true);

    try Interval.printWithRDIAndTUL(self.getUnweightedTotal(), "Total unweighted vitamin K", "g", writer, rdiAndTul.getUnweightedTotal(), true);
}
