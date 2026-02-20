const std = @import("std");
const csv = @import("csv.zig");
const SeekableReader = @import("seekable_reader.zig");

const food_csv_field_names: []const []const u8 = &.{ "fdc_id", "data_type", "description" };

var food_csv: ?[][food_csv_field_names.len][]u8 = null;

///Returned memory must NOT be freed before the last use of this function
pub fn getFoodCSV(allocator: std.mem.Allocator) ![][food_csv_field_names.len][]u8 {
    if (food_csv) |unwrap| return unwrap;

    var reader = SeekableReader.init(std.Io.Reader.fixed(@embedFile("FoodData_Central_sr_legacy_food_csv_2018-04/food.csv")));

    const base_csv = try csv.parse(allocator, &reader);

    food_csv = try base_csv.toOwnedSlice(allocator, food_csv_field_names);

    return food_csv.?;
}
