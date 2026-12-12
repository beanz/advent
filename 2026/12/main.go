package main

import (
	"bytes"
	"container/heap"
	_ "embed"
	"fmt"
	"math"

	. "github.com/beanz/advent/lib-go"
)

//go:embed input.txt
var input []byte

const (
	Up = iota
	Down
	Left
	Right
	maxDepth  = 9
	cacheSize = (maxDepth + 1) * 128 * 16
)

type Room struct {
	recur [][]byte
	dist  [16]int
}

type StateKey struct {
	name  byte
	depth int
	start int
	end   int
}

func (k *StateKey) key() int {
	return (((k.depth << 7) + int(k.name)) << 4) | (k.start << 2) | k.end
}

type Solver struct {
	rooms [128]*Room
	w, h  int
	cache [cacheSize]int
}

type Item struct {
	dist  int
	state int
}

type PQ []Item

func (pq PQ) Len() int           { return len(pq) }
func (pq PQ) Less(i, j int) bool { return pq[i].dist < pq[j].dist }
func (pq PQ) Swap(i, j int)      { pq[i], pq[j] = pq[j], pq[i] }
func (pq *PQ) Push(x any)        { *pq = append(*pq, x.(Item)) }
func (pq *PQ) Pop() any {
	old := *pq
	n := len(old)
	item := old[n-1]
	*pq = old[:n-1]
	return item
}

func bfs(grid [][]byte, sx, sy, ex, ey, w, h int) int {
	if sx == ex && sy == ey {
		return 0
	}
	dist := make([]int, w*h)
	for i := range dist {
		dist[i] = -1
	}
	dist[sy*w+sx] = 0

	q := make([]int, 0, w*h)
	q = append(q, sy*w+sx)

	dirs := [4][2]int{{0, -1}, {0, 1}, {-1, 0}, {1, 0}}

	for len(q) > 0 {
		curr := q[0]
		q = q[1:]
		x, y := curr%w, curr/w
		d := dist[curr]

		for _, dir := range dirs {
			nx, ny := x+dir[0], y+dir[1]
			if nx < 0 || nx >= w || ny < 0 || ny >= h || grid[ny][nx] == '#' {
				continue
			}
			nIdx := ny*w + nx
			if dist[nIdx] != -1 {
				continue
			}
			if nx == ex && ny == ey {
				return d + 1
			}
			dist[nIdx] = d + 1
			q = append(q, nIdx)
		}
	}
	return -1
}

var oppSide = [4]struct {
	dx, dy, opp int
}{{0, -1, Down}, {0, 1, Up}, {-1, 0, Right}, {1, 0, Left}}

func (s *Solver) solve(name byte, depth, start, end int) int {
	room := s.rooms[name]
	if depth == 0 {
		return room.dist[(start<<2)+end]
	}

	key := StateKey{name, depth, start, end}
	if ans := s.cache[key.key()]; ans != 0 {
		return ans - 2
	}

	best := [2048]int{}
	for i := range best {
		best[i] = math.MaxInt
	}
	visited := [2048]bool{}
	target := [2048]bool{}

	pq := &PQ{}
	heap.Init(pq)

	// Initialize start states
	sLim := s.w
	if start == Left || start == Right {
		sLim = s.h
	}
	for i := 0; i < sLim; i++ {
		var sx, sy int
		switch start {
		case Up:
			sx, sy = i, 0
		case Down:
			sx, sy = i, s.h-1
		case Left:
			sx, sy = 0, i
		case Right:
			sx, sy = s.w-1, i
		}
		state := (sy*s.w+sx)*4 + start
		best[state] = 0
		heap.Push(pq, Item{dist: 0, state: state})
	}

	// Initialize target states
	eLim := s.w
	if end == Left || end == Right {
		eLim = s.h
	}
	for i := 0; i < eLim; i++ {
		var ex, ey int
		switch end {
		case Up:
			ex, ey = i, 0
		case Down:
			ex, ey = i, s.h-1
		case Left:
			ex, ey = 0, i
		case Right:
			ex, ey = s.w-1, i
		}
		target[(ey*s.w+ex)*4+end] = true
	}

	for pq.Len() > 0 {
		curr := heap.Pop(pq).(Item)
		d, state := curr.dist, curr.state

		if visited[state] {
			continue
		}
		visited[state] = true

		if target[state] {
			s.cache[key.key()] = d + 2
			return d
		}

		side := state & 3
		cell := state >> 2
		x, y := cell%s.w, cell/s.w
		base := cell * 4
		subRoom := room.recur[y][x]

		for newSide := range 4 {
			if newSide == side {
				continue
			}
			nextState := base + newSide
			if visited[nextState] {
				continue
			}
			cost := s.solve(subRoom, depth-1, side, newSide)
			if cost != -1 {
				nd := d + cost
				if nd < best[nextState] {
					best[nextState] = nd
					heap.Push(pq, Item{dist: nd, state: nextState})
				}
			}
		}

		opp := oppSide[side]
		nx, ny := x+opp.dx, y+opp.dy
		if nx >= 0 && nx < s.w && ny >= 0 && ny < s.h {
			nextState := (ny*s.w+nx)*4 + opp.opp
			nd := d + 1
			if !visited[nextState] && nd < best[nextState] {
				best[nextState] = nd
				heap.Push(pq, Item{dist: nd, state: nextState})
			}
		}
	}

	s.cache[key.key()] = -1 + 2
	return -1
}

func Parts(in []byte, args ...int) (int, int) {
	chunks := bytes.Split(in, []byte("\n\n\n"))

	s := &Solver{}

	for _, chunk := range chunks {
		parts := bytes.Split(chunk, []byte("\n\n"))
		header := parts[0]
		name := header[6]

		mr := bytes.Split(parts[1], []byte("\n"))
		mm := bytes.Split(parts[2], []byte("\n"))

		if s.h == 0 {
			s.h = len(mr)
			s.w = len(mr[0])
		}

		r := &Room{recur: mr}
		for i := range r.dist {
			r.dist[i] = -1
		}

		type entrance struct{ x, y, side int }
		var entrances []entrance

		for y := 0; y < s.h; y++ {
			if mm[y][0] == '.' {
				entrances = append(entrances, entrance{0, y, Left})
			}
			if mm[y][s.w-1] == '.' {
				entrances = append(entrances, entrance{s.w - 1, y, Right})
			}
		}
		for x := 0; x < s.w; x++ {
			if mm[0][x] == '.' {
				entrances = append(entrances, entrance{x, 0, Up})
			}
			if mm[s.h-1][x] == '.' {
				entrances = append(entrances, entrance{x, s.h - 1, Down})
			}
		}

		for i := 0; i < len(entrances); i++ {
			for j := i + 1; j < len(entrances); j++ {
				e1, e2 := entrances[i], entrances[j]
				d := bfs(mm, e1.x, e1.y, e2.x, e2.y, s.w, s.h)
				if d != -1 {
					r.dist[e1.side*4+e2.side] = d
					r.dist[e2.side*4+e1.side] = d
				}
			}
		}

		s.rooms[name] = r
	}

	return s.solve('T', 9, Left, Right), 2
}

func main() {
	p1, p2 := Parts(InputBytes(input))
	if !benchmark {
		fmt.Printf("Part 1: %v\n", p1)
		fmt.Printf("Part 2: %v\n", p2)
	}
}

var benchmark = false
