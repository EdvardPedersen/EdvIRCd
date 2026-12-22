const std = @import("std");
const Io = std.Io;

const User = struct {

};

const Channel = struct {

};

const Connect = struct {

};

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(arena);
    for (args) |arg| {
        std.log.info("arg: {s}", .{arg});
    }
    const io = init.io;
    const addr = try std.Io.net.IpAddress.resolve(io, "127.0.0.1", 6667);
    var server = try addr.listen(io, .{.reuse_address = true});

    while(true) {
        
    }
}

