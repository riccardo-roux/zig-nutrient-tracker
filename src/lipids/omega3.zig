const Interval = @import("../interval.zig");

const std = @import("std");

const Self = @This();

EPA: ?Interval = null,
DHA: ?Interval = null,
DPA: ?Interval = null,
ALA: ?Interval = null,

pub const ALA_TO_EPA_CONVERSION_POURCENTAGE_MEN = Interval{ .min = 0.05, .max = 0.10 };
pub const ALA_TO_EPA_CONVERSION_POURCENTAGE_WOMEN = Interval{ .min = 0.15, .max = 0.25 };

pub const ALA_TO_DHA_CONVERSION_POURCENTAGE = 0.001;

pub const DPA_TO_EPA_CONVERSION_POURCENTAGE = 0.70;
pub const DPA_TO_DHA_CONVERSION_POURCENTAGE = 0.30;

pub fn getEPAEquivalent(self: Self, isMale: ?bool) ?Interval {
    return addALAToEPA(addDPAToEPA(self.EPA, self.DPA), self.ALA, isMale);
}

pub fn getDHAEquivalent(self: Self) ?Interval {
    return addALAToDHA(addDPAToDHA(self.DHA, self.DPA), self.ALA);
}

pub fn getFullEPADHAEquivalent(self: Self, isMale: ?bool) ?Interval {
    return Interval.add(self.getEPAEquivalent(isMale), self.getDHAEquivalent());
}

fn addALAToEPA(baseEPA: ?Interval, ALA: ?Interval, isMale: ?bool) ?Interval {
    //if gender is unknown, an interval is used to enforce accuracy
    const coef = if (isMale == null)
        Interval.mergeLargest(
            ALA_TO_EPA_CONVERSION_POURCENTAGE_MEN,
            ALA_TO_EPA_CONVERSION_POURCENTAGE_WOMEN,
        )
    else if (isMale.?)
        ALA_TO_EPA_CONVERSION_POURCENTAGE_MEN
    else
        ALA_TO_EPA_CONVERSION_POURCENTAGE_WOMEN;

    return Interval.add(baseEPA, Interval.times(ALA, coef));
}

fn addALAToDHA(baseDHA: ?Interval, ALA: ?Interval) ?Interval {
    return Interval.add(
        baseDHA,
        Interval.times_scalar(ALA, ALA_TO_DHA_CONVERSION_POURCENTAGE),
    );
}

fn addDPAToEPA(baseEPA: ?Interval, DPA: ?Interval) ?Interval {
    return Interval.add(baseEPA, Interval.times_scalar(DPA, DPA_TO_EPA_CONVERSION_POURCENTAGE));
}

fn addDPAToDHA(baseDHA: ?Interval, DPA: ?Interval) ?Interval {
    return Interval.add(
        baseDHA,
        Interval.times_scalar(DPA, DPA_TO_DHA_CONVERSION_POURCENTAGE),
    );
}

pub fn add(a: Self, b: Self) Self {
    return .{
        .EPA = Interval.add(a.EPA, b.EPA),
        .DHA = Interval.add(a.DHA, b.DHA),
        .DPA = Interval.add(a.DPA, b.DPA),
        .ALA = Interval.add(a.ALA, b.ALA),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .EPA = Interval.times_scalar(a.EPA, coef),
        .DHA = Interval.times_scalar(a.DHA, coef),
        .DPA = Interval.times_scalar(a.DPA, coef),
        .ALA = Interval.times_scalar(a.ALA, coef),
    };
}

pub fn compareToRDIAndTUL(self: Self, rdiAndTul: Self, writer: *std.Io.Writer, isMale: ?bool) !void {
    inline for (std.meta.fields(Self)) |field| {
        const casted: std.builtin.Type.StructField = field;

        try Interval.printWithRDIAndTUL(@field(self, casted.name), casted.name, "g", writer, @field(rdiAndTul, casted.name), true);
    }

    try Interval.print(self.getEPAEquivalent(isMale), "EPA equivalent", "g", writer, true);
    try Interval.print(self.getDHAEquivalent(), "DHA equivalent", "g", writer, true);

    try Interval.printWithRDIAndTUL(self.getFullEPADHAEquivalent(isMale), "EPA+DHA equivalent", "g", writer, rdiAndTul.getFullEPADHAEquivalent(isMale), true);
}
