// FORGE local log viewer. Optional public market data. No writes to the game.
package main

import (
	"bytes"
	"crypto/rand"
	_ "embed"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"net"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"runtime"
	"strconv"
	"strings"
	"sync/atomic"
	"time"
)

//go:embed index.html
var html []byte

type Item struct {
	ID, Count, Slot int
	Name            string
}
type Skill struct {
	Name      string
	Rank, Cap int
}
type Character struct {
	Market                  Market
	Name, Class, Zone       string
	Level, XP, MaxXP, Money int64
	Gear, Bags              []Item
	Skills                  []Skill
}
type Packet struct {
	Character
	Stamp  int64
	Seq    int
	Status string
}
type Reader struct {
	offset           int64
	suffix, partial  []byte
	stamp            int64
	seq, next, total int
	data             []byte
	current          Packet
}

var record = regexp.MustCompile(`(?:^|\s|\])FORGE2 ([0-9]{10}) ([0-9]{1,9}) ([0-9]{1,3})/([0-9]{1,3}) ([a-f0-9]{2,720})\s*$`)

func (r *Reader) line(b []byte) {
	if !bytes.Contains(b, []byte("FORGE2 ")) {
		return
	}
	m := record.FindSubmatch(b)
	if m == nil {
		return
	}
	stamp, _ := strconv.ParseInt(string(m[1]), 10, 64)
	seq, _ := strconv.Atoi(string(m[2]))
	part, _ := strconv.Atoi(string(m[3]))
	total, _ := strconv.Atoi(string(m[4]))
	if total > 256 || part < 1 || part > total || stamp > time.Now().Unix()+60 {
		return
	}
	if part == 1 {
		r.stamp = stamp
		r.seq = seq
		r.total = total
		r.next = 1
		r.data = nil
	}
	if r.stamp != stamp || r.seq != seq || r.total != total || part != r.next {
		return
	}
	chunk, e := hex.DecodeString(string(m[5]))
	if e != nil {
		return
	}
	r.data = append(r.data, chunk...)
	r.next++
	if part != total {
		return
	}
	var c Character
	if json.Unmarshal(r.data, &c) != nil || c.Name == "" || c.Level <= 0 || c.Money < 0 {
		return
	}
	r.current = Packet{c, stamp, seq, "Received"}
}
func (r *Reader) poll(path string) Packet {
	f, err := os.Open(path)
	if err != nil {
		return Packet{Status: "Cannot open General.log"}
	}
	defer f.Close()
	st, err := f.Stat()
	if err != nil {
		return Packet{Status: "Waiting for log"}
	}
	anchor := make([]byte, len(r.suffix))
	f.ReadAt(anchor, r.offset-int64(len(anchor)))
	if st.Size() < r.offset || !bytes.Equal(r.suffix, anchor) {
		*r = Reader{}
	}
	if r.offset == 0 && st.Size() > 8<<20 {
		r.offset = st.Size() - (8 << 20)
	}
	f.Seek(r.offset, io.SeekStart)
	buf, err := io.ReadAll(io.LimitReader(f, 8<<20))
	if err != nil {
		return Packet{Status: "Read failed"}
	}
	if len(buf) > 0 {
		if nul := bytes.IndexByte(buf, 0); nul >= 0 {
			buf = bytes.TrimRight(buf, "\x00")
		}
		r.offset += int64(len(buf))
		r.suffix = append(r.suffix, buf...)
		if len(r.suffix) > 128 {
			r.suffix = bytes.Clone(r.suffix[len(r.suffix)-128:])
		}
		rest := append(r.partial, buf...)
		for {
			end := bytes.IndexByte(rest, '\n')
			if end < 0 {
				break
			}
			r.line(rest[:end])
			rest = rest[end+1:]
		}
		if len(rest) > 8192 {
			rest = nil
		}
		r.partial = bytes.Clone(rest)
	}
	if r.current.Stamp == 0 {
		return Packet{Status: "Waiting for FORGE"}
	}
	return r.current
}
func locate() string {
	if len(os.Args) > 1 {
		return os.Args[1]
	}
	exe, _ := os.Executable()
	for _, base := range []string{filepath.Dir(exe), `C:\Program Files (x86)\World of Warcraft\_forever_`, `C:\Games\World of Warcraft\_forever_`, `D:\World of Warcraft\_forever_`, `D:\Games\World of Warcraft\_forever_`} {
		p := filepath.Join(base, "Logs", "General.log")
		if _, err := os.Stat(p); err == nil {
			return p
		}
	}
	fmt.Println("Drag the Forever Logs/General.log file here and press Enter.")
	var path string
	for {
		var b [1]byte
		if _, e := os.Stdin.Read(b[:]); e != nil || b[0] == '\n' {
			break
		}
		path += string(b[:])
	}
	return strings.Trim(strings.TrimSpace(path), "\"")
}
func main() {
	fmt.Println("FORGE   /   LOCAL BRIDGE     0.2.0")
	path := locate()
	if !strings.EqualFold(filepath.Base(path), "General.log") {
		fmt.Println("Drop General.log onto FORGE-Bridge.exe.")
		time.Sleep(6 * time.Second)
		return
	}
	ln, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		panic(err)
	}
	key := make([]byte, 24)
	if _, err = rand.Read(key); err != nil {
		panic(err)
	}
	base := "/" + hex.EncodeToString(key) + "/"
	url := "http://" + ln.Addr().String() + base
	fmt.Println(path, "\n", url, "\nClose this console to stop the bridge.")
	var state atomic.Value
	var reader Reader
	var ah monitor
	state.Store(reader.poll(path))
	go func() {
		for range time.Tick(time.Second) {
			state.Store(reader.poll(path))
		}
	}()
	server := http.Server{ReadHeaderTimeout: 4 * time.Second, IdleTimeout: 15 * time.Second, Handler: http.HandlerFunc(func(w http.ResponseWriter, req *http.Request) {
		if req.Host != ln.Addr().String() || req.Method != "GET" {
			http.NotFound(w, req)
			return
		}
		w.Header().Set("Cache-Control", "no-store")
		w.Header().Set("Referrer-Policy", "no-referrer")
		w.Header().Set("Content-Security-Policy", "default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'")
		switch req.URL.Path {
		case base:
			w.Header().Set("Content-Type", "text/html; charset=utf-8")
			w.Write(html)
		case base + "market":
			if req.Header.Get("X-Forge-Panel") != "1" {
				http.NotFound(w, req)
				return
			}
			w.Header().Set("Content-Type", "application/json")
			json.NewEncoder(w).Encode(ah.view(state.Load().(Packet), req.URL.Query().Get("q")))
		case base + "state":
			w.Header().Set("Content-Type", "application/json")
			json.NewEncoder(w).Encode(state.Load())
		default:
			http.NotFound(w, req)
		}
	})}
	if runtime.GOOS == "windows" {
		_ = exec.Command("rundll32.exe", "url.dll,FileProtocolHandler", url).Start()
	}
	if err := server.Serve(ln); err != nil {
		panic(err)
	}
}
