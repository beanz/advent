package main

import (
	"bytes"
	_ "embed"
	"fmt"

	. "github.com/beanz/advent/lib-go"
)

//go:embed input.txt
var input []byte

func Parts(in []byte, args ...int) (p1 int, p2 int) {
	w := bytes.IndexByte(in, '\n')
	h := len(in) / (w + 1)

	at := func(x, y int) byte {
		return in[y*(w+1)+x]
	}

	type point struct{ x, y int }
	trees := make([]point, 0, 2048)

	for y := range h {
		for x := range w {
			if at(x, y) == '#' {
				trees = append(trees, point{x, y})
			}
		}
	}

	for i := 0; i < len(trees); i++ {
		a := trees[i]
		for j := i + 1; j < len(trees); j++ {
			b := trees[j]

			dx := b.x - a.x
			dy := b.y - a.y

			if dx <= 0 { // Due to ordering we just need to check
				continue
			}

			x4, y4 := a.x-dy, a.y+dx
			x3, y3 := b.x-dy, b.y+dx

			if x4 < 0 || y3 >= h {
				continue
			}

			if at(x4, y4) == '#' && at(x3, y3) == '#' {
				if dy == 0 {
					p1++
				}
				p2++
			}
		}
	}

	return
}

func main() {
	p1, p2 := Parts(InputBytes(input))
	if !benchmark {
		fmt.Printf("Part 1: %v\n", p1)
		fmt.Printf("Part 2: %v\n", p2)
	}
}

var benchmark = false
