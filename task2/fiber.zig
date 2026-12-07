const std = @import("std");

const Context = extern struct {
    rip: ?*anyopaque,
    rsp: ?*anyopaque,
    rbx: ?*anyopaque,
    rbp: ?*anyopaque,
    r12: ?*anyopaque,
    r13: ?*anyopaque,
    r14: ?*anyopaque,
    r15: ?*anyopaque,
};

extern fn get_context(c: *Context) c_int;
extern fn set_context(c: *Context) void;
extern fn swap_context(out: *Context, in: *Context) void;

extern fn exit(status: c_int) noreturn;

const Fiber = struct {
    stack: [4096]u8,
    ctx: Context,

    pub fn init(
        self: *Fiber,
        function: *const fn () callconv(.c) void,
    ) void {
        self.ctx = std.mem.zeroes(Context);

        var sp = @intFromPtr(&self.stack) + self.stack.len;

        sp = sp & ~@as(usize, 15);
        sp -= 128;

        self.ctx.rip = @ptrCast(@constCast(function));
        self.ctx.rsp = @ptrFromInt(sp);

    }

    pub fn get_context(self: *Fiber) *Context {
        return &self.ctx;
    }
};

fn foo() callconv(.c) void {
    std.debug.print("you called foo!\n", .{});
    exit(0);
}

pub fn main() void {
    var f: Fiber = undefined;
    f.init(&foo);
    const c = f.get_context();
    set_context(c);
}