const Record = struct {
    key: i32,
    value: []const u8,
};

const Leaf = struct {
    count: i32,
    records: [2]Record,
    next: ?*Node,
};

const Internal = struct {
    count: i32,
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
            },
        }
    }
}
