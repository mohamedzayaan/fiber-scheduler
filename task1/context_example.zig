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

pub fn main() void {
    var x: i8 = 0;
    const pointer: *volatile i8 = &x;
    var contx: Context = undefined;

    _ = get_context(&contx);

    std.debug.print("a message\n", .{});

    if (pointer.* == 0) {
        pointer.* += 1;

        // Restore the saved execution context
        set_context(&contx);
    }
}