const std = @import("std");
const Io = std.Io;



pub fn set_color(col: *[300]u8, step: u8) void {
    for(0..10) |x| {
        for(0..10) |y| {
            const idx = (x * 10 + y) * 3;
            col[idx] = step;
            col[idx+1] = 0xff - step;
            col[idx+2] = 0x00;
        }
    }
}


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

    var term = try std.posix.tcgetattr(std.Io.File.stdin().handle);
    term.lflag.ECHO = false;
    term.lflag.ICANON = false;
    try std.posix.tcsetattr(std.Io.File.stdin().handle, .NOW, term);


    var sz: std.posix.winsize = undefined;
    _ = std.c.ioctl(0, std.posix.T.IOCGWINSZ, &sz);

    std.debug.print("{}\n", .{sz.row});
    std.debug.print("{}\n", .{sz.col});
    std.debug.print("{}\n", .{sz.xpixel});
    std.debug.print("{}\n", .{sz.ypixel});

    std.debug.print("Char width {}\n", .{sz.xpixel / sz.col});
    std.debug.print("Char height {}\n", .{sz.ypixel / sz.row});

    var enc = std.base64.standard;
    var num: u8 = 0;
    while(true) {
        set_color(&color, num);
        num = (num + 1) % 255;
        const imout = enc.Encoder.encode(&imgout, &color);
        _ = try stdout.write("\x1b_GC=1,i=1,a=T,f=24,s=10,v=10;");
        _ = try stdout.write(imout);
        _ = try stdout.write("\x1b\\");
        try stdout.flush();

        _ = try stdin.takeDelimiter('\\');
    }
}

