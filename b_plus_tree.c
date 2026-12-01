#include <stddef.h>

// A Record, e.g. (30, "B").
typedef struct {
  int key;
  const char *value;
} Record;

typedef struct Node Node;

// Leaf node with up to two records and a pointer to the next leaf on the ritht.
typedef struct {
  int count;
  Record records[2];
  Node *next;
} Leaf;

typedef struct {
  int count;
  int separators[2];
  Node *children[3];
} Internal;

struct Node {
  enum { LEAF, INTERNAL } kind;
  union {
    Leaf leaf;
    Internal internal;
  } data;
};

static Node *choose_child(const Internal *node, int key) {
  int i = 0;

  while (i < node->count && key >= node->separators[i]) {
    i++;
  }
  return node->children[i];
}

static const Record *find_record(const Node *root, int key) {
  const Node *node = root;
  while (node->kind == INTERNAL) {
    node = choose_child(&node->data.internal, key);
  }

  const Leaf *leaf = &node->data.leaf;
  for (int i = 0; i < leaf->count; i++) {
    if (leaf->records[i].key == key) {
      return &leaf->records[i];
    }
  }

  return NULL;
}

static int insertIntoLeaf(Leaf *leaf, int key, char *value) {
  if (leaf->count == 2) {
    return 0;
  }
  int i = leaf->count;
  while (i > 0 && key < leaf->records[i].key) {
    leaf->records[i] = leaf->records[i - 1];
    i--;
  }

  leaf->records[i] = (Record){.key = key, .value = value};
  leaf->count++;
  return 1;
}
