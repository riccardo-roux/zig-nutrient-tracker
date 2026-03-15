const Interval = @import("../interval.zig");

const std = @import("std");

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

///TODO make it weighted
pub fn getUnweightedTotal(self: Self) ?Interval {
    return Interval.add(self.heme, self.nonHeme);
}

pub fn compareToRDIAndTUL(self: Self, rdiAndTul: Self, writer: *std.Io.Writer) !void {
    try Interval.print(self.heme, "Heme iron", "g", writer, true);

    try Interval.print(self.nonHeme, "Non-heme iron'", "g", writer, true);

    try Interval.printWithRDIAndTUL(self.getUnweightedTotal(), "Total unweighted iron", "g", writer, rdiAndTul.getUnweightedTotal(), true);
}
