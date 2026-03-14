const std = @import("std");

const Self = @This();

reader: *std.Io.Reader,
seeked: ?u8 = null,

pub fn init(reader: *std.Io.Reader) Self {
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

pub fn skipByte(self: *Self) !void {
    _ = try self.readByte();
}

pub fn skipSpaces(self: *Self) !void {
    while (std.ascii.isWhitespace(try self.seekByte())) {
        try self.skipByte();
    }
}

pub fn readUntilDelimiter(self: *Self, allocator: std.mem.Allocator, delimiter: u8) ![]u8 {
    var chars = std.ArrayList(u8){};
    defer chars.deinit(allocator);

    while (true) {
        const c = try self.readByte();
        if (c == delimiter) break;

        try chars.append(allocator, c);
    }

    return try chars.toOwnedSlice(allocator);
}
