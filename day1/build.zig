const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const mod = b.addModule("day1", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
    });

    const exe_module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "day1", .module = mod },
        },
    });

    const exe = b.addExecutable(.{
        .name = "day1",
        .root_module = exe_module,
    });
    b.installArtifact(exe);

    const exe_check = b.addExecutable(.{
        .name = "day1",
        .root_module = exe_module,
    });
    const check_step = b.step("check", "Compile without installing");
    check_step.dependOn(&exe_check.step);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
    const run_step = b.step("run", "Run the app");
    run_step.dependOn(&run_cmd.step);

}
