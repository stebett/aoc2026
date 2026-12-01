const std = @import("std");
const day1 = @import("day1");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    const file = try std.Io.Dir.cwd().openFile(io, "input", .{});
    defer file.close(io);

    var numbers: std.ArrayList(u64) = .empty;
    defer numbers.deinit(gpa);

    var dict: std.array_hash_map.Auto(u64, u64) = .empty;
    defer dict.deinit(gpa);

    var file_buffer: [4096]u8 = undefined;
    var reader = file.reader(io, &file_buffer);
    while (try reader.interface.takeDelimiter('\n')) |line| {
        const number = try std.fmt.parseInt(u64, line, 10);
        try dict.put(gpa, number, 0);
        try numbers.append(gpa, number);
    }

    for (numbers.items) |n| {
        const count = dict.get(n).?;
        try dict.put(gpa, n, count + 1);
    }

    dict.sort(struct {
        values: []u64,
        pub fn lessThan(self: @This(), a: usize, b: usize) bool {
            return self.values[a] > self.values[b];
        }
    }{ .values = dict.values() });

    const result = dict.keys()[0] * dict.keys()[1] * dict.keys()[2];
    std.debug.print("result: {any}\n", .{result});

    const l = dict.values().len;
    const result2 = dict.keys()[l-1] * dict.keys()[l-2] * dict.keys()[l-3];
    std.debug.print("result2: {any}\n", .{ result2 });
}
