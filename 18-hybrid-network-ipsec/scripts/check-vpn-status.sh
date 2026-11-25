#!/bin/bash
if sudo ipsec status | grep -q "ESTABLISHED"; then
    echo "vpn_ipsec_tunnel_up{tunnel=\"cloud-to-office\"} 1" > /var/lib/node_exporter/vpn.prom
else
    echo "vpn_ipsec_tunnel_up{tunnel=\"cloud-to-office\"} 0" > /var/lib/node_exporter/vpn.prom
fi
