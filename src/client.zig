const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var in_buf: [4096]u8 = undefined;
    var in = std.Io.File.stdin().reader(io, &in_buf);
    var stdin = &in.interface;

    var out_buf: [4096]u8 = undefined;
    var out = std.Io.File.stdout().writer(io, &out_buf);

    var stdout = &out.interface;

    var imgout: [4096]u8 = undefined;
    var color: [300]u8 = undefined;
    for(0..10) |x| {
        for(0..10) |y| {
            const idx = (x * 10 + y) * 3;
            color[idx] = 0xff;
            color[idx+1] = 0x00;
            color[idx+2] = 0x00;
        }
    }

    var enc = std.base64.standard;
    const imout = enc.Encoder.encode(&imgout, &color);

    _ = try stdout.write(&[_]u8{0x1b, '[', '0', 'm', 'H', 'E', 'L', 'L', 'O'});
    _ = try stdout.write("\x1b_Ga=T,f=24,s=10,v=10;");
    _ = try stdout.write(imout);
    _ = try stdout.write("\x1b\\");
    try stdout.flush();
    while(true) {
        const data = try stdin.takeDelimiter('\\') orelse "OIOI";
        std.debug.print("{s}", .{data});
    }
}

