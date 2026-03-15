const Interval = @import("../interval.zig");

const std = @import("std");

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

pub fn compareToRDIAndTUL(self: Self, rdiAndTul: Self, writer: *std.Io.Writer) !void {
    try Interval.printWithRDIAndTUL(self.oxalates, "Oxalates", "g", writer, rdiAndTul.oxalates, true);
    try Interval.printWithRDIAndTUL(self.phytates, "Phytates", "g", writer, rdiAndTul.phytates, true);
}
