package main

import (
	"errors"
	"fmt"
	"os"
	"strings"
)

type rc struct {
	r, c int
}

type queue struct {
	buf  []rc
	head int
}

func newQueue() *queue {
	q := queue{buf: []rc{}, head: 0}
	return &q
}
func (q *queue) enq(rc rc) {
	q.buf = append(q.buf, rc)
}
func (q *queue) deq() (rc, error) {
	if q.head == len(q.buf) {
		return rc{0, 0}, errors.New("queue empty")
	}

	elem := q.buf[q.head]
	q.head++
	return elem, nil
}

type Dir int

const (
	Left Dir = iota
	Down
	Up
	Right
)

// NOTE: This is a TERRIBLE and VERY SLOPPY (the human kind) solution.
// I was running low on time and couldn't figure out the condition for
// terminating BFS, so I quickly threw two band-aid solutions together:

// 1. Break out of BFS if no traces have been updated in the last N steps
// 2. Requeue all traces that are still damaged and repeat BFS until the cost
//    no longer increases

// That was enough to give me the correct solution on MY input.
// I have no idea whether this always works.
func main() {
	dat, _ := os.ReadFile("input.txt")
	text := strings.TrimRight(string(dat), "\n")
	lines := strings.Split(text, "\n")
	board := [][]byte{}

	numR := len(lines)
	numC := len(lines[0])

	// Add a border around the board so we don't have to check for OOB accesses
	border := strings.Repeat("#", len(lines)+2)
	board = append(board, []byte(border))
	for _, line := range lines {
		board = append(board, fmt.Appendf([]byte{}, "#%s#", line))
	}
	board = append(board, []byte(border))

	conn := map[byte][4]bool{
		//    Left, Down, Up, Right
		'#': {false, false, false, false},
		'.': {false, false, false, false},
		'|': {false, true, true, false},
		'-': {true, false, false, true},
		'F': {false, true, false, true},
		'7': {true, true, false, false},
		'L': {false, false, true, true},
		'J': {true, false, true, false},
	}

	baseCost := map[byte]int{
		'|': 2,
		'-': 3,
		'F': 5,
		'7': 7,
		'L': 11,
		'J': 13,
	}

	prevCost := 0
	for {
		q := newQueue()

		isBlocked := func(c byte, dir Dir) bool {
			return !conn[c][int(dir)] && c != '.' && c != '%'
		}

		// Enqueueing traces that have two other they can't connect to
		// next to them, because then we can infer the right kind
		for r := range numR {
			r++ // skipping border
			for c := range numC {
				c++ // skipping border
				if board[r][c] == '.' {
					up := board[r-1][c]
					down := board[r+1][c]
					left := board[r][c-1]
					right := board[r][c+1]

					numBlocked := 0
					if isBlocked(up, Down) {
						numBlocked++
					}
					if isBlocked(down, Up) {
						numBlocked++
					}
					if isBlocked(left, Right) {
						numBlocked++
					}
					if isBlocked(right, Left) {
						numBlocked++
					}
					if numBlocked == 2 || prevCost > 0 {
						q.enq(rc{r, c})
					}
				}
			}
		}

		// BFS
		// stop if no updates in a while
		tol := 0
		maxTol := numR * numC
		for {
			curr, err := q.deq()
			if err != nil {
				break
			}
			r := curr.r
			c := curr.c
			if board[r][c] != '.' {
				continue
			}
			up := board[r-1][c]
			down := board[r+1][c]
			left := board[r][c-1]
			right := board[r][c+1]

			// Check for blockages
			if isBlocked(left, Right) {
				if isBlocked(up, Down) {
					board[r][c] = 'F'
				} else if isBlocked(down, Up) {
					board[r][c] = 'L'
				} else if isBlocked(right, Left) {
					board[r][c] = '|'
				}
			} else if isBlocked(up, Down) {
				if isBlocked(down, Up) {
					board[r][c] = '-'
				} else if isBlocked(right, Left) {
					board[r][c] = '7'
				}
			} else if isBlocked(right, Left) && isBlocked(down, Up) {
				board[r][c] = 'J'
			}

			canConnect := func(c byte, dir Dir) bool {
				return conn[c][int(dir)]
			}

			// If still not filled, check for connections
			if board[r][c] == '.' {
				if canConnect(left, Right) {
					if canConnect(up, Down) {
						board[r][c] = 'J'
					} else if canConnect(down, Up) {
						board[r][c] = '7'
					} else if canConnect(right, Left) {
						board[r][c] = '-'
					}
				} else if canConnect(up, Down) {
					if canConnect(down, Up) {
						board[r][c] = '|'
					} else if canConnect(right, Left) {
						board[r][c] = 'L'
					}
				} else if canConnect(right, Left) && canConnect(down, Up) {
					board[r][c] = 'F'
				}
			}

			if board[r][c] == '.' {
				tol++
			} else {
				tol = 0
			}

			if tol >= maxTol {
				break
			}

			for _, dirs := range []rc{{-1, 0}, {1, 0}, {0, -1}, {0, 1}} {
				q.enq(rc{r + dirs.r, c + dirs.c})
			}
		}

		// Calculate cost
		cost := 0
		for r := range numR {
			for c := range numC {
				ch := board[r+1][c+1]
				if ch != '.' && ch != '#' {
					cost += (r + 1 + c*1000) * baseCost[ch]
				}
			}
		}

		if cost == prevCost {
			break
		}
		prevCost = cost

	}

	fmt.Println(prevCost)
}
