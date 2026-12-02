package main

import (
	_ "embed"
	"fmt"

	. "github.com/beanz/advent/lib-go"
)

//go:embed input.txt
var input []byte

const w = "roygbv"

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
	prog2 := make([]byte, len(in))
	i := 0
	j := 0
	for {
		if len(c) == 0 {
			break
		}
		if cc := c[w[j]]; cc != 0 {
			for k := 0; k < cc; k++ {
				prog2[i] = w[j]
				i++
			}
			delete(c, w[j])
			continue
		}
		j--
		if j < 0 {
			j = 5
		}
	}
	return move(in), move(prog2)
}

func main() {
	p1, p2 := Parts(InputBytes(input))
	if !benchmark {
		fmt.Printf("Part 1: %v\n", p1)
		fmt.Printf("Part 2: %v\n", p2)
	}
}

var benchmark = false
