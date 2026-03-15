const std = @import("std");
const Interval = @import("../interval.zig");
const VitaminA = @import("a.zig");
const VitaminD = @import("d.zig");
const VitaminK = @import("k.zig");

const Self = @This();

a: VitaminA = .{},
b1: ?Interval = null,
b2: ?Interval = null,
b3: ?Interval = null,
b5: ?Interval = null,
b6: ?Interval = null,
b7: ?Interval = null,
b9: ?Interval = null,
b12: ?Interval = null,
c: ?Interval = null,
d: VitaminD = .{},
e: ?Interval = null,
k: VitaminK = .{},

pub fn add(a: Self, b: Self) Self {
    return .{
        .a = a.a.add(b.a),
        .b1 = Interval.add(a.b1, b.b1),
        .b2 = Interval.add(a.b2, b.b2),
        .b3 = Interval.add(a.b3, b.b3),
        .b5 = Interval.add(a.b5, b.b5),
        .b6 = Interval.add(a.b6, b.b6),
        .b7 = Interval.add(a.b7, b.b7),
        .b9 = Interval.add(a.b9, b.b9),
        .b12 = Interval.add(a.b12, b.b12),
        .c = Interval.add(a.c, b.c),
        .d = a.d.add(b.d),
        .e = Interval.add(a.e, b.e),
        .k = a.k.add(b.k),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .a = a.a.times_scalar(coef),
        .b1 = Interval.times_scalar(a.b1, coef),
        .b2 = Interval.times_scalar(a.b2, coef),
        .b3 = Interval.times_scalar(a.b3, coef),
        .b5 = Interval.times_scalar(a.b5, coef),
        .b6 = Interval.times_scalar(a.b6, coef),
        .b7 = Interval.times_scalar(a.b7, coef),
        .b9 = Interval.times_scalar(a.b9, coef),
        .b12 = Interval.times_scalar(a.b12, coef),
        .c = Interval.times_scalar(a.c, coef),
        .d = a.d.times_scalar(coef),
        .e = Interval.times_scalar(a.e, coef),
        .k = a.k.times_scalar(coef),
    };
}

pub fn compareToRDIAndTUL(self: Self, rdiAndTul: Self, writer: *std.Io.Writer) !void {
    try self.a.compareToRDIAndTUL(rdiAndTul.a, writer);

    try Interval.printWithRDIAndTUL(self.b1, "Vitamin B1", "g", writer, rdiAndTul.b1, true);
    try Interval.printWithRDIAndTUL(self.b2, "Vitamin B2", "g", writer, rdiAndTul.b2, true);
    try Interval.printWithRDIAndTUL(self.b3, "Vitamin B3", "g", writer, rdiAndTul.b3, true);
    try Interval.printWithRDIAndTUL(self.b5, "Vitamin B5", "g", writer, rdiAndTul.b5, true);
    try Interval.printWithRDIAndTUL(self.b6, "Vitamin B6", "g", writer, rdiAndTul.b6, true);
    try Interval.printWithRDIAndTUL(self.b7, "Vitamin B7", "g", writer, rdiAndTul.b7, true);

    try Interval.printWithRDIAndTUL(self.b9, "Vitamin B9", "g", writer, rdiAndTul.b9, true);

    try Interval.printWithRDIAndTUL(self.b12, "Vitamin B12", "g", writer, rdiAndTul.b12, true);

    try Interval.printWithRDIAndTUL(self.c, "Vitamin C", "g", writer, rdiAndTul.c, true);

    try self.d.compareToRDIAndTUL(rdiAndTul.d, writer);

    try Interval.printWithRDIAndTUL(self.e, "Vitamin E", "g", writer, rdiAndTul.e, true);

    try self.k.compareToRDIAndTUL(rdiAndTul.k, writer);
}
