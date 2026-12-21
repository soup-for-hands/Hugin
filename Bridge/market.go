package main

import (
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"math"
	"net/http"
	"sort"
	"strconv"
	"strings"
	"sync"
	"time"
)

type Market struct {
	Region, Rules, Side, Status string
	Fee                         int
	Reserve                     int64
}

func (m Market) match() bool {
	return m.Region == "EU" && m.Rules == "PvP" && m.Side == "Horde" && m.Status == "Match" && m.Fee >= 0 && m.Fee <= 30 && m.Reserve >= 0
}

type houses struct {
	Region string
	Sets   []struct {
		Set, Ruleset string
		Empty        bool
		Houses       map[string]int
	}
}
type metadata struct {
	Region, Set, Label, Faction string
	House                       int
	Ts                          int64
	Fields                      []string
}

func (m metadata) valid() bool {
	return m.Region == "eu" && m.Set == "A" && m.Label == "PvP" && m.Faction == "horde" && m.House == 113 && m.Ts > 0
}

type prices struct {
	metadata
	TSM  int64 `json:"tsm_ts"`
	Rows [][]any
}
type history struct {
	metadata
	Days  []int64
	Items map[string][][]float64
}
type itemQuote struct {
	ID, Low, Reference, Gain, Qty, Auctions, Days int
	Daily, Rate                                   float64
	Name                                          string
}
type board struct {
	Stamp, Demand int64
	Seen          int
	Picks         []itemQuote
	byID          map[int]itemQuote
}

func column(fields []string, name string) int {
	for i, k := range fields {
		if k == name {
			return i
		}
	}
	return -1
}
func calc(h houses, p prices, d history, fee int, now int64) (board, error) {
	var b board
	mapped := false
	for _, s := range h.Sets {
		if s.Ruleset == "pvp" && !s.Empty && s.Set == "A" && s.Houses["horde"] == 113 {
			mapped = true
		}
	}
	if h.Region != "eu" || !mapped || !p.valid() || !d.valid() || math.Abs(float64(p.Ts-d.Ts)) > 7200 || fee < 0 || fee > 30 {
		return b, errors.New("Marknad eller tid stämmer inte. Jämförelsen pausad.")
	}
	if now-p.Ts > 7200 || p.Ts > now+300 || p.TSM > now+300 || now-p.TSM > 72*3600 {
		return b, errors.New("Pris- eller efterfrågedata är för gammal. Inga förslag visas.")
	}
	col := map[string]int{}
	for _, s := range strings.Fields("id name bkey sfx cls minp mkt qty n sold_per_day sale_rate avg_sale") {
		col[s] = column(p.Fields, s)
		if col[s] < 0 {
			return b, errors.New("Prisformatet har ändrats.")
		}
	}
	mc := column(d.Fields, "mkt")
	if mc < 0 || len(d.Days) < 5 {
		return b, errors.New("Historik saknas.")
	}
	b.Stamp = p.Ts
	b.Demand = p.TSM
	b.Seen = len(p.Rows)
	b.byID = make(map[int]itemQuote)
	variants := map[int]bool{}
	for _, r := range p.Rows {
		if len(r) != len(p.Fields) {
			continue
		}
		num := func(k string) float64 {
			x, _ := r[col[k]].(float64)
			if x < 0 || x > 1e12 {
				return 0
			}
			return x
		}
		id := int(num("id"))
		name, _ := r[col["name"]].(string)
		if id <= 0 || name == "" {
			continue
		}
		if r[col["bkey"]] != "" || r[col["sfx"]] != "" {
			variants[id] = true
			continue
		}
		a := itemQuote{ID: id, Name: name, Low: int(num("minp")), Qty: int(num("qty")), Auctions: int(num("n")), Daily: num("sold_per_day"), Rate: num("sale_rate")}
		if a.Low <= 0 || a.Qty < 1 || a.Auctions < 1 {
			continue
		}
		if _, ok := b.byID[id]; ok {
			variants[id] = true
		}
		b.byID[id] = a
		cls, ok := r[col["cls"]].(float64)
		if !ok || cls != 0 && cls != 7 || a.Auctions < 5 || a.Daily < 5 || a.Rate < 0.15 || a.Rate > 1 {
			continue
		}
		var days []int
		hist := d.Items[strconv.Itoa(id)]
		if len(hist) != len(d.Days) {
			continue
		}
		midnight := p.Ts / 86400 * 86400
		seen := map[int64]bool{}
		for i, t := range d.Days {
			if t < midnight && t >= midnight-7*86400 && !seen[t] && len(hist[i]) > mc && hist[i][mc] > 0 && hist[i][mc] < 1e12 {
				days = append(days, int(hist[i][mc]))
				seen[t] = true
			}
		}
		if len(days) < 4 {
			continue
		}
		sort.Ints(days)
		a.Days = len(days)
		// The regional sale estimate can only lower the resale ceiling.
		a.Reference = min(days[(len(days)-1)/2], int(num("mkt")), int(num("avg_sale")))
		if a.Reference <= 0 {
			continue
		}
		a.Gain = a.Reference*(100-fee)/100 - a.Low
		b.byID[id] = a
	}
	for id, a := range b.byID {
		if variants[id] {
			delete(b.byID, id)
			continue
		}
		if a.Gain >= 100 && a.Gain*100 >= a.Low*12 {
			b.Picks = append(b.Picks, a)
		}
	}
	sort.Slice(b.Picks, func(i, j int) bool {
		score := func(a itemQuote) float64 { return float64(a.Gain) * math.Sqrt(min(50., a.Daily)) * a.Rate }
		x, y := score(b.Picks[i]), score(b.Picks[j])
		if x == y {
			return b.Picks[i].ID < b.Picks[j].ID
		}
		return x > y
	})
	if len(b.byID) == 0 {
		return board{}, errors.New("Inga jämförbara prisrader.")
	}
	return b, nil
}

