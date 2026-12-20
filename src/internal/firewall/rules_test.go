package firewall

import (
	"gitlab.com/parrotsec/packages/anonsurf/internal/tor"
	"strings"
	"testing"
)

func TestUFWBackupIsNotMutatedAndRoutingDoesNotClaimCoexistence(t *testing.T) {
	backup := []byte("*filter\n:INPUT DROP [7:12]\n:FORWARD DROP [0:0]\n:OUTPUT ACCEPT [0:0]\n:ufw-user-input - [0:0]\n-A INPUT -j ufw-user-input\n-A ufw-user-input -p tcp --dport 22 -j ACCEPT\nCOMMIT\n")
	original := string(backup)
	got := (Manager{}).renderRules(tor.RoutingConfig{DNSPort: "53", TransPort: "9040", VirtualAddrNetwork: "10.192.0.0/10"}, backup)
	for _, want := range []string{":INPUT DROP", ":ufw-user-input -", "-A FORWARD -j DROP", "--dport 53 -j REDIRECT --to-ports 53", "-A OUTPUT -j REJECT"} {
		if !strings.Contains(got, want) {
			t.Errorf("missing routing invariant %q", want)
		}
	}
	if strings.Contains(got, "-j ufw-user-input") || strings.Contains(got, "--dport 22") {
		t.Fatal("unexpected UFW coexistence: update the documented contract before changing firewall composition")
	}
	if string(backup) != original {
		t.Fatal("the restoration snapshot was changed")
	}
	restored := string(ensureManagedIPTablesTables(backup))
	if !strings.Contains(restored, "-A INPUT -j ufw-user-input") || !strings.Contains(restored, "--dport 22 -j ACCEPT") {
		t.Fatal("restoration discarded user rules")
	}
	if strings.Count(restored, "*nat\n") != 1 {
		t.Fatal("missing or duplicated empty NAT table on restoration")
	}
	if twice := string(ensureManagedIPTablesTables([]byte(restored))); twice != restored {
		t.Fatal("restoration normalization must be idempotent")
	}
}
