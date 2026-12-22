# Connectivity and name resolution

The hub reserves 10.0.0.0/16; corp and online reserve 10.10.0.0/16 and 10.20.0.0/16. The reusable spoke module creates a workload subnet and denies unsolicited inbound traffic ahead of Azure default NSG rules. It disables default outbound access for new workloads. This is not an egress firewall: explicit outbound paths, if added, need separate controls.

Peering is bilateral and non-transitive. The hub is not a router merely because both spokes are peered to it. Forwarded traffic and gateway transit are disabled. A future inspection design would require firewall or NVA capacity, symmetric routing, explicit UDRs and carefully reviewed peering settings. No direct spoke-to-spoke peering exists.

The shared Blob private DNS zone is linked to all three VNets. Links alone do not create private endpoints or DNS records. Hybrid DNS would require conditional forwarding and resolver endpoints. A central zone reduces conflicting answers but also creates shared operational ownership.

The offline validator and Terraform consume the same inventory file. Address changes therefore flow into the network configuration without copying CIDRs into HCL. The validator does not discover existing networks or on-premises ranges. Run it against the exact inventory selected for planning.
