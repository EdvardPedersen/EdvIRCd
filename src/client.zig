const std = @import("std");
const Io = std.Io;

const Tile = struct {
    id: u32 = 1,
    sent: bool = false,
    ready: bool = false,
    mmap: std.Io.File.MemoryMap = undefined,
    encoded_fname: [255]u8 = @splat(0),
    encoded_fname_len: usize = 0,
    width: u32 = 9,
    height: u32 = 18,
    io: std.Io,

    fn create_shm(self: *Tile, io: std.Io) !void {
        const f = std.c.shm_open("/tile", @bitCast(std.c.O{.ACCMODE = .RDWR, .CREAT = true}), 0o600);
        defer _ = std.c.close(f);
        const tmp_enc = std.base64.standard.Encoder.encode(&self.encoded_fname, "/tile");
        self.encoded_fname_len = tmp_enc.len;
        if(f < 0) return error.ShmOpenFailed;
        const file = std.Io.File{.handle = f, .flags = .{.nonblocking = false}};
        const len = self.width * self.height * 3;
        try file.setLength(io, len);
        self.mmap = try file.createMemoryMap(io, .{.len = len});
        
    }

    fn set_color(self: *Tile, red: u8, green: u8, blue: u8) !void {
        for(0..self.height) |y| {
            for(0..self.width) |x| {
                const offset = (y * self.width + x) * 3;
                self.mmap.memory[offset] = red;
                self.mmap.memory[offset + 1] = green;
                self.mmap.memory[offset + 2] = blue;
            }
        }
        try self.mmap.write(self.io);

    }

    pub fn update(self: *Tile, write: *std.Io.Writer, red: u8, green: u8, blue: u8) !void{
        try self.create_shm(self.io);
        defer self.mmap.destroy(self.io);
        try self.set_color(red, green, blue);
        var buf: [1024]u8 = undefined;
        const tmp = try std.mem.print(&buf, "\x1b_Gt=s,C=1,i={},a=T,f=24,s={},v={};{s}\x1b\\", .{self.id, self.width, self.height, self.encoded_fname[0..self.encoded_fname_len]});
        _ = try write.write(tmp);
        try write.flush();
    }
};

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var in_buf: [4096]u8 = undefined;
    var in = std.Io.File.stdin().reader(io, &in_buf);
    var stdin = &in.interface;

    var out_buf: [4096]u8 = undefined;
    var out = std.Io.File.stdout().writer(io, &out_buf);

    const stdout = &out.interface;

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

    var num: u8 = 0;

    var t: Tile = .{.io = io};
    while(true) {
        try t.update(stdout, num, 255-num, 0);
        num = (num + 1) % 255;
        _ = try stdin.takeDelimiter('\\');
        //std.debug.print("HELLO {s}\n", .{tmp});
    }
}
