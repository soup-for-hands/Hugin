package main

import (
	"encoding/json"
	"os"
	"path/filepath"
	"testing"
	"time"
)

func TestHouse(t *testing.T) {
	var h houses
	json.Unmarshal([]byte(`{"region":"eu","sets":[{"set":"A","ruleset":"pvp","houses":{"horde":113}}]}`), &h)
	now := time.Now().Unix()
	m := metadata{"eu", "A", "PvP", "horde", 113, now, []string{"id", "name", "bkey", "sfx", "cls", "minp", "mkt", "qty", "n", "sold_per_day", "sale_rate", "avg_sale"}}
	p := prices{m, now, [][]any{{2770., "Ore", "", "", 7., 1000., 2000., 20., 10., 25., 0.4, 1800.}}}
	d := history{m, []int64{}, map[string][][]float64{}}
	d.Fields = []string{"mkt"}
	for i := 7; i >= 0; i-- {
		d.Days = append(d.Days, now/86400*86400-int64(i*86400))
		d.Items["2770"] = append(d.Items["2770"], []float64{1600})
	}
	b, e := calc(h, p, d, 5, now)
	if e != nil || len(b.Picks) != 1 || b.Picks[0].Gain != 520 || b.Picks[0].Days != 7 {
		t.Fatal(b, e)
	}
	if _, e = calc(h, p, d, 5, now+7300); e == nil {
		t.Fatal("stale")
	}
	d.House = 114
	if _, e = calc(h, p, d, 5, now); e == nil {
		t.Fatal("wrong house")
	}
	d.House = 113
	p.Rows[0][9] = nil
	if b2, e := calc(h, p, d, 5, now); e != nil || len(b2.Picks) > 0 {
		t.Fatal("missing regional activity")
	}
	p.Rows[0][2] = "variant"
	if _, e = calc(h, p, d, 5, now); e == nil {
		t.Fatal("variant")
	}
	var mon monitor
	if mon.view(Packet{}, "").Status == "" || mon.work {
		t.Fatal("unknown market should never contact service")
	}
	mon.tried = time.Now()
	mon.fee = 5
	mon.data = b
	pt := Packet{Character: Character{Money: 10999, Market: Market{"EU", "PvP", "Horde", "Match", 5, 10000}}}
	if mon.view(pt, "").Matched != 0 || mon.view(pt, "ore").Matched != 1 {
		t.Fatal("reserve")
	}
	pt.Money++
	if mon.view(pt, "").Matched != 1 {
		t.Fatal("available gold")
	}
	pt.Market.Side = "Alliance"
	if mon.view(pt, "").Matched != 0 {
		t.Fatal("wrong faction")
	}
}
func TestRecordedHouse(t *testing.T) {
	root := os.Getenv("FORGE_SAMPLE_DIR")
	if root == "" {
		t.Skip("No private sample")
	}
	var h houses
	var p prices
	var d history
	for k, v := range map[string]any{"houses22": &h, "items22": &p, "history22": &d} {
		data, e := os.ReadFile(filepath.Join(root, k))
		if e != nil {
			t.Fatal(e)
		}
		if e = json.Unmarshal(data, v); e != nil {
			t.Fatal(e)
		}
	}
	b, e := calc(h, p, d, 5, p.Ts)
	if e != nil || len(b.byID) == 0 {
		t.Fatal(e)
	}
	t.Log(b.Seen, "rows", len(b.byID), "comparable", len(b.Picks), "leads")
}
