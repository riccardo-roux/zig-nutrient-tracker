const std = @import("std");
const SeekableReader = @import("foods/seekable_reader.zig");

const BasicFoodDescription = struct {
    description: []const u8,
};

pub fn stringToFileName(allocator: std.mem.Allocator, input: []const u8) ![]u8 {
    var chars = std.ArrayList(u8){};
    defer chars.deinit(allocator);

    for (input) |c| {
        switch (c) {
            'a'...'z', 'A'...'Z', '-', ',' => try chars.append(allocator, c),
            else => {
                if (chars.getLastOrNull() orelse ' ' == '_') continue; //if the last one was also an unknown character, do not append a new _

                try chars.append(allocator, '_');
            },
        }
    }

    return try chars.toOwnedSlice(allocator);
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

        while (true) {
            const c = try reader.readByte();
            try chars.append(allocator, c);
            switch (c) {
                '{' => open_brackets_count += 1,
                '}' => open_brackets_count -= 1,
                else => {},
            }

            if (open_brackets_count == 0) break;
        }

        const raw_json_food = try chars.toOwnedSlice(allocator);
        defer allocator.free(raw_json_food);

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
