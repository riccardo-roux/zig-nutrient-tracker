const std = @import("std");
const SeekableReader = @import("seekable_reader.zig");

const Self = @This();

field_names: [][]u8,
data: [][][]u8,

pub fn deinit(self: Self, allocator: std.mem.Allocator) void {
    for (self.field_names) |field_name| {
        allocator.free(field_name);
    }
    allocator.free(self.field_names);

    for (self.data) |line| {
        for (line) |field_data| {
            allocator.free(field_data);
        }
        allocator.free(line);
    }
    allocator.free(self.data);
}

fn skipWhitespaces(reader: *SeekableReader) void {
    while (blk: {
        const byte = reader.seekByte() catch break :blk false;
        break :blk byte == ' ' or byte == '\t';
    }) {
        _ = reader.readByte() catch break;
    }
}

///returns null if reached EOF
fn readNextValue(allocator: std.mem.Allocator, reader: *SeekableReader, hasNext: *bool) ![]u8 {
    skipWhitespaces(reader);

    hasNext.* = false;

    const hasDoubleQuotes = if ((reader.seekByte() catch return "") == '"') blk: {
        _ = try reader.readByte();
        break :blk true;
    } else false;

    var value = std.Io.Writer.Allocating.init(allocator);
    defer value.deinit();

    if (hasDoubleQuotes) {
        while (true) {
            while (true) {
                const byte = try reader.readByte();
                if (byte == '"') break;

                try value.writer.writeByte(byte);
            }

            if ((reader.seekByte() catch ' ') == '"') {
                _ = try reader.readByte();
                try value.writer.writeByte('"'); //write the escaped "
                continue;
            }

            break;
        }
    } else {
        var byte: u8 = undefined;
        while (blk: {
            byte = reader.seekByte() catch break :blk false;
            break :blk byte != ',' and byte != '\r' and byte != '\n';
        }) {
            try value.writer.writeByte(byte);
            _ = try reader.readByte();
        }
    }

    skipWhitespaces(reader);

    const final_value_to_return = try value.toOwnedSlice();

    const next_byte = reader.seekByte() catch {
        hasNext.* = false;
        return final_value_to_return;
    };

    switch (next_byte) {
        ',' => {
            _ = try reader.readByte();
            hasNext.* = true;
        },
        '\n' => {
            _ = try reader.readByte();
            hasNext.* = false;
        },
        '\r' => {
            _ = try reader.readByte();
            if (try reader.readByte() != '\n') return error.InvalidCRLF;
            hasNext.* = false;
        },
        else => return error.UnexpectedCharacter,
    }

    return final_value_to_return;
}

fn parseLine(allocator: std.mem.Allocator, reader: *SeekableReader) !?[][]u8 {
    _ = reader.seekByte() catch return null; //EOF reached

    var line = std.ArrayList([]u8){};
    defer line.deinit(allocator);

    var hasNext: bool = true;

    while (hasNext) {
        const value = try readNextValue(allocator, reader, &hasNext);

        try line.append(allocator, value);
    }

    if (line.items.len == 0) return null;

    return try line.toOwnedSlice(allocator);
}

pub fn parse(allocator: std.mem.Allocator, reader: *SeekableReader) !Self {
    var self: Self = undefined;
    self.field_names = (try parseLine(allocator, reader)) orelse return error.EOF;

    std.debug.print("First field name = {s}\n", .{self.field_names[0]});

    var lines = std.ArrayList([][]u8){};
    defer lines.deinit(allocator);

    while (try parseLine(allocator, reader)) |line| {
        try lines.append(allocator, line);
    }

    self.data = try lines.toOwnedSlice(allocator);

    return self;
}

pub fn OwnedSlice(comptime wanted_fields_len: usize) type {
    return struct {
        allocator: std.mem.Allocator,
        data: [][wanted_fields_len][]u8,

        const OwnedSliceSelf = @This();

        pub fn deinit(self: OwnedSliceSelf) void {
            for (self.data) |line| {
                for (line) |line_value| {
                    self.allocator.free(line_value);
                }
            }
            self.allocator.free(self.data);
        }
    };
}

pub fn toOwnedSlice(self: Self, allocator: std.mem.Allocator, comptime wanted_fields: []const []const u8) !OwnedSlice(wanted_fields.len) {
    const lines = try allocator.alloc([wanted_fields.len][]u8, self.data.len);

    inline for (wanted_fields, 0..) |wanted_field, wanted_field_i| {
        const field_n = blk: {
            var field_n: ?usize = null;

            for (self.field_names, 0..) |field_name, i| {
                if (std.mem.eql(u8, wanted_field, field_name)) {
                    field_n = i;
                    break;
                }
            }

            break :blk field_n orelse return error.FieldNotFound;
        };

        for (lines, self.data) |*line, old_line| {
            line[wanted_field_i] = try allocator.dupe(u8, old_line[field_n]);
        }
    }

    return .{ .allocator = allocator, .data = lines };
}

test "Decode right CSV" {
    const OK_CSV =
        \\  "id","name","unit_name","nutrient_nbr","rank"
        \\  "2047","Energy (Atwater General Factors)","KCAL","957","280.0"
        \\                "2048","Energy (Atwater Specific Factors)","KCAL","958","290.0"
    ;

    var reader = SeekableReader.init(std.io.Reader.fixed(OK_CSV));

    const data = try Self.parse(std.testing.allocator, &reader);
    defer data.deinit(std.testing.allocator);

    try std.testing.expectEqualStrings("id", data.field_names[0]);
}

test "Decode wrong CSV" {
    const NOT_OK_CSV =
        \\  "id","name","unit_name","nutrient_nbr","rank
        \\  "2047","Energy (Atwater General Factors)","KCAL","957","280.0"
        \\     "2048","Energy (Atwater Specific Factors)","KCAL","958","290.0"
    ;

    var reader = SeekableReader.init(std.io.Reader.fixed(NOT_OK_CSV));

    const data = Self.parse(std.testing.allocator, &reader) catch return;
    defer data.deinit(std.testing.allocator);

    return error.ReadingInvalidCSVSucceeded;
}
