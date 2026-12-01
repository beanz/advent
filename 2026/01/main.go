package main

import (
	_ "embed"
	"fmt"
	"maps"
	"slices"
	"sort"

	. "github.com/beanz/advent/lib-go"
)

//go:embed input.txt
var input []byte

func Parts(in []byte, args ...int) (int, int) {
	c := make(map[int]int, 2048)
	for i := 0; i < len(in); i++ {
		var n int
		i, n = ChompUInt[int](in, i)
		c[n]++
	}
	n := slices.Collect(maps.Keys(c))
	sort.Slice(n, func(i, j int) bool {
		return c[n[i]] > c[n[j]]
	})
	l := len(n)
	return n[0] * n[1] * n[2], n[l-3] * n[l-2] * n[l-1]
}

func main() {
	p1, p2 := Parts(InputBytes(input))
	if !benchmark {
		fmt.Printf("Part 1: %v\n", p1)
		fmt.Printf("Part 2: %v\n", p2)
	}
}

var benchmark = false
