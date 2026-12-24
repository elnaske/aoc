// In memory of Terry Davis, God's chosen programmer

#include "pq.hc"

// No enums in HolyC, so macros it is
#define N 0;
#define E 1;
#define S 2;
#define W 3;

#define ROOM_CAP 1024

class Room {
    U8 id;
    PtrVec *recursive;
    PtrVec *mundane;
};

U64 parseRooms(U8 *input, Room *roomsOut, U8 *roomSizeOut) {
    U64 numRooms = 0;
    U8 roomSize = 0;

    U8 *name = strtok(input, "\n");
    do {
	Room room;

	// Parse room id
	// "Room "T":"
	//  |||||||
	//  0123456
	room.id = name[6];

	U8 *rec1 = strtok(NULL, "\n");

	roomSize = StrLen(rec1);

	room.recursive = PtrVecNew(roomSize);
	PtrVecPush(room.recursive, rec1);

	for (U64 i = 0; i < roomSize - 1; i++) {
	    U8 *next = strtok(NULL, "\n");
	    PtrVecPush(room.recursive, next);
	}

	room.mundane = PtrVecNew(roomSize);

	for (U64 i = 0; i < roomSize; i++) {
	    U8 *next = strtok(NULL, "\n");
	    PtrVecPush(room.mundane, next);
	}

	roomsOut[numRooms++] = room;

    } while ((name = strtok(NULL, "\n")) != NULL);

    *roomSizeOut = roomSize;

    return numRooms;
}

// We need to store the distances for each pair of doors and each room.
// We also need to keep the distances for the current level while we calculate
// the ones for the next.
// To reuse the same allocations, we can just swap the pointer for the current
// and next level after each level.
class DistArena {
    I64 *dists;
};

DistArena *DistArenaNew(U64 numRooms) {
    DistArena *arena = MAlloc(sizeof(DistArena));
    arena->dists = MAlloc(numRooms * 4 * 4 * sizeof(I64));
    return arena;
}

U0 DistArenaFree(DistArena *arena) {
    Free(arena->dists);
    Free(arena);
}

I64 DistArenaGet(DistArena *arena, U64 roomIdx, U8 src, U8 dst) {
    return arena->dists[roomIdx * 16 + src * 4 + dst]; // TODO: check if this is correct
}

U0 DistArenaSet(DistArena *arena, U64 roomIdx, U8 src, U8 dst, I64 val) {
    arena->dists[roomIdx * 16 + src * 4 + dst] = val;
}

Pos getDoorPos(U8 dir, U8 roomSize) {
    Pos res;
    res.dist = 0;
    switch (dir) {
	case N:
	    res.row = 0;
	    res.col = roomSize / 2;
	    res.entryDir = N;
	    break;
	case E:
	    res.row = roomSize / 2;
	    res.col = roomSize - 1;
	    res.entryDir = E;
	    break;
	case S:
	    res.row = roomSize - 1;
	    res.col = roomSize / 2;
	    res.entryDir = S;
	    break;
	case W:
	    res.row = roomSize / 2;
	    res.col = 0;
	    res.entryDir = W;
	    break;
    }

    return res;
}

