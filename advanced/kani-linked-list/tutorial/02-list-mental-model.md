# 2. A picture of a linked list

## Values and nodes

A list is an ordered sequence of values. A `Vec` stores its elements in a
contiguous allocation. A linked list instead stores each value in a separate
*node*: a small object holding the value and links to other nodes. The links
tell us the order; neighboring nodes need not be adjacent in memory.

In a **singly** linked list each node has a link to the next node. In a
**doubly** linked list each node also has a link to the previous node. For
example, a three-node list might be pictured as:

```text
first                                           last
  |                                               |
  v                                               v
[prev: none | A | next] <-> [prev | B | next] <-> [prev | C | next: none]
```

The list object keeps endpoints and a count; each node holds a value and its
neighbor links. A missing link is represented by `None` in the starter. The
picture shows logical relationships, not the numerical values of addresses.

Empty and single-element lists have special shapes:

```text
empty:       first = none, last = none, length = 0
one element: first ---> [none | A | none] <--- last, length = 1
```

The endpoints of a one-node list refer to the **same node**, not two copies.
To reach an index in a linked list you normally follow links, so access can
take time proportional to the distance traveled. Linked lists have different
tradeoffs from `Vec` and `VecDeque`; neither is automatically the right choice
for every task.

## Invariants: facts that must remain true

An invariant is a condition a data structure promises to maintain at the
boundaries of its operations. Here are useful invariants to reason about:

- An empty list has no endpoints and has length zero. A nonempty list has both
  endpoints, and its length matches the number of reachable nodes.
- The first node has no previous node; the last node has no next node.
- For neighboring nodes, the forward and backward links agree with each other.
- Following links from an endpoint reaches the other endpoint without visiting
  a node twice. Each reachable node is live and belongs to the list.

These are not an implementation algorithm. They are facts you can use to
reason about the results of operations. During a mutation, some facts may be
temporarily disturbed, but the code must remain memory-safe and restore the
required invariants before exposing the list again. Panics and early returns
also matter: an operation must not leave the list in an unsafe state if it
exits unexpectedly.

## Operations, without implementation details

`push_front` and `push_back` add an element at an endpoint. `pop_front` and
`pop_back` remove an endpoint and return its value if one exists. `front` and
`back` inspect endpoints; their `_mut` counterparts allow mutation of the
value through an exclusive borrow. `len` reports the number of elements and
`iter` visits values in order. The exercise focuses on removal by index.

When a node is removed, ask separately about the returned value, the remaining
sequence, the endpoint/count information, and what happens to the node's
allocation. Correct values alone do not establish that pointer links or memory
ownership are correct.

## Try it on paper

Draw the empty, one-node, and three-node shapes. Label both directions of every
link and the list's endpoints. For each shape, explain how you know the count
is correct. Then choose an operation from the supplied API and predict the
observable sequence afterward; do not write Rust yet.

## Checkpoint

- What makes a doubly linked list different from a singly linked list?
- If a forward link and the corresponding backward link disagree, why might a
  forward-only view fail to reveal the problem?

**Done when:** you can draw the basic shapes and explain the purpose of the
invariants. Ask for another diagram if the pointers are still mysterious.
