const std = @import("std");
pub fn main() void {
    std.debug.print("Win7 native OK: {d}\n", .{std.time.milliTimestamp()});
}
