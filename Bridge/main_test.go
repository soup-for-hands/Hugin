package main

import (
	"encoding/hex"
	"fmt"
	"os"
	"path/filepath"
	"testing"
)

func TestMissingPartAndRotation(t *testing.T) {
	path := filepath.Join(t.TempDir(), "General.log")
	write := func(s string) {
		if err := os.WriteFile(path, []byte(s), 0600); err != nil {
			t.Fatal(err)
		}
	}
	row := func(seq, i int, s string) string {
		return fmt.Sprintf("[N][Lua] FORGE2 1700000000 %d %d/2 %s\r\n", seq, i, hex.EncodeToString([]byte(s)))
	}
	var r Reader
	first := row(1, 1, `{"Name":"A",`) + row(1, 2, `"Level":26}`)
	write(first[:len(first)-1])
	if r.poll(path).Stamp != 0 {
		t.Fatal("incomplete")
	}
	write(first)
	if r.poll(path).Level != 26 {
		t.Fatal("expected 26")
	}
	write(first + row(2, 1, `{"Name":"B",`) + row(3, 2, `"Level":27}`))
	if r.poll(path).Name != "A" {
		t.Fatal("missing chunk overwrote data")
	}
	write("Other messages\n")
	if r.poll(path).Stamp != 0 {
		t.Fatal("log truncated")
	}
	write(row(4, 1, `{"Name":"C",`) + row(4, 2, `"Level":28}`))
	if r.poll(path).Name != "C" {
		t.Fatal("after rotation")
	}
}
