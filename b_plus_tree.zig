const Record = struct {
    key: i32,
    value: []const u8,
};

const Leaf = struct {
    count: usize,
    records: [2]Record,
    next: ?*Node,
};

const Internal = struct {
    count: usize,
    separators: [2]i32,
    children: [3]*Node,
};

const Node = union(enum) {
    leaf: Leaf,
    internal: Internal,
};

fn chooseChild(node: *const Internal, key: i32) *const Node {
    var i: usize = 0;

    while (i < node.count and key >= node.separators[i]) {
        i += 1;
    }

    return node.children[i];
}

fn find_records(root: *const Node, key: i32) ?*const Record {
    var node = root;

    while (true) {
        switch (node.*) {
            .internal => |*internal| {
                node = chooseChild(internal, key);
            },
            .leaf => |*leaf| {
                for (leaf.records[0..leaf.count]) |*record| {
                    if (record.key == key) {
                        return record;
                    }
                }
                return null;
            },
        }
    }
}

fn insert_into_leaf(leaf: *Leaf, key: i32, value: []const u8) error{LeafFull}!void {
    if (leaf.count == leaf.records.len) {
        return error.LeafFull;
    }

    var i = leaf.count;

    while (i > 0 and key < leaf.records[i - 1].key) {
        leaf.records[i] = leaf.records[i - 1];
        i -= 1;
    }

    leaf.records[i] = .{ .key = key, .value = value };
    leaf.count += 1;
}

test "find a record in a single leaf" {
    const excpet = @import("std").testing.expect;

    const root: Node = .{
        .leaf = .{
            .count = 2,
            .records = .{
                .{ .key = 35, .value = "E" },
                .{ .key = 40, .value = "D" },
            },
            .next = null,
        },
    };

    const found = find_records(&root, 35);
    try excpet(found != null);
    try excpet(found.?.key == 35);

    try excpet(find_records(&root, 34) == null);
}

test "find records through an internal root" {
    const expect = @import("std").testing.expect;

    var right: Node = .{ .leaf = .{
        .count = 2,
        .records = .{
            .{ .key = 35, .value = "E" },
            .{ .key = 40, .value = "D" },
        },
        .next = null,
    } };
    var middle: Node = .{ .leaf = .{
        .count = 1,
        .records = .{ .{ .key = 30, .value = "C" }, undefined },
        .next = &right,
    } };
    var left: Node = .{ .leaf = .{
        .count = 2,
        .records = .{
            .{ .key = 10, .value = "A" },
            .{ .key = 20, .value = "B" },
        },
        .next = &middle,
    } };

    const root: Node = .{ .internal = .{
        .count = 2,
        .separators = .{ 30, 35 },
        .children = .{ &left, &middle, &right },
    } };

    try expect(find_records(&root, 20) != null);
    try expect(find_records(&root, 30) != null);
    try expect(find_records(&root, 35) != null);
    try expect(find_records(&root, 34) == null);
}

test "insert into a leaf in sorted order" {
    const testing = @import("std").testing;

    var leaf: Leaf = .{
        .count = 1,
        .records = .{ .{ .key = 40, .value = "D" }, undefined },
        .next = null,
    };

    try insert_into_leaf(&leaf, 35, "E");

    try testing.expectEqual(@as(usize, 2), leaf.count);
    try testing.expectEqual(@as(i32, 35), leaf.records[0].key);
    try testing.expectEqual(@as(i32, 40), leaf.records[1].key);
    try testing.expectError(error.LeafFull, insert_into_leaf(&leaf, 37, "F"));
}
