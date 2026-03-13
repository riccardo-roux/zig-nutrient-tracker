min: f64,
max: f64,

const std = @import("std");
const Unit = @import("foods/foods.zig").Unit;

const Self = @This();

pub fn fromUnordered(a: f64, b: f64) Self {
    if (a <= b) return .{ .min = a, .max = b };
    return .{ .min = b, .max = a };
}

///The returned Interval goes from the lowest minimum to the highest maximum
pub fn mergeLargest(a: Self, b: Self) Self {
    return .{ .min = if (a.min <= b.min) a.min else b.min, .max = if (a.max <= b.max) b.max else a.max };
}

pub fn exact(value: f64) Self {
    return .{ .min = value, .max = value };
}

pub fn add(a: ?Self, b: ?Self) ?Self {
    if (a == null) return b; //this also handles the case where both are null
    if (b == null) return a;

    return .{ .min = a.?.min + b.?.min, .max = a.?.max + b.?.max };
}

pub fn times(a: ?Self, b: ?Self) ?Self {
    const actual_a = a orelse return null;
    const actual_b = b orelse return null;

    return Self{
        .min = actual_a.min * actual_b.min,
        .max = actual_a.max * actual_b.max,
    };
}

pub fn times_scalar(a: ?Self, coef: f64) ?Self {
    if (a) |unwrap| {
        const min = unwrap.min * coef;
        const max = unwrap.max * coef;

        //should always be positive
        // if (coef < 0)   return Self{ .min = max, .max = min };

        return Self{ .min = min, .max = max };
    }

    return null;
}

pub fn print(self: Self, name: []const u8, unit: ?[]const u8, writer: *std.Io.Writer) !void {
    var min = self.min;
    var max = self.max;
    var unit_mut = unit;

    if (unit) |unit_unwrap| {
        if (min == 0) {
            if (std.mem.eql(u8, unit_unwrap, "g") and max < 1) {
                max *= 1000;
                unit_mut = "mg";

                if (max < 1) {
                    max *= 1000;
                    unit_mut = "µg";
                }
            }
        } else {
            if (std.mem.eql(u8, unit_unwrap, "g") and min < 1) {
                min *= 1000;
                max *= 1000;
                unit_mut = "mg";

                if (min < 1) {
                    min *= 1000;
                    max *= 1000;
                    unit_mut = "µg";
                }
            }
        }
    }

    try writer.print("{s} : {d:.2} - {d:.2} {s}", .{ name, min, max, unit_mut orelse "" });
}
