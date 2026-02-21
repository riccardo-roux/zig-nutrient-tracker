const Interval = @import("../interval.zig");

const Self = @This();

total: ?Interval = null,

cystine: ?Interval = null,
histidine: ?Interval = null,
isoleucine: ?Interval = null,
leucine: ?Interval = null,
lysine: ?Interval = null,
methionine: ?Interval = null,
phenylalanine: ?Interval = null,
threonine: ?Interval = null,
tryptophan: ?Interval = null,
tyrosine: ?Interval = null,
valine: ?Interval = null,

pub fn add(a: Self, b: Self) Self {
    return .{
        .total = Interval.add(a.total, b.total),
        .cystine = Interval.add(a.cystine, b.cystine),
        .histidine = Interval.add(a.histidine, b.histidine),
        .isoleucine = Interval.add(a.isoleucine, b.isoleucine),
        .leucine = Interval.add(a.leucine, b.leucine),
        .lysine = Interval.add(a.lysine, b.lysine),
        .methionine = Interval.add(a.methionine, b.methionine),
        .phenylalanine = Interval.add(a.phenylalanine, b.phenylalanine),
        .threonine = Interval.add(a.threonine, b.threonine),
        .tryptophan = Interval.add(a.tryptophan, b.tryptophan),
        .tyrosine = Interval.add(a.tyrosine, b.tyrosine),
        .valine = Interval.add(a.valine, b.valine),
    };
}

pub fn times_scalar(a: Self, coef: f64) Self {
    return .{
        .total = Interval.times_scalar(a.total, coef),
        .cystine = Interval.times_scalar(a.cystine, coef),
        .histidine = Interval.times_scalar(a.histidine, coef),
        .isoleucine = Interval.times_scalar(a.isoleucine, coef),
        .leucine = Interval.times_scalar(a.leucine, coef),
        .lysine = Interval.times_scalar(a.lysine, coef),
        .methionine = Interval.times_scalar(a.methionine, coef),
        .phenylalanine = Interval.times_scalar(a.phenylalanine, coef),
        .threonine = Interval.times_scalar(a.threonine, coef),
        .tryptophan = Interval.times_scalar(a.tryptophan, coef),
        .tyrosine = Interval.times_scalar(a.tyrosine, coef),
        .valine = Interval.times_scalar(a.valine, coef),
    };
}
