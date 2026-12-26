const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const exe = b.addExecutable(.{
        .name = "EdvIRCd",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    run_cmd.addPassthruArgs();

    const c_exe = b.addExecutable(.{
        .name = "EdvIRCd-client",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/client.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });

    b.installArtifact(c_exe);

    const c_run_step = b.step("client", "Run the client");
    const c_run_cmd = b.addRunArtifact(c_exe);
    c_run_step.dependOn(&c_run_cmd.step);

    c_run_cmd.step.dependOn(b.getInstallStep());

    c_run_cmd.addPassthruArgs();
}
