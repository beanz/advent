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

	for y := 0; y <= h-2; y++ {
		for x := 0; x <= w-2; x++ {
			if at(x, y) != '#' {
				continue
			}

			maxDx := min(w-1-x, h-1-y)

			for dx := 1; dx <= maxDx; dx++ {
				maxDy := min(x, h-1-y-dx)

				for dy := 0; dy <= maxDy; dy++ {
					if at(x+dx, y+dy) == '#' &&
						at(x+dx-dy, y+dy+dx) == '#' &&
						at(x-dy, y+dx) == '#' {
						if dy == 0 {
							p1++
						}
						p2++
					}
				}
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