var public = &http.Client{Timeout: 45 * time.Second, CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }}

func readHouse(path string, out any) error {
	req, _ := http.NewRequest("GET", "https://umbralmarket.com/api/forever/v1/"+path, nil)
	req.Header.Set("User-Agent", "FORGE-Bridge/0.2.0 (WoW Forever private desktop)")
	resp, err := public.Do(req)
	if err != nil {
		return errors.New("Kunde inte nå Umbral Market.")
	}
	defer resp.Body.Close()
	if resp.StatusCode != 200 {
		return fmt.Errorf("Umbral Market svarade med HTTP %d.", resp.StatusCode)
	}
	if json.NewDecoder(io.LimitReader(resp.Body, 48<<20)).Decode(out) != nil {
		return errors.New("Kunde inte läsa marknadsdata.")
	}
	return nil
}
func loadHouse(fee int) (board, error) {
	var h houses
	var p prices
	var d history
	if err := readHouse("houses?region=eu", &h); err != nil {
		return board{}, err
	}
	if err := readHouse("items?region=eu&set=A&faction=horde", &p); err != nil {
		return board{}, err
	}
	if err := readHouse("history?region=eu&house=113", &d); err != nil {
		return board{}, err
	}
	return calc(h, p, d, fee, time.Now().Unix())
}

type monitor struct {
	sync.Mutex
	tried   time.Time
	work    bool
	fee     int
	problem string
	data    board
}
type panel struct {
	Status         string
	Stamp, Demand  int64
	Count, Matched int
	Rows           []itemQuote
}

func (m *monitor) view(p Packet, q string) panel {
	if !p.Market.match() {
		return panel{Status: "Väntar på bekräftad EU · PvP · Horde från FORGE."}
	}
	m.Lock()
	defer m.Unlock()
	if !m.work && time.Since(m.tried) >= time.Hour {
		m.tried = time.Now()
		m.work = true
		m.fee = p.Market.Fee
		go func() {
			b, err := loadHouse(p.Market.Fee)
			m.Lock()
			defer m.Unlock()
			m.data = b
			m.work = false
			m.problem = ""
			if err != nil {
				m.problem = err.Error() + " Nytt försök inom en timme."
			}
		}()
	}
	if m.work {
		return panel{Status: "Hämtar priser, historik och regional försäljning…"}
	}
	if m.problem != "" {
		return panel{Status: m.problem}
	}
	if m.fee != p.Market.Fee || time.Now().Unix()-m.data.Stamp > 7200 || time.Now().Unix()-m.data.Demand > 72*3600 {
		return panel{Status: "Väntar på en uppdaterad jämförelse."}
	}
	b := &m.data
	v := panel{Stamp: b.Stamp, Demand: b.Demand, Count: b.Seen}
	q = strings.TrimSpace(strings.ToLower(q))
	if q == "" {
		for _, a := range b.Picks {
			if int64(a.Low) <= p.Money-p.Market.Reserve {
				v.Rows = append(v.Rows, a)
			}
		}
	} else {
		for _, a := range b.byID {
			if strings.Contains(strings.ToLower(a.Name), q) || strconv.Itoa(a.ID) == q {
				v.Rows = append(v.Rows, a)
			}
		}
		sort.Slice(v.Rows, func(i, j int) bool {
			a, c := v.Rows[i], v.Rows[j]
			if len(a.Name) == len(c.Name) {
				return a.ID < c.ID
			}
			return len(a.Name) < len(c.Name)
		})
	}
	v.Matched = len(v.Rows)
	v.Rows = v.Rows[:min(8, len(v.Rows))]
	return v
}
