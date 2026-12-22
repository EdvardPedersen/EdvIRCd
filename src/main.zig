const std = @import("std");
const Io = std.Io;

const User = struct {

};

const Channel = struct {

};

const ClientEvent = union(enum) {
    message: anyerror![]u8,
    trigger: anyerror![]u8,
};

const Server = struct {
    user: std.StringHashMap(User),
    channels: std.StringHashMap(Channel),
    io: std.Io,

    pub fn establish(self: *Server, conn: std.Io.net.Stream) !void {
        defer conn.close(self.io);
        var rcv: [1024]u8 = undefined;

        var reader = conn.reader(self.io, &rcv);

        const rdi = &reader.interface;

        var buf: [1024]ClientEvent = undefined;
        var s = std.Io.Select(ClientEvent).init(self.io, &buf);

        try s.concurrent(.message, std.Io.Reader.takeSentinel, .{rdi, '\n'});

        while(true) {
            const val = s.await();
            switch (val) {
                .message => |text| if (text) |line| std.debug.print("{s}", .{line}), 
                .trigger => |trigger| if (trigger) |line| std.debug.print("{s}", .{line}),
            }
        }

    }
};


pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const addr = try std.Io.net.IpAddress.resolve(io, "127.0.0.1", 6667);
    var server = try addr.listen(io, .{.reuse_address = true});

    var srv: Server = .{.user = .init(init.gpa), .channels = .init(init.gpa), .io = io};

    while(true) {
        const stream = try server.accept(io);
        _ = io.async(Server.establish, .{&srv, stream});
    }
}

