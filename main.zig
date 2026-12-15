const std = @import("std");

const World = struct {
    const Item = enum { a, b };

    const TileType = enum { empty, source, hub, up, down, left, right };

    const Pos = struct {
        row: usize,
        col: usize,

        fn eql(self: Pos, other: Pos) bool {
            return self.row == other.row and self.col == other.col;
        }
    };

    const Point = struct {
        tile: TileType = .empty,
        item: ?Item = null,
        father: ?Pos = null,
    };

    pub const height: usize = 5;
    pub const width: usize = 8;

    pub const hub_ticks: usize = 3;

    map: [height][width]Point,
    source: Pos,
    hub: Pos,

    ticks: usize = 0,

    spawned: usize = 0,
    delivered: usize = 0,

    fn next(p: Pos, tile: TileType) ?Pos {
        return switch (tile) {
            .up => if (p.row > 0) .{ .row = p.row - 1, .col = p.col } else null,
            .down => if (p.row + 1 < height) .{ .row = p.row + 1, .col = p.col } else null,
            .left => if (p.col > 0) .{ .row = p.row, .col = p.col - 1 } else null,
            .right, .source => if (p.col + 1 < width) .{ .row = p.row, .col = p.col + 1 } else null,
            .empty, .hub => null,
        };
    }

    pub fn init(photo: *const [height][width]u8) !@This() {
        var map: [height][width]Point = undefined;
        var source: ?Pos = null;
        var hub: ?Pos = null;
        for (0..height) |i| {
            for (0..width) |j| {
                map[i][j] = .{ .tile = switch (photo[i][j]) {
                    '.' => .empty,
                    'S' => blk: {
                        if (source != null) return error.MultipleSources;
                        source = .{ .row = i, .col = j };
                        break :blk .source;
                    },
                    'H' => blk: {
                        if (hub != null) return error.MultipleHubs;
                        hub = .{ .row = i, .col = j };
                        break :blk .hub;
                    },
                    '^' => .up,
                    'v' => .down,
                    '<' => .left,
                    '>' => .right,
                    else => return error.InvalidTile,
                } };
            }
        }
        const source_pos = source orelse return error.MissingSource;
        const hub_pos = hub orelse return error.MissingHub;

        var p: Pos = source_pos;
        var steps: usize = 0;
        while (!p.eql(hub_pos)) : (steps += 1) {
            if (steps >= height * width) return error.BrokenPath;
            const nxt = next(p, map[p.row][p.col].tile) orelse return error.BrokenPath;
            map[nxt.row][nxt.col].father = p;
            p = nxt;
        }
        return .{ .map = map, .source = source_pos, .hub = hub_pos };
    }

    pub fn tick(self: *World) void {
        self.ticks += 1;
        if (self.ticks % hub_ticks == 0) {
            if (self.map[self.hub.row][self.hub.col].item != null) {
                self.map[self.hub.row][self.hub.col].item = null;
                self.delivered += 1;
            }
        }
        var p: Pos = self.hub;
        while (self.map[p.row][p.col].father) |father_pos| : (p = father_pos) {
            if (self.map[p.row][p.col].item == null and self.map[father_pos.row][father_pos.col].item != null) {
                self.map[p.row][p.col].item = self.map[father_pos.row][father_pos.col].item;
                self.map[father_pos.row][father_pos.col].item = null;
            }
        }
        if (self.map[self.source.row][self.source.col].item == null) {
            self.map[self.source.row][self.source.col].item = switch (self.spawned % 2) {
                0 => .b,
                1 => .a,
                else => unreachable,
            };
            self.spawned += 1;
        }
    }

    pub fn render(self: *const World) void {
        std.debug.print("=== tick {d:0>2} | spawned: {d} | delivered: {d} ===\n", .{ self.ticks, self.spawned, self.delivered });
        for (0..height) |row| {
            for (0..width) |col| {
                std.debug.print(" {s} ", .{if (self.map[row][col].item) |item| switch (item) {
                    .a => "A",
                    .b => "B",
                } else switch (self.map[row][col].tile) {
                    .empty => ".",
                    .source => "S",
                    .up => "^",
                    .down => "v",
                    .left => "<",
                    .right => ">",
                    .hub => "H",
                }});
            }
            std.debug.print("\n", .{});
        }
        std.debug.print("\n", .{});
    }

    pub fn onBelt(self: *const World) usize {
        var count: usize = 0;
        for (self.map) |row| {
            for (row) |cell| {
                if (cell.item != null) count += 1;
            }
        }
        return count;
    }
};

pub fn main() !void {
    //输入下面的进行初始化
    //row=0:  . . . . . . . .
    //row=1:  . S > > > v . .
    //row=2:  . . . . . v . .
    //row=3:  . . H < < < . .
    //row=4:  . . . . . . . .
    const map = [World.height][World.width]u8{
        .{ '.', '.', '.', '.', '.', '.', '.', '.' },
        .{ '.', 'S', '>', '>', '>', 'v', '.', '.' },
        .{ '.', '.', '.', '.', '.', 'v', '.', '.' },
        .{ '.', '.', 'H', '<', '<', '<', '.', '.' },
        .{ '.', '.', '.', '.', '.', '.', '.', '.' },
    };
    var world = try World.init(&map);
    world.render();
    for (0..25) |_| {
        world.tick();
        world.render();
    }
    if (world.spawned == world.delivered + world.onBelt()) {
        std.debug.print("all accounted for\n", .{});
    } else {
        std.debug.print("mismatch: spawned {d}, delivered {d}, on belt {d}\n", .{ world.spawned, world.delivered, world.onBelt() });
    }
}
