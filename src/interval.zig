min: f64,
max: f64,

const Self = @This();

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
