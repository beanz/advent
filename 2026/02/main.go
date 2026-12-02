package main

import (
	_ "embed"
	"fmt"

	. "github.com/beanz/advent/lib-go"
)

//go:embed input.txt
var input []byte

const w = "roygbv"

var ws = []byte("rvbgyo")

func move(prog []byte) (p int) {
	for _, ch := range prog {
		p++
		for ; w[p%6] != ch; p++ {
		}
	}
	return
}

func Parts(in []byte, args ...int) (int, int) {
	if in[len(in)-1] == '\n' {
		in = in[:len(in)-1]
	}
	c := map[byte]int{}
	for _, ch := range in {
		c[ch]++
	}
	prog2 := make([]byte, len(c))
	i := 0
	s := 0
	for _, ch := range ws {
		if cc := c[ch]; cc != 0 {
			s += 6 * (cc - 1)
			prog2[i] = ch
			i++
		}
	}
	return move(in), s + move(prog2)
}

func main() {
	p1, p2 := Parts(InputBytes(input))
	if !benchmark {
		fmt.Printf("Part 1: %v\n", p1)
		fmt.Printf("Part 2: %v\n", p2)
	}
}

var benchmark = false
