"""Offline estate boundary checks; does not query Azure."""
import ipaddress
import json
import re
import sys
import uuid

def validate(data):
    subscriptions = data["subscriptions"]
    if set(subscriptions) != {"connectivity", "management", "corp", "online"}:
        raise ValueError("Expected four subscription roles")
    ids = [uuid.UUID(v) for v in subscriptions.values()]
    if len(set(ids)) != len(ids):
        raise ValueError("Subscription roles must be distinct")
    hub = ipaddress.IPv4Network(data["hub"])
    networks = [hub]
    names = set()
    for spoke in data["spokes"]:
        name = spoke["name"]
        if not re.fullmatch(r"[a-z][a-z0-9-]{0,19}", name) or name in names:
            raise ValueError("Invalid or duplicate spoke name")
        names.add(name)
        network = ipaddress.IPv4Network(spoke["cidr"])
        subnet = ipaddress.IPv4Network(spoke["subnet"])
        if not subnet.subnet_of(network) or subnet.prefixlen > 29:
            raise ValueError("Invalid workload subnet")
        if any(network.overlaps(other) for other in networks):
            raise ValueError("Overlapping network")
        networks.append(network)
    if names != {"corp", "online"}:
        raise ValueError("Expected corp and online spokes")
    return {"subscriptions": len(ids), "networks": len(networks), "valid": True}

if __name__ == "__main__":
    with open(sys.argv[1]) as f:
        print(json.dumps(validate(json.load(f)), indent=2))
