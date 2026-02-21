const std = @import("std");
const SeekableReader = @import("seekable_reader.zig");

const Self = @This();

field_names: []const []const u8,
data: []const []const []const u8,

fn skipWhitespaces(comptime reader: *SeekableReader) void {
    while (blk: {
        const byte = reader.seekByte() catch break :blk false;
        break :blk byte == ' ' or byte == '\t';
    }) {
        _ = reader.readByte() catch break;
    }
}

fn readNextValue(reader: *SeekableReader, hasNext: *bool) ![]const u8 {
    hasNext.* = false;

    skipWhitespaces(reader);

    const hasDoubleQuotes = if ((reader.seekByte() catch return "") == '"') blk: {
        _ = try reader.readByte();
        break :blk true;
    } else false;

    comptime var comptimeValue: []const u8 = &.{};

    if (hasDoubleQuotes) {
        inline while (true) {
            inline while (true) {
                const byte = try reader.readByte();
                if (byte == '"') break;

                comptimeValue = comptimeValue ++ &[1]u8{byte};
            }

            if ((reader.seekByte() catch ' ') == '"') {
                _ = try reader.readByte();
                comptimeValue = comptimeValue ++ &[1]u8{'"'}; //write the escaped "
                continue;
            }

            break;
        }
    } else {
        var byte: u8 = undefined;
        inline while (blk: {
            byte = reader.seekByte() catch break :blk false;
            break :blk byte != ',' and byte != '\r' and byte != '\n';
        }) {
            comptimeValue = comptimeValue ++ &.{byte};

            _ = try reader.readByte();
        }
    }

    skipWhitespaces(reader);

    const next_byte = reader.seekByte() catch {
        hasNext.* = false;
        return comptimeValue;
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

    return comptimeValue;
}

fn LineType(column_count: ?usize) type {
    return if (column_count) |unwrap| [unwrap][]const u8 else []const []const u8;
}

fn parseLine(comptime reader: *SeekableReader, comptime columnCount: ?usize) !?LineType(columnCount) {
    _ = reader.seekByte() catch return null; //EOF reached

    comptime var line: LineType(columnCount) = if (columnCount) |_| undefined else &.{};

    comptime var hasNext: bool = true;
    comptime var i: usize = 0;

    while (hasNext) : (i += 1) {
        @setEvalBranchQuota(100_000_000);
        const value = try readNextValue(reader, &hasNext);

        if (columnCount) |unwrap| {
            if (i >= unwrap) return error.TooManyColumns;
            line[i] = value;
        } else {
            line = line ++ &[1][]const u8{value};
        }
    }

    if (line.len == 0) return null;

    return line;
}

pub fn parse(comptime reader: *SeekableReader) !Self {
    var self: Self = undefined;
    self.field_names = (try parseLine(reader, null)) orelse return error.EOF;

    self.data = &.{};

    while (try parseLine(reader, self.field_names.len)) |line| {
        self.data = self.data ++ &[1][]const []const u8{&line};
    }

    return self;
}

pub fn toSlice(comptime self: Self, comptime wanted_fields: []const []const u8) ![self.data.len][wanted_fields.len][]const u8 {
    var lines: [self.data.len][wanted_fields.len][]const u8 = undefined;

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

        for (&lines, self.data) |*line, old_line| {
            line[wanted_field_i] = old_line[field_n];
        }
    }

    return lines;
}

test "Decode right CSV" {
    const OK_CSV =
        \\  "id","name","unit_name","nutrient_nbr","rank"
        \\  "2047","Energy (Atwater General Factors)","KCAL","957","280.0"
        \\                "2048","Energy (Atwater Specific Factors)","KCAL","958","290.0"
    ;

    comptime var reader = SeekableReader.init(std.io.Reader.fixed(OK_CSV));

    const data = comptime try Self.parse(&reader);

    try std.testing.expectEqualStrings("id", data.field_names[0]);
}

test "Decode wrong CSV" {
    const NOT_OK_CSV =
        \\  "id","name","unit_name","nutrient_nbr","rank
        \\  "2047","Energy (Atwater General Factors)","KCAL","957","280.0"
        \\     "2048","Energy (Atwater Specific Factors)","KCAL","958","290.0"
    ;

    comptime var reader = SeekableReader.init(std.io.Reader.fixed(NOT_OK_CSV));

    blk: {
        _ = comptime Self.parse(&reader) catch break :blk;

        return error.ReadingInvalidCSVSucceeded;
    }
}
