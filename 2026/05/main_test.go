package main

import (
	_ "embed"
	"fmt"
	"testing"

	"github.com/beanz/advent/lib-go/tester"
	"github.com/stretchr/testify/assert"
)

//go:embed input.txt
var safeinput []byte

func TestParts(t *testing.T) {
	tester.RunWithArgs(t, Parts)
}

func BenchmarkMain(b *testing.B) {
	benchmark = true
	for i := 0; i < b.N; i++ {
		b.StopTimer()
		copy(input, safeinput)
		b.StartTimer()
		main()
	}
}

func TestOps(t *testing.T) {
	tests := []struct {
		b    button
		a, n int
	}{
		{button{op: opAppend, a: 3}, 0, 3},
		{button{op: opAppend, a: 3}, 3, 33},
		{button{op: opMul, a: 7}, 0, 0},
		{button{op: opMul, a: 7}, 123, 861},
		{button{op: opDiv, mul: divMagic[7]}, 118, 16},
		{button{op: opDiv, mul: divMagic[7]}, 16, 2},
		{button{op: opReplace, a: 1, b: 8}, 101, 808},
		{button{op: opReplace, a: 0, b: 8}, 0, 8},
		{button{op: opOct}, 123, 173},
		{button{op: opOct}, 173, 255},
		{button{op: opBksp}, 3, 0},
		{button{op: opBksp}, 26, 2},
	}
	for _, tc := range tests {
		t.Run(fmt.Sprintf("%v", tc), func(t *testing.T) {
			assert.Equal(t, tc.n, tc.b.apply(tc.a))
		})
	}
}
