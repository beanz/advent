package main

import (
	_ "embed"
	"fmt"

	. "github.com/beanz/advent/lib-go"
)

//go:embed input.txt
var input []byte

func repeats(in []byte) int {
LOOP:
	for l := 1; l <= len(in); l++ {
		for i := 0; i < l; i++ {
			var seen byte
			for j := i; j < len(in); j += l {
				t := in[j]
				if t != '?' {
					if seen != 0 && seen != t {
						continue LOOP
					}
					seen = t
				}
			}
		}
		return l
	}
	return 1
}

func Parts(in []byte, args ...int) (p1 int, p2 int) {
	for i, j := 0, 0; i < len(in); i++ {
		if in[i] == '\n' {
			p1 += repeats(in[j:i])
			j = i + 1
			continue
		}
	}
	n := 0
	for i := range in {
		if in[i] == '\n' {
			continue
		}
		in[n] = in[i]
		n++
	}
	p2 = repeats(in[0:n])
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
