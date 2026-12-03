const std = @import("std");

const grid_size = 141;

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    const file = try std.Io.Dir.cwd().openFile(io, "input", .{});
    defer file.close(io);

    var grid: [grid_size][grid_size]u8 = undefined;

    var buffer: [4096]u8 = undefined;
    var reader = file.reader(io, &buffer);
    var row: usize = 0;
    while (try reader.interface.takeDelimiter('\n')) |line| {
        for (line, 0..) |c, col| {
            grid[col][row] = if (c == '#') 1 else 0;
        }
        row += 1;
    }

    var result_1: u32 = 0;
    for (1..grid_size + 1) |square_size| {
        for (0..grid_size - square_size) |y| {
            for (0..grid_size - square_size) |x| {
                const c1 = grid[x][y] == 1;
                const c2 = grid[x + square_size][y] == 1;
                const c3 = grid[x][y + square_size] == 1;
                const c4 = grid[x + square_size][y + square_size] == 1;
                if (c1 and c2 and c3 and c4) result_1 += 1;
            }
        }
    }
    std.debug.print("result_1: {any}\n", .{result_1});

    var result_2: u32 = 0;
    for (1..grid_size + 1) |square_size| {
        for (0..grid_size - square_size) |y| {
            for (0..grid_size - square_size) |x| {
                for (0..square_size) |rotation| {
                    const x1 = x + rotation;
                    const x2 = x + square_size;
                    const x3 = x + square_size - rotation;
                    const x4 = x;
                    const y1 = y;
                    const y2 = y + rotation;
                    const y3 = y + square_size;
                    const y4 = y + square_size - rotation;
                    const c1 = grid[x1][y1] == 1;
                    const c2 = grid[x2][y2] == 1;
                    const c3 = grid[x3][y3] == 1;
                    const c4 = grid[x4][y4] == 1;
                    if (c1 and c2 and c3 and c4) result_2 += 1;
                }
            }
        }
    }
    std.debug.print("result_2: {any}\n", .{result_2});
}
