const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    // const gpa = init.gpa;

    const waypoints = "roygbv";
    var lookup: [122]usize = @splat(0);

    for (waypoints, 0..) |waypoint, i| {
        lookup[waypoint] = i;
    }


    const file = try std.Io.Dir.cwd().openFile(io, "input", .{});
    defer file.close(io);

    var file_buffer: [4096]u8 = undefined;
    var reader = file.reader(io, &file_buffer);
    var result_1: usize = 0;
    var result_2: usize = 0;
    var precedent: usize = 0;
    while (reader.interface.takeByte()) |byte| {
        if (byte == 10) break;
        result_2 += 1;
        const waypoint_value = lookup[byte];
        
        const diff = if (precedent >= waypoint_value)
            waypoints.len + waypoint_value - precedent
        else
            waypoint_value - precedent;

        result_1 += diff;
        precedent = waypoint_value;
    } else |err| if (err != error.EndOfStream) return err;
    result_2 *=6;
    result_2 -= 1; // red to violet is 5
    result_2 -= 1; // violet to blue is is 5
    result_2 -= 1; // blue to g is 5
    result_2 -= 1; // g to y is 5
    result_2 -= 1; // y to o is 5
    std.debug.print("result 1: {any}\n", .{result_1});
    std.debug.print("result 2: {any}\n", .{result_2});
}
