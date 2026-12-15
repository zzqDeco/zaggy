const std = @import("std");

const World = struct {
    const Item = enum { a, b };

    const TileType = enum { empty, source, hub, up, down, left, right };

    const Pos = struct {
        x: usize,
        y: usize,

        fn eql(self: Pos, other: Pos) bool {
            return self.x == other.x and self.y == other.y;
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
            .up => if (p.x > 0) .{ .x = p.x - 1, .y = p.y } else null,
            .down => if (p.x + 1 < height) .{ .x = p.x + 1, .y = p.y } else null,
            .left => if (p.y > 0) .{ .x = p.x, .y = p.y - 1 } else null,
            .right, .source => if (p.y + 1 < width) .{ .x = p.x, .y = p.y + 1 } else null,
            .empty, .hub => null,
        };
    }

    pub fn init(photo: *const [height][width]u8) @This() {
        var map: [height][width]Point = undefined;
        var source: Pos = undefined;
        var hub: Pos = undefined;
        for (0..height) |i| {
            for (0..width) |j| {
                map[i][j] = .{ .tile = switch (photo[i][j]) {
                    '.' => .empty,
                    'S' => .source,
                    'H' => .hub,
                    '^' => .up,
                    'v' => .down,
                    '<' => .left,
                    '>' => .right,
                    else => unreachable,
                } };
                if (photo[i][j] == 'S') {
                    source = .{ .x = i, .y = j };
                }
                if (photo[i][j] == 'H') {
                    hub = .{ .x = i, .y = j };
                }
            }
        }
        var p: Pos = source;
        while (!p.eql(hub)) {
            const nxt = next(p, map[p.x][p.y].tile);
            map[nxt.x][nxt.y].father = p;
            p = nxt;
        }
        return .{ .map = map, .source = source, .hub = hub };
    }

    pub fn tick(self: *World) void {
        self.ticks += 1;
        if (self.ticks % hub_ticks == 0) {
            if (self.map[self.hub.x][self.hub.y].item != null) {
                self.map[self.hub.x][self.hub.y].item = null;
                self.delivered += 1;
            }
        }
        var p: Pos = self.hub;
        while (self.map[p.x][p.y].father) |father_pos| : (p = father_pos) {
            if (self.map[p.x][p.y].item == null and self.map[father_pos.x][father_pos.y].item != null) {
                self.map[p.x][p.y].item = self.map[father_pos.x][father_pos.y].item;
                self.map[father_pos.x][father_pos.y].item = null;
            }
        }
        if (self.map[self.source.x][self.source.y].item == null) {
            self.map[self.source.x][self.source.y].item = switch (self.spawned % 2) {
                0 => .b,
                1 => .a,
                else => unreachable,
            };
            self.spawned += 1;
        }
    }

    pub fn render(self: *const World) void {
        std.debug.print("=== tick {d} | spawned: {d} | delivered: {d} ===\n", .{ self.ticks, self.spawned, self.delivered });
        var row: usize = 0;
        while (row < height) : (row += 1) {
            var col: usize = 0;
            while (col < width) : (col += 1) {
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
    }

    pub fn onBelt(self: *const World) usize {
        var count: usize = 0;
        var row: usize = 0;
        while (row < height) : (row += 1) {
            var col: usize = 0;
            while (col < width) : (col += 1) {
                if (self.map[row][col].item != null) count += 1;
            }
        }
        return count;
    }
};

pub fn main() void {
    //输入下面的进行初始化
    //x=0:  . . . . . . . .
    //x=1:  . S > > > v . .
    //x=2:  . . . . . v . .
    //x=3:  . . H < < < . .
    //x=4:  . . . . . . . .
    const map = [5][8]u8{
        .{ '.', '.', '.', '.', '.', '.', '.', '.' },
        .{ '.', 'S', '>', '>', '>', 'v', '.', '.' },
        .{ '.', '.', '.', '.', '.', 'v', '.', '.' },
        .{ '.', '.', 'H', '<', '<', '<', '.', '.' },
        .{ '.', '.', '.', '.', '.', '.', '.', '.' },
    };
    var world = World.init(&map);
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
