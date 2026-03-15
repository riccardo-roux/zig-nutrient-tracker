const std = @import("std");
const SeekableReader = @import("foods/seekable_reader.zig");

const MAX_FILE_NAME_LEN = 255;

const BasicFoodDescription = struct {
    description: []const u8,
};

pub fn stringToFileName(allocator: std.mem.Allocator, input: []const u8) ![]u8 {
    var chars = std.ArrayList(u8){};
    defer chars.deinit(allocator);

    for (input) |c| {
        switch (c) {
            'a'...'z', 'A'...'Z', '-', ',', '0'...'9' => try chars.append(allocator, c),
            else => {
                if (chars.getLastOrNull() orelse ' ' == '_') continue; //if the last one was also an unknown character, do not append a new _

                try chars.append(allocator, '_');
            },
        }
    }

    var final_value = try chars.toOwnedSlice(allocator);

    if (final_value.len > MAX_FILE_NAME_LEN) {
        var actual_file_name: [32]u8 = undefined;
        std.crypto.hash.sha3.Sha3_256.hash(final_value, &actual_file_name, .{});

        allocator.free(final_value);

        const actual_file_name_hex = std.fmt.bytesToHex(&actual_file_name, .lower);

        final_value = try allocator.dupe(u8, &actual_file_name_hex);
    }

    return final_value;
}

pub fn main() !void {
    var GPA = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = GPA.deinit();

    const allocator = GPA.allocator();

    const input_file = try getInputFileFromArgs(allocator);

    var raw_reader = input_file.reader(&.{});

    var reader = SeekableReader.init(&raw_reader.interface);

    try reader.skipSpaces();
    std.debug.assert(try reader.readByte() == '{');

    try reader.skipSpaces();

    std.debug.assert(try reader.readByte() == '"');

    const base_dir = blk: {
        const category_name = try reader.readUntilDelimiter(allocator, '"');
        defer allocator.free(category_name);

        std.fs.cwd().makeDir(category_name) catch {};

        break :blk try std.fs.cwd().openDir(category_name, .{});
    };

    try reader.skipSpaces();

    std.debug.assert(try reader.readByte() == ':');

    try reader.skipSpaces();

    std.debug.assert(try reader.readByte() == '[');

    while (true) {
        try reader.skipSpaces();

        switch (try reader.seekByte()) {
            '{' => {},
            ']' => {
                try reader.skipByte();
                break;
            },
            ',' => {
                try reader.skipByte();
                try reader.skipSpaces();
            },
            else => unreachable,
        }

        var chars = std.ArrayList(u8){};
        defer chars.deinit(allocator);

        var open_brackets_count: usize = 0;
        var escape_next_char: bool = false;
        var is_in_string: bool = false;

        while (true) {
            const c = try reader.readByte();
            try chars.append(allocator, c);

            if (escape_next_char) {
                escape_next_char = false;
                continue;
            } else {
                if (c == '"') {
                    is_in_string = !is_in_string;
                    continue;
                }
                if (c == '\\') {
                    escape_next_char = true;
                    continue;
                }
            }

            if (!is_in_string) {
                switch (c) {
                    '{' => open_brackets_count += 1,
                    '}' => open_brackets_count -= 1,
                    else => {},
                }
            }

            if (open_brackets_count == 0) break;
        }

        const raw_json_food = try chars.toOwnedSlice(allocator);
        defer allocator.free(raw_json_food);

        std.debug.print("JSON:\n\n{s}\n\n", .{raw_json_food});

        const food_with_description: std.json.Parsed(BasicFoodDescription) = try std.json.parseFromSlice(BasicFoodDescription, allocator, raw_json_food, .{
            .ignore_unknown_fields = true,
        });
        defer food_with_description.deinit();

        const valid_food_file_name = try stringToFileName(allocator, food_with_description.value.description);
        defer allocator.free(valid_food_file_name);

        const food_file = base_dir.createFile(valid_food_file_name, .{ .exclusive = true }) catch |err| {
            if (err == error.PathAlreadyExists) continue;
            return err;
        };
        defer food_file.close();

        try food_file.writeAll(raw_json_food);
    }
}

fn getInputFileFromArgs(allocator: std.mem.Allocator) !std.fs.File {
    var args = try std.process.argsWithAllocator(allocator);
    defer args.deinit();

    _ = args.skip(); //program name

    const file_name = args.next() orelse return error.MissingInputFileName;

    return std.fs.cwd().openFile(file_name, .{});
}
