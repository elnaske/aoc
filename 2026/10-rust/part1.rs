use std::{
    cmp::Reverse,
    collections::{BinaryHeap, HashSet},
    ops::Deref,
};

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
struct Node {
    pos: Pos,
    dist: i32,
}
impl Node {
    pub fn new(row: i32, col: i32, dist: i32) -> Self {
        Node {
            pos: Pos { row, col },
            dist,
        }
    }
}
impl Ord for Node {
    fn cmp(&self, other: &Self) -> std::cmp::Ordering {
        self.dist.cmp(&other.dist)
    }
}

fn dijkstra(region: &Region, start: Pos) -> Option<usize> {
    let mut heap = BinaryHeap::new();
    let mut visited = HashSet::new();

    heap.push(Reverse(Node {
        pos: start,
        dist: 0,
    }));

    while let Some(Reverse(curr)) = heap.pop() {
        let Node { pos, dist } = curr;
        let Pos { row, col } = pos;

        if visited.contains(&pos) || region[row as usize][col as usize] == '#' {
            continue;
        }

        if region[row as usize][col as usize] == 'S' {
            return Some(dist as usize);
        }

        visited.insert(pos);

        for (dr, dc) in [(1, 0), (0, 1), (-1, 0), (0, -1)] {
            heap.push(Reverse(Node::new(row + dr, col + dc, dist + 1)));
        }
    }

    None
}

fn main() {
    let input = std::fs::read_to_string("input.txt").unwrap();

    let regions: Vec<Region> = input.trim().split("\n\n").map(|s| Region::new(s)).collect();

    let mut prod = 1;
    for region in regions {
        let mut cum_dist = 0;
        for row in 0..region.rows {
            for col in 0..region.cols {
                if region[row][col] == '@' {
                    cum_dist += dijkstra(
                        &region,
                        Pos {
                            row: row as i32,
                            col: col as i32,
                        },
                    )
                    .expect("you made a mistake");
                }
            }
        }
        prod *= cum_dist;
    }

    println!("{}", prod);
}
