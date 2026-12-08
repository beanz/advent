package main

import (
	_ "embed"
	"fmt"
	"math"

	. "github.com/beanz/advent/lib-go"
)

//go:embed input.txt
var input []byte

func Parts(in []byte, args ...int) (string, string) {
	i := 0
	for in[i] == '\n' || in[i] == ' ' || in[i] >= ':' {
		i++
	}
	seed := in[6 : 6+i-23]
	var start, l int
	i, start = ChompUInt[int](in, i)
	for in[i] == '\n' || in[i] == ' ' || in[i] >= ':' {
		i++
	}
	_, l = ChompUInt[int](in, i)

	// LG(string(seed), start, l)
	at := func(o int) byte {
		l := len(seed)
		for o >= l {
			i := int((math.Sqrt(8*(float64(o)-float64(l))+1) - 1) / 2)
			bo := l + (i*(i+1))/2
			o = 2*i - (o - bo)
		}
		return seed[o]
	}
	p1 := make([]byte, l)
	p2 := make([]byte, l)
	for i := range l {
		p1[i] = at(start - 1 + i)
		p2[i] = at(100000000000000 + start - 1 + i)
	}
	return string(p1), string(p2)
}

func main() {
	p1, p2 := Parts(InputBytes(input))
	if !benchmark {
		fmt.Printf("Part 1: %v\n", p1)
		fmt.Printf("Part 2: %v\n", p2)
	}
}

var benchmark = false
