#define QUEUE_CAP 1024;
#define U64_MAX 18446744073709551615

class Pos {
    U64 dist;
    I32 row;
    I32 col;
    U8 entryDir;
};

// Very simple implementation, a flat array that we scan linearly
class PriorityQueue {
    Pos elems[QUEUE_CAP];
    U64 len;
};

PriorityQueue qNew() {
    PriorityQueue q;
    q.len = 0;
    return q;
}

Bool qPush(PriorityQueue *q, Pos pos) {
    if (q->len >= QUEUE_CAP) return FALSE;

    q->elems[q->len++] = pos;

    return TRUE;
}

Bool qPop(PriorityQueue *q, Pos *out) {
    if (q->len == 0) return FALSE;

    U64 minIdx = 0;
    U64 minDist = U64_MAX;

    for (U64 i = 0; i < q->len; i++) {
        if (q->elems[i].dist < minDist) {
            minIdx = i;
            minDist = q->elems[i].dist;
        }
    }

    // swapback to pop the result
    Pos res = q->elems[minIdx];
    q->elems[minIdx] = q->elems[--(q->len)];

    *out = res;

    return TRUE;
}
