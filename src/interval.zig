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

pub fn print(
    self: ?Self,
    name: ?[]const u8,
    unit: ?[]const u8,
    writer: *std.Io.Writer,
    crlf: bool,
) !void {
    try printWithRDIAndTUL(self, name, unit, writer, null, crlf);
}

pub fn adaptDisplayUnit(value: *f64, unit: *[]const u8) void {
    if (!std.mem.eql(u8, unit.*, "g")) return;

    if (value.* < 1) {
        value.* *= 1000;
        unit.* = "mg";

        if (value.* < 1) {
            value.* *= 1000;
            unit.* = "µg";
        }
    }
}

fn isMoreThanATenthDiff(a: f64, b: f64) bool {
    return @abs(a - b) > 0.1;
}

pub fn printWithRDIAndTUL(
    maybe_self: ?Self,
    name: ?[]const u8,
    unit: ?[]const u8,
    writer: *std.Io.Writer,
    rdiAndTul: ?Self,
    crlf: bool,
) anyerror!void {
    const self = maybe_self orelse return;

    var min = self.min;
    var min_unit = unit orelse "";
    var max = self.max;
    var max_unit = unit orelse "";

    Self.adaptDisplayUnit(&min, &min_unit);
    Self.adaptDisplayUnit(&max, &max_unit);

    if (name) |name_unwrap| {
        try writer.print("{s} : ", .{name_unwrap});
    }

    if (isMoreThanATenthDiff(min, max)) {
        if (unit) |_| {
            if (std.mem.eql(u8, min_unit, max_unit)) {
                try writer.print("{d:.2} - {d:.2} {s}", .{ min, max, max_unit });
            } else {
                try writer.print("{d:.2} {s} - {d:.2} {s}", .{ min, min_unit, max, max_unit });
            }
        } else {
            try writer.print("{d:.2} - {d:.2}", .{ min, max });
        }
    } else {
        if (unit) |_| {
            try writer.print("{d:.2} {s} ", .{ min, min_unit });
        } else {
            try writer.print("{d:.2} ", .{min});
        }
    }

    if (rdiAndTul) |rdi_value| {
        if (rdi_value.min > 0) {
            const rdi_percentage = Self.times_scalar(self, 100.0 / rdi_value.min).?;

            try writer.writeAll(" => ");
            try Self.print(rdi_percentage, null, "% of the RDI", writer, false);
        }

        if (rdi_value.max < std.math.inf(f64)) {
            const rdi_percentage = Self.times_scalar(self, 100.0 / rdi_value.max).?;

            try writer.writeAll(" => ");
            try Self.print(rdi_percentage, null, "% of the TUL", writer, false);
        }
    }

    if (crlf) try writer.writeAll("\n");
}