I64 dijkstra(PtrVec *layout, IntMap *distIdxs, DistArena *dists, U8 src, U8 dst, U64 numRooms, U8 roomSize) {
    if (src == dst) return 0;

    I64 res = -1;

    Bool *seen = MAlloc(roomSize * roomSize);
    for (U64 i = 0; i < (roomSize * roomSize); i++) {
	seen[i] = FALSE;
    }

    PriorityQueue q = qNew();

    Pos start = getDoorPos(src, roomSize);
    Pos goal = getDoorPos(dst, roomSize);
    // We have to be able to exit the room, not just reach the tile in front of the door
    switch (dst) {
	case N:
	    goal.row--;
	    break;
	case E:
	    goal.col++;
	    break;
	case S:
	    goal.row++;
	    break;
	case W:
	    goal.col--;
	    break;
    }

    qPush(&q, start);

    while (q.len > 0) {
        Pos curr;
        qPop(&q, &curr);

	if (curr.row < 0 || curr.row >= roomSize || curr.col < 0 || curr.col >= roomSize) {
	    if (curr.row == goal.row && curr.col == goal.col) {
		res = curr.dist;
	    }
	    continue;
	}

	if (seen[curr.row * roomSize + curr.col]) continue;
	seen[curr.row * roomSize + curr.col] = TRUE;

	U8 currRoom = PtrVecGet(layout, curr.row)(U8 *)[curr.col];
	U64 currRoomIdx = IntMapGet(distIdxs, currRoom);

        for (U8 nextDir = 0; nextDir < 4; nextDir++) {
	    Pos next;

	    I64 dDist = DistArenaGet(dists, currRoomIdx, curr.entryDir, nextDir);
	    if (dDist < 1) continue;
            next.dist = curr.dist + dDist;

	    switch (nextDir) {
		case N:
		    next.row = curr.row - 1;
		    next.col = curr.col;
		    next.entryDir = S;
		    break;
		case E:
		    next.row = curr.row;
		    next.col = curr.col + 1;
		    next.entryDir = W;
		    break;
		case S:
		    next.row = curr.row + 1;
		    next.col = curr.col;
		    next.entryDir = N;
		    break;
		case W:
		    next.row = curr.row;
		    next.col = curr.col - 1;
		    next.entryDir = E;
		    break;
	    }

            qPush(&q, next);
        }
    }

    // no path found
    Free(seen);
    return res;
}

U0 main() {
    U8 *input = FileRead("input.txt");

    Room rooms[ROOM_CAP];
    U8 roomSize;
    U64 numRooms = parseRooms(input, rooms, &roomSize);

    // distIdxs maps room IDs to indices into the arrays containing the actual distances.
    // Using indices instead of pointers allows us to swap distArena and nextLvlDistArena without having to update the pointers in the map.
    IntMap *distIdxs = IntMapNew(ROOM_CAP);
    DistArena *dists = DistArenaNew(ROOM_CAP);
    DistArena *nextLvlDists = DistArenaNew(ROOM_CAP);

    for (U64 i = 0; i < numRooms; i++) {
	Room room = rooms[i];

	IntMapSet(distIdxs, room.id, i(U0 *));
    }

    // Treating '#' and '.' as additional rooms to make the rest of the code simpler
    U64 hashIdx = numRooms;
    U64 dotIdx = numRooms + 1;

    IntMapSet(distIdxs, '#', hashIdx(U0 *));
    IntMapSet(distIdxs, '.', dotIdx(U0 *));

    // We ony initialize the distances for the mundane level
    // For each level, we calculate the distances for the next level.
    // Since we only read from the previous level this is fine.
    for (U8 i = 0; i < 4; i++) {
	for (U8 j = 0; j < 4; j++) {
	    DistArenaSet(dists, hashIdx, i, j, -1); // impassable
	    DistArenaSet(dists, dotIdx, i, j, 1);
	}
    }

    for (U64 lvl = 0; lvl < 10; lvl++) {

	for (U64 i = 0; i < numRooms; i++) {
	    Room room = rooms[i];
	    U64 roomIdx = IntMapGet(distIdxs, room.id)(U64);

	    for (U8 src = 0; src < 4; src++) {
		for (U8 dst = 0; dst < 4; dst++) {
		    PtrVec *layout;
		    if (lvl == 0)
			layout = room.mundane;
		    else
			layout = room.recursive;

		    I64 dist = dijkstra(layout, distIdxs, dists, src, dst, numRooms, roomSize);

		    DistArenaSet(nextLvlDists, roomIdx, src, dst, dist);
		}
	    }
	}

	// swap dists and nextLvlDists to reuse allocations
	DistArena *tmp = dists;
	dists = nextLvlDists;
	nextLvlDists = tmp;
    }

    printf("%llu\n", DistArenaGet(dists, IntMapGet(distIdxs, 'T')(U64), W, E) - 1);

    // There might be some other data structure that need to be deallocated,
    // but who cares
    Free(dists);
    Free(nextLvlDists);
    Free(distIdxs);
}
