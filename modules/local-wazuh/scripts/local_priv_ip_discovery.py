#!/usr/bin/env python3
"""Print the private IPv4 address of the host running this script as JSON.

The output format is what Terraform's `external` data source expects.
"""

import ipaddress
import json
import socket
import sys

# Reserved documentation address (RFC 5737). It is only used for a route lookup.
PROBE_ADDRESS = ("192.0.2.1", 80)

PRIVATE_NETWORKS = [
    ipaddress.ip_network(cidr)
    for cidr in ("10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16")
]


def get_private_ip() -> str:
    """Return the private IPv4 address the host uses for outbound traffic."""
    # Connecting a UDP socket sends no packets. It just makes the OS pick the
    # source address it would use to reach the destination.
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
        sock.connect(PROBE_ADDRESS)
        ip = sock.getsockname()[0]

    if not any(ipaddress.ip_address(ip) in net for net in PRIVATE_NETWORKS):
        raise RuntimeError(f"outbound address {ip} is not a private IPv4 address")
    return ip


if __name__ == "__main__":
    try:
        print(json.dumps({"ip": get_private_ip()}))
    except (OSError, RuntimeError) as err:
        sys.exit(f"Could not determine private IP: {err}")
