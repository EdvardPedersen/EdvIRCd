const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var out_buf: [4096]u8 = undefined;
    var out = std.Io.File.stdout().writer(io, &out_buf);

    var stdout = &out.interface;

    _ = try stdout.write(&[_]u8{0x8, 'H', 'E', 'L', 'L', 'O'});
    try stdout.flush();
    
}

