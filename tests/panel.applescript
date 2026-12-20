-- Appended to the real handlers in memory by run.zsh. This harness never
-- calls operate(), opens a panel or sends an Apple event to System Events.
on expect(actual, wanted)
    if actual is not wanted then error "Unexpected panel decision " & actual & " (wanted " & wanted & ")"
end expect

on run
    set {cs, ds} to my buttonLabels()
    my expect(my matchingTitle({"Other", "Connect"}, cs), "Connect")
    my expect(my matchingTitle({"Disconnect"}, cs), "")
    my expect(my matchingTitle({"Connect", "Connect"}, cs), "ambiguous")
    my expect(my matchingTitle({missing value, "Disconnect"}, ds), "Disconnect")
    my expect(my decide("connect", "Connect", "", "vpn.example.org", ""), "connect")
    my expect(my decide("connect", "Connect", "", "vpn.example.org:443", "VPN.example.org:443"), "connect")
    my expect(my decide("connect", "Connect", "", "vpn.example.org", "other.example.org"), "portal-mismatch")
    my expect(my decide("connect", "Connect", "", "", ""), "portal-missing")
    my expect(my decide("disconnect", "", "Disconnect", "", ""), "disconnect")
    my expect(my decide("disconnect", "Connect", "", "", ""), "busy")
    my expect(my decide("connect", "", "Disconnect", "", ""), "busy")
    my expect(my decide("disconnect", "Connect", "Disconnect", "", ""), "busy")
    my expect(my decide("connect", "ambiguous", "", "vpn.example.org", ""), "busy")
    my expect(my decide("connect", "", "", "vpn.example.org", ""), "busy")
    my expect(my decide("toggle", "Connect", "", "vpn.example.org", ""), "busy")
    repeat with v in {"https://vpn.example.org", "name@example.org", "Enter an address", "bad..name", "host:0", "host:99999", "a.-host.example", "bad-.example", "192.0.2.256", "vpn.example.org/path"}
        my expect(my validAddress(v as text), false)
    end repeat
    my expect(my validAddress("192.0.2.21:443"), true)
    my expect(my validAddress("vpn-2.example.org"), true)
    return "27 panel checks passed. Detected " & (count of cs) & " connect labels and " & (count of ds) & " disconnect labels."
end run
