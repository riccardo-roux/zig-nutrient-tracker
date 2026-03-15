const Interval = @import("../interval.zig");
const Omega3 = @import("omega3.zig");

const std = @import("std");

const Self = @This();

const OMEGA6_PER_EPADHA_RATIO_RDI_TUL = Interval{
    .min = 0,
    .max = 5,
};

cholesterol: ?Interval = null,
@"Total fat": ?Interval = null,
saturated: ?Interval = null,
monounsaturated: ?Interval = null,
polyunsaturated: ?Interval = null,
omega3: Omega3 = .{},
omega6: ?Interval = null,
trans: ?Interval = null,

pub fn add(a: Self, b: Self) Self {
    return .{
        .cholesterol = Interval.add(a.cholesterol, b.cholesterol),
        .@"Total fat" = Interval.add(a.@"Total fat", b.@"Total fat"),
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
        .@"Total fat" = Interval.times_scalar(a.@"Total fat", coef),
        .saturated = Interval.times_scalar(a.saturated, coef),
        .monounsaturated = Interval.times_scalar(a.monounsaturated, coef),
        .polyunsaturated = Interval.times_scalar(a.polyunsaturated, coef),
        .omega3 = a.omega3.times_scalar(coef),
        .omega6 = Interval.times_scalar(a.omega6, coef),
        .trans = Interval.times_scalar(a.trans, coef),
    };
}

pub fn compareToRDIAndTUL(self: Self, rdiAndTul: Self, writer: *std.Io.Writer, isMale: ?bool) !void {
    inline for (std.meta.fields(Self)) |field| {
        const casted: std.builtin.Type.StructField = field;

        switch (casted.type) {
            ?Interval => {
                try Interval.printWithRDIAndTUL(@field(self, casted.name), casted.name, "g", writer, @field(rdiAndTul, casted.name), true);
            },
            Omega3 => {
                const casted_casted: Omega3 = @field(self, casted.name);
                try casted_casted.compareToRDIAndTUL(rdiAndTul.omega3, writer, isMale);
            },
            else => @compileError("Unexpected type " ++ @typeName(casted.type)),
        }
    }

    const full_epa_dha_equivalent = self.omega3.getFullEPADHAEquivalent(isMale) orelse return;
    const omega6 = self.omega6 orelse return;

    const o6_o3_ratio = Interval{
        .min = full_epa_dha_equivalent.min / omega6.max,
        .max = full_epa_dha_equivalent.max / omega6.min,
    };

    try Interval.printWithRDIAndTUL(o6_o3_ratio, "w6/w3 ratio (EPA+DHA equivalent)", null, writer, OMEGA6_PER_EPADHA_RATIO_RDI_TUL, true);
}
