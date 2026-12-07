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

fn foo() callconv(.c) void {
    std.debug.print("you called foo!\n", .{});
    exit(0);
}

pub fn main() void {
    var data: [4096]u8 = undefined;
    var sp = @intFromPtr(&data) + data.len;
    sp = sp & ~@as(usize, 15);
    sp -= 128;

    var ctx = std.mem.zeroes(Context);

    ctx.rip = @ptrCast(@constCast(&foo));
    ctx.rsp = @ptrFromInt(sp);
    set_context(&ctx);
    
}