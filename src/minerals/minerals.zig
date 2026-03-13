const Interval = @import("../interval.zig");
const Iron = @import("iron.zig");

const Self = @This();

calcium: ?Interval = null,
chromium: ?Interval = null,
copper: ?Interval = null,
iron: Iron = .{},
iodine: ?Interval = null,
magnesium: ?Interval = null,
manganese: ?Interval = null,
phosphorus: ?Interval = null,
potassium: ?Interval = null,
selenium: ?Interval = null,
sodium: ?Interval = null,
zinc: ?Interval = null,

pub fn add(a: Self, b: Self) Self {
    return .{
        .calcium = Interval.add(a.calcium, b.calcium),
        .chromium = Interval.add(a.chromium, b.chromium),
        .copper = Interval.add(a.copper, b.copper),
        .iron = a.iron.add(b.iron),
        .iodine = Interval.add(a.iodine, b.iodine),
        .magnesium = Interval.add(a.magnesium, b.magnesium),
        .manganese = Interval.add(a.manganese, b.manganese),
        .phosphorus = Interval.add(a.phosphorus, b.phosphorus),
        .potassium = Interval.add(a.potassium, b.potassium),
        .selenium = Interval.add(a.selenium, b.selenium),
        .sodium = Interval.add(a.sodium, b.sodium),
        .zinc = Interval.add(a.zinc, b.zinc),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .calcium = Interval.times_scalar(a.calcium, coef),
        .chromium = Interval.times_scalar(a.chromium, coef),
        .copper = Interval.times_scalar(a.copper, coef),
        .iron = a.iron.times_scalar(coef),
        .iodine = Interval.times_scalar(a.iodine, coef),
        .magnesium = Interval.times_scalar(a.magnesium, coef),
        .manganese = Interval.times_scalar(a.manganese, coef),
        .phosphorus = Interval.times_scalar(a.phosphorus, coef),
        .potassium = Interval.times_scalar(a.potassium, coef),
        .selenium = Interval.times_scalar(a.selenium, coef),
        .sodium = Interval.times_scalar(a.sodium, coef),
        .zinc = Interval.times_scalar(a.zinc, coef),
    };
}
