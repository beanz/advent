package main

import (
	_ "embed"
	"fmt"

	. "github.com/beanz/advent/lib-go"
)

//go:embed input.txt
var input []byte

func Parts(in []byte, args ...int) (int, string) {
	m := make(map[int][]int, 5120)
	for i := 0; i < len(in); i++ {
		var f int
		i, f = ChompUInt[int](in, i)
		for in[i] != '\n' {
			var n int
			i, n = ChompUInt[int](in, i+1)
			m[f] = append(m[f], n)
			m[n] = append(m[n], f)
		}
	}
	c := make([]int, 0, 4)
	d := [4]map[int]int{{}, {}, {}, {}}
	for f, n := range m {
		if len(n) == 2 {
			i := len(c)
			c = append(c, f)
			todo := [][2]int{{f, 0}}
			for len(todo) > 0 {
				cur := todo[0]
				todo = todo[1:]
				if _, ok := d[i][cur[0]]; ok {
					continue
				}
				d[i][cur[0]] = cur[1]
				for _, n := range m[cur[0]] {
					todo = append(todo, [2]int{n, cur[1] + 1})
				}
			}
		}
	}
	var p1 int
	for p := range m {
		if d[0][p] == d[1][p] && d[0][p] == d[2][p] && d[0][p] == d[3][p] {
			p1 = p
			break
		}
	}
	cx := [4]int{}
	cy := [4]int{}
CORNER:
	for i := range c {
		for ox := range 101 {
			for oy := range 101 {
				if Abs(ox-47)+Abs(oy-30) != d[i][1] {
					continue
				}
				if Abs(ox-29)+Abs(oy-59) != d[i][2] {
					continue
				}
				if Abs(ox-56)+Abs(oy-35) != d[i][3] {
					continue
				}
				cx[i] = ox
				cy[i] = oy
				continue CORNER
			}
		}
	}
	for x := range 101 {
		for y := range 101 {
			valid := true
			for i := range c {
				dc := Abs(x-cx[i]) + Abs(y-cy[i])
				if dc != d[i][2026] {
					valid = false
					break
				}
			}
			if valid {
				return p1, fmt.Sprintf("%d,%d", x, y)
			}
		}
	}

	return p1, "0,0"
}

func main() {
	p1, p2 := Parts(InputBytes(input))
	if !benchmark {
		fmt.Printf("Part 1: %v\n", p1)
		fmt.Printf("Part 2: %v\n", p2)
	}
}

var benchmark = false
