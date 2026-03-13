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
folate: ?Interval = null,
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
        .folate = Interval.add(a.folate, b.folate),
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
        .folate = Interval.times_scalar(a.folate, coef),
        .b12 = Interval.times_scalar(a.b12, coef),
        .c = Interval.times_scalar(a.c, coef),
        .d = a.d.times_scalar(coef),
        .e = Interval.times_scalar(a.e, coef),
        .k = a.k.times_scalar(coef),
    };
}
