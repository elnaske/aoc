import sys
import itertools

DIGITS = [str(i) for i in range(10)]


def run_all(ops: list[str]) -> int:
    inp = 0
    for op in ops:
        inp = run(op, inp)
    return inp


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


def build_operation_sequences(op_list: list[str], max_len: int) -> list[list[str]]:
    def rec(op_seqs: list[list[str]], prev: list[str], depth: int):
        if depth < max_len:
            for op in op_list:
                op_seqs += [prev + [op]]
                rec(op_seqs, prev + [op], depth + 1)

    op_seqs = []
    rec(op_seqs, [], 0)
    return op_seqs


if __name__ == "__main__":
    line = sys.stdin.readline().rstrip()
    op_list = line.split()

    op_seqs = build_operation_sequences(op_list, 3)

    results = set()
    for ops in op_seqs:
        res = run_all(ops)
        results.add(res)

    print(sum(results))
