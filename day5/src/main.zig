// [0->9] [oct] [1->9] [*6] [7] [bksp] [5] [*9] [/2]
const std = @import("std");

// [0->9]
fn a(value: u64) !u64 {
    var buffer: [64]u8 = undefined;
    const value_string = try std.mem.print(&buffer, "{d}", .{value});
    const len = value_string.len;
    var value_string_replaced: [32]u8 = undefined;
    _ = std.mem.replace(u8, value_string, "0", "9", &value_string_replaced);
    const result = try std.fmt.parseInt(u64, value_string_replaced[0..len], 10);
    return result;
}

test "0->9" {
    try std.testing.expectEqual(999, a(900));
    try std.testing.expectEqual(9, a(0));
}

//  [oct]
fn b(value: u64) !u64 {
    var buffer: [64]u8 = undefined;
    const value_string = try std.mem.print(&buffer, "{o}", .{value});
    const result = try std.fmt.parseInt(u64, value_string, 10);

    return result;
}

test "oct" {
    try std.testing.expectEqual(0, b(0));
    try std.testing.expectEqual(10, b(8));
    try std.testing.expectEqual(173, b(123));
    try std.testing.expectEqual(255, b(173));
}

// [1->9]
fn c(value: u64) !u64 {
    var buffer: [64]u8 = undefined;
    const value_string = try std.mem.print(&buffer, "{d}", .{value});
    const len = value_string.len;
    var value_string_replaced: [32]u8 = undefined;
    _ = std.mem.replace(u8, value_string, "1", "9", &value_string_replaced);
    const result = try std.fmt.parseInt(u64, value_string_replaced[0..len], 10);
    return result;
}

// [*6]
fn d(value: u64) !u64 {
    return value * 6;
}

// [7]
fn e(value: u64) !u64 {
    if (value == 0) return 7;
    var buffer: [64]u8 = undefined;
    const value_string = try std.mem.print(&buffer, "{d}", .{value});
    const len = value_string.len;
    buffer[len] = '7';
    const result = try std.fmt.parseInt(u64, buffer[0 .. len + 1], 10);
    return result;
}

test "7" {
    try std.testing.expectEqual(7, e(0));
    try std.testing.expectEqual(17, e(1));
}

// [bksp]
fn f(value: u64) !u64 {
    if (value == 0) return 7;
    var buffer: [64]u8 = undefined;
    const value_string = try std.mem.print(&buffer, "{d}", .{value});
    const len = value_string.len;
    if (len == 1) return 0;
    const result = try std.fmt.parseInt(u64, buffer[0 .. len - 1], 10);
    return result;
}

//  [5]
fn g(value: u64) !u64 {
    if (value == 0) return 5;
    var buffer: [64]u8 = undefined;
    const value_string = try std.mem.print(&buffer, "{d}", .{value});
    const len = value_string.len;
    buffer[len] = '5';
    const result = try std.fmt.parseInt(u64, buffer[0 .. len + 1], 10);
    return result;
}

// [*9]
fn h(value: u64) !u64 {
    return value * 9;
}

// [/2]
fn i(value: u64) !u64 {
    return value / 2;
}

// const Funs = enum { a, b, c };
const Funs = enum { a, b, c, d, e, f, g, h, i };

fn combinations_n3(comptime T: type, comptime elems: []const T, buffer: [][3]T) usize {
    var size: usize = 0;
    for (elems) |e1| {
        for (elems) |e2| {
            for (elems) |e3| {
                buffer[size] = .{ e1, e2, e3 };
                size += 1;
            }
        }
    }
    return size;
}

fn apply(value: u64, function: Funs) !u64 {
    return switch (function) {
        .a => try a(value),
        .b => try b(value),
        .c => try c(value),
        .d => try d(value),
        .e => try e(value),
        .f => try f(value),
        .g => try g(value),
        .h => try h(value),
        .i => try i(value),
    };
}

fn recursive_apply(value: u64, buffer: []u64, index: *usize) !void {
    for (std.enums.values(Funs)) |op| {
        const res = try apply(value, op);
        if (res < 10000 and std.mem.findScalar(u64, buffer[0..index.*], res) == null) {
            buffer[index.*] = res;
            index.* += 1;
            try recursive_apply(res, buffer, index);
        }
    }
}

pub fn main() !void {
    var buffer: [4000][3]Funs = undefined;
    const len = combinations_n3(Funs, std.enums.values(Funs), &buffer);
    // std.debug.print("buffer: {any}\n", .{buffer[0..len]});

    var results: [4000]u64 = undefined;
    var size: usize = 0;
    for (0..len) |n| {
        var value: u64 = 0;
        const ops = buffer[n];
        for (ops) |op| {
            value = try apply(value, op);
        }
        // std.debug.print("value: {any}\n", .{ value });
        if (std.mem.findScalar(u64, results[0..size], value) == null) {
            results[size] = value;
            size += 1;
        }
    }

    var sum: u64 = 0;
    for (results[0..size]) |n| {
        sum += n;
    }

    std.debug.print("results: {any}\n", .{results[0..size]});
    std.debug.print("sum: {any}\n", .{sum});
    // for (0..len)
    //

    var buffer2: [1000000]u64 = undefined;
    var index: usize = 0;
    const value: u64 = 0;
    try recursive_apply(value, &buffer2, &index);
    std.debug.print("buffer2: {any}\n", .{ buffer2[0..index] });
    var sum2: u64 = 0;
    for (buffer2[0..index]) |n| {
        sum2 += n;
    }
    std.debug.print("sum2: {any}\n", .{ sum2 });
}
