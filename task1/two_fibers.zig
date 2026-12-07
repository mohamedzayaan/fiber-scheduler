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
    set_context(&goo_ctx);
    unreachable;
}

fn goo() callconv(.c) void {
    std.debug.print("you called goo!\n", .{});
    exit(0);
}

var foo_stack: [4096]u8 = undefined;
var goo_stack: [4096]u8 = undefined;

var foo_ctx = std.mem.zeroes(Context);
var goo_ctx = std.mem.zeroes(Context);

pub fn main() void {

    var foo_sp = @intFromPtr(&foo_stack) + foo_stack.len;
    foo_sp = foo_sp & ~@as(usize, 15);
    foo_sp -= 128;


    var goo_sp = @intFromPtr(&goo_stack) + goo_stack.len;
    goo_sp = goo_sp & ~@as(usize, 15);
    goo_sp -= 128;


    foo_ctx.rip = @ptrCast(@constCast(&foo));
    foo_ctx.rsp = @ptrFromInt(foo_sp);


    goo_ctx.rip = @ptrCast(@constCast(&goo));
    goo_ctx.rsp = @ptrFromInt(goo_sp);


    set_context(&foo_ctx);
}