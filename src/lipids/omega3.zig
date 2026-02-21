const Interval = @import("../interval.zig");

const Self = @This();

EPA_equivalent: ?Interval = null,
DHA_equivalent: ?Interval = null,

pub const ALA_TO_EPA_CONVERSION_POURCENTAGE_MEN = Interval{ .min = 0.05, .max = 0.10 };
pub const ALA_TO_EPA_CONVERSION_POURCENTAGE_WOMEN = Interval{ .min = 0.15, .max = 0.25 };

pub const ALA_TO_DHA_CONVERSION_POURCENTAGE = 0.001;

pub const DPA_TO_EPA_CONVERSION_POURCENTAGE = 0.70;
pub const DPA_TO_DHA_CONVERSION_POURCENTAGE = 0.30;

pub fn addALA(self: Self, ALA: Interval, isMale: ?bool) Self {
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

    return Self{
        .EPA_equivalent = Interval.add(self.EPA_equivalent, Interval.times(ALA, coef)),
        .DHA_equivalent = Interval.add(
            self.DHA_equivalent,
            Interval.times_scalar(ALA, ALA_TO_DHA_CONVERSION_POURCENTAGE),
        ),
    };
}

pub fn addDPA(self: Self, DPA: Interval) Self {
    return Self{
        .EPA_equivalent = Interval.add(self.EPA_equivalent, Interval.times_scalar(DPA, DPA_TO_EPA_CONVERSION_POURCENTAGE)),
        .DHA_equivalent = Interval.add(
            self.DHA_equivalent,
            Interval.times_scalar(DPA, DPA_TO_DHA_CONVERSION_POURCENTAGE),
        ),
    };
}

pub fn add(a: Self, b: Self) Self {
    return .{
        .EPA_equivalent = Interval.add(a.EPA_equivalent, b.EPA_equivalent),
        .DHA_equivalent = Interval.add(a.DHA_equivalent, b.DHA_equivalent),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .EPA_equivalent = Interval.times_scalar(a.EPA_equivalent, coef),
        .DHA_equivalent = Interval.times_scalar(a.DHA_equivalent, coef),
    };
}
