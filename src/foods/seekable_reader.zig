const std = @import("std");

const Self = @This();

reader: std.Io.Reader,
seeked: ?u8 = null,

pub fn init(reader: std.Io.Reader) Self {
    return .{
        .reader = reader,
    };
}

pub fn seekByte(self: *Self) !u8 {
    if (self.seeked) |unwrap| return unwrap;

    var byte: [1]u8 = undefined;
    try self.reader.readSliceAll(&byte);

    self.seeked = byte[0];

    return self.seeked.?;
}

pub fn readByte(self: *Self) !u8 {
    if (self.seeked) |unwrap| {
        self.seeked = null;
        return unwrap;
    }

    var byte: [1]u8 = undefined;

    try self.reader.readSliceAll(&byte);

    return byte[0];
}
