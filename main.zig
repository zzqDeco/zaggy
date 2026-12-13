const std = @import("std");

const Item = enum { a, b };

const conveyor_size: usize = 10;

var conveyor: [conveyor_size]?Item = @splat(null);

pub fn main() void {
    const ticks: usize = 25;
    var spawned: usize = 0;
    var delivered: usize = 0;
    for (0..ticks) |tick| {
        if (tick % 3 == 0) {
            if (conveyor[conveyor_size - 1] != null) {
                conveyor[conveyor_size - 1] = null;
                delivered += 1;
            }
        }
        {
            var i: usize = conveyor_size - 1;
            while (i > 0) : (i -= 1) {
                if (conveyor[i] == null) {
                    conveyor[i] = conveyor[i - 1];
                    conveyor[i - 1] = null;
                }
            }
        }
        if (conveyor[0] == null) {
            conveyor[0] = switch (spawned % 2) {
                0 => .b,
                1 => .a,
                else => unreachable,
            };
            spawned += 1;
        }
        std.debug.print("At tick {d:0>2} |", .{tick});
        for (0..conveyor_size) |i| {
            std.debug.print(" {s}", .{if (conveyor[i]) |item| switch (item) {
                .a => "A",
                .b => "B",
            } else "_"});
        }
        std.debug.print(" |  delivered = {d}\n", .{delivered});
    }
    var on_belt: usize = 0;
    for (conveyor) |slot| {
        if (slot != null) {
            on_belt += 1;
        }
    }
    std.debug.print("on_belt = {d}, {s}\n", .{ on_belt, switch (spawned == delivered + on_belt) {
        true => "success!",
        false => "fail!",
    } });
}
