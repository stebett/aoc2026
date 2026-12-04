const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    const file = try std.Io.Dir.cwd().openFile(io, "input", .{});
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var reader = file.reader(io, &buffer);
    var line_buffer: [20]u8 = undefined;
    var result_1: usize = 0;
    while (try reader.interface.takeDelimiter('\n')) |line| {
        std.debug.print("line: {s}\n", .{line});
        window_loop: for (1..line.len + 1) |window_size| {
            line_buffer = @splat('?');
            var window: []u8 = line_buffer[0..window_size];
            var char_index: usize = 0;
            for (line) |char| {
                defer char_index = (char_index + 1) % window_size;
                const char_in_window = window[char_index];
                const char_unset = char_in_window == '?';
                if (char_unset) window[char_index] = char;
                if (!char_unset and char == '?') continue;
                if (!char_unset and char != char_in_window) continue :window_loop;
            }
            result_1 += window_size;
            std.debug.print("window: {s}\n", .{window[0..window_size]});
            break;
        }
    }
    std.debug.print("result_1: {any}\n", .{result_1});

    const file2 = try std.Io.Dir.cwd().openFile(io, "input2", .{});
    defer file2.close(io);

    var reader2 = file2.reader(io, &buffer);
    const input2 = try reader2.interface.allocRemaining(gpa, .unlimited);
    defer gpa.free(input2);

    var result_2: usize = 0;
    var line_buffer_2: [8000]u8 = undefined;
    window_loop: for (1..input2.len + 1) |window_size| {
        line_buffer_2 = @splat('?');
        var window: []u8 = line_buffer_2[0..window_size];
        var char_index: usize = 0;
        for (input2) |char| {
            if (char == '\n') continue;
            defer char_index = (char_index + 1) % window_size;
            const char_in_window = window[char_index];
            const char_unset = char_in_window == '?';
            if (char_unset) {
                window[char_index] = char;
                continue;
            }
            if (!char_unset and char == '?') continue;
            if (!char_unset and char != char_in_window) continue :window_loop;
        }
        result_2 = window_size;
        break;
    }
    std.debug.print("result_2: {any}\n", .{result_2});
}
