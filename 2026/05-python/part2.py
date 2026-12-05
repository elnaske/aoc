import sys
import itertools

DIGITS = [str(i) for i in range(10)]


# We can model the set of all sequences of operations as a decision tree and
# traverse it using a top-down dynamic programming approach, where we memoize
# the resulting values of each operation. If we get a value that we've
# encountered before, we break from that path, since we can't find any new
# values if we keep traversing it.
def try_all_combinations(ops: list[str]) -> int:
    def dfs(inp: int, op: str, seen: set[int]):
        res = run(op, inp)
        if res <= 9999 and res not in seen:
            seen.add(res)
            for nxt in ops:
                dfs(res, nxt, seen)

    seen = set()

    for op in ops:
        dfs(0, op, seen)

    return sum(seen)


def run(op: str, inp: int):
    op = op[1:-1]  # strip brackets

    if op in DIGITS:
        return inp * 10 + int(op)
    elif op[0] == "*":
        return inp * int(op[1:])
    elif op[0] == "/":
        return inp // int(op[1:])
    elif "->" in op:
        a, b = op.split("->")
        return int(str(inp).replace(a, b))
    elif op == "oct":
        # oct() returns a str with the octal prefix (0o..)
        return int(oct(inp)[2:])
    elif op == "bksp":
        return inp // 10
    else:
        raise ValueError("Unknown Instruction")


if __name__ == "__main__":
    # Stupid recursion-phobic CPython devs >:(
    # Let me cook !!!!!
    sys.setrecursionlimit(10000)

    line = sys.stdin.readline().rstrip()
    op_list = line.split()

    res = try_all_combinations(op_list)

    print(res)
