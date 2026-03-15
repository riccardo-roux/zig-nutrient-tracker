const Interval = @import("../interval.zig");

const std = @import("std");

const Self = @This();

@"Total Sugars": ?Interval = null,
fructose: ?Interval = null,
galactose: ?Interval = null,
glucose: ?Interval = null,
lactose: ?Interval = null,
maltose: ?Interval = null,
sucrose: ?Interval = null,

pub fn add(a: Self, b: Self) Self {
    return .{
        .@"Total Sugars" = Interval.add(a.@"Total Sugars", b.@"Total Sugars"),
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
        .@"Total Sugars" = Interval.times_scalar(a.@"Total Sugars", coef),
        .fructose = Interval.times_scalar(a.fructose, coef),
        .galactose = Interval.times_scalar(a.galactose, coef),
        .glucose = Interval.times_scalar(a.glucose, coef),
        .lactose = Interval.times_scalar(a.lactose, coef),
        .maltose = Interval.times_scalar(a.maltose, coef),
        .sucrose = Interval.times_scalar(a.sucrose, coef),
    };
}

pub fn compareToRDIAndTUL(self: Self, rdiAndTul: Self, writer: *std.Io.Writer) !void {
    inline for (std.meta.fields(Self)) |field| {
        const casted: std.builtin.Type.StructField = field;

        try Interval.printWithRDIAndTUL(@field(self, casted.name), casted.name, "g", writer, @field(rdiAndTul, casted.name), true);
    }
}
