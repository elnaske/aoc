use std::{
    cmp::Reverse,
    collections::{BinaryHeap, HashMap, HashSet, VecDeque},
    ops::Deref,
};

// Hoo boy, this one was a rollercoaster. I got a solution that worked on the example
// pretty quickly, but it still took forever to run on the input.
// I ended up going through trying to make as many optimizations as I could think of (some inspired
// by other solutions I saw, so you may notice some similarities)
// but in the end this still took 10+ minutes to run.
// "Blazingly fast", indeed ;)

#[derive(Debug)]
struct Region {
    inner: Vec<Vec<char>>,
    rows: usize,
    cols: usize,
}
impl Region {
    pub fn new(s: &str) -> Self {
        let inner: Vec<Vec<char>> = s.split('\n').map(|s| s.chars().collect()).collect();
        let rows = inner.len();
        let cols = inner[0].len();
        Region { inner, rows, cols }
    }
}
impl Deref for Region {
    type Target = [Vec<char>];
    fn deref(&self) -> &Self::Target {
        &self.inner
    }
}

#[derive(Debug, Copy, Clone, PartialEq, Eq, PartialOrd, Ord, Hash)]
struct Pos {
    row: i32,
    col: i32,
}

#[derive(Debug, Eq, PartialEq, PartialOrd)]
struct State {
    t: i32,
    dist: i32,
    positions: Vec<Pos>,
}
impl Ord for State {
    fn cmp(&self, other: &Self) -> std::cmp::Ordering {
        let lhs = self.t + self.dist;
        let rhs = other.t + other.dist;
        lhs.cmp(&rhs)
    }
}

fn compute_dists(goals: &[Pos], free: &HashSet<Pos>) -> HashMap<Pos, i32> {
    let mut dists = HashMap::new();

    for g in goals {
        let mut q = VecDeque::new();

        q.push_back((*g, 0));

        while let Some((curr, dist)) = q.pop_front() {
            dists.insert(curr, dist);

            for (dr, dc) in [(1, 0), (0, 1), (-1, 0), (0, -1)] {
                let pos = Pos {
                    row: curr.row + dr,
                    col: curr.col + dc,
                };

                if !dists.contains_key(&pos) && free.contains(&pos) {
                    q.push_back((pos, dist + 1));
                }
            }
        }
    }

    dists
}

fn heuristic(positions: &[Pos], dists: &HashMap<Pos, i32>) -> i32 {
    positions.iter().map(|p| dists[&p]).max().unwrap()
}

fn a_star(_region: &Region, start: Vec<Pos>, goals: Vec<Pos>, free: HashSet<Pos>) -> Option<usize> {
    let mut heap = BinaryHeap::new();
    let mut visited = HashMap::new();

    // Caching the distances for the A* heuristic
    let dists = compute_dists(&goals, &free);

    visited.insert(start.clone(), 0);
    heap.push(Reverse(State {
        t: 0,
        dist: heuristic(&start, &dists),
        positions: start,
    }));

    while let Some(Reverse(curr)) = heap.pop() {
        let State { t, dist, positions } = curr;

        // The furthest distance any robot has from the goal being zero means we're done
        if dist == 0 {
            return Some(t as usize);
        }

        // If we've seen the configuration before at a lower instruction count,
        // we don't need to bother
        if visited[&positions] < t {
            continue;
        }

        for (dr, dc) in [(1, 0), (0, 1), (-1, 0), (0, -1)] {
            // Move the robots if possible
            let next_positions: Vec<Pos> = positions
                .iter()
                .map(|curr| {
                    let neigh = Pos {
                        row: curr.row + dr,
                        col: curr.col + dc,
                    };
                    if free.contains(&neigh) { neigh } else { *curr }
                })
                .collect();

            if visited.get(&next_positions).is_none_or(|&v| v > t + 1) {
                visited.insert(next_positions.clone(), t + 1);

                heap.push(Reverse(State {
                    t: t + 1,
                    dist: heuristic(&next_positions, &dists),
                    positions: next_positions,
                }));
            }
        }
    }

    None
}

fn main() {
    let input = std::fs::read_to_string("input.txt").unwrap();

    let regions: Vec<Region> = input.trim().split("\n\n").map(|s| Region::new(s)).collect();

    let mut prod = 1;
    for region in regions {
        let mut positions = Vec::new();
        let mut goals = Vec::new();
        let mut free = HashSet::new();

        for row in 0..region.rows {
            for col in 0..region.cols {
                let pos = Pos {
                    row: row as i32,
                    col: col as i32,
                };

                if region[row][col] == '@' {
                    positions.push(pos);
                } else if region[row][col] == 'S' {
                    goals.push(pos);
                }

                if region[row][col] != '#' {
                    free.insert(pos);
                }
            }
        }

        let t = a_star(&region, positions, goals, free).expect("you made a mistake");
        println!("{}", t);
        prod *= t;
    }

    println!("{}", prod);
}
