# Architecture and ownership

A subscription is a useful unit of billing, quota, delegated access and lifecycle. A management group is an inheritance boundary. Neither is a network security boundary. The reference uses four subscriptions to make these distinctions visible without introducing unnecessary platform services.

Connectivity owns shared routing and DNS; management owns central operational telemetry. Corp and online represent workload archetypes, not a claim that online applications are publicly exposed. Both are private in this reference. A new acquisition should first be inventoried for overlapping addresses, identity dependencies, policy exceptions and operational ownership before joining the hierarchy.

Separate Terraform roots reduce the blast radius of a change and permit distinct execution identities. They also introduce coordination requirements: subscription placement and access must be established before network and monitoring deployment. State is local for offline validation only; real deployment needs independently protected remote state and locking.
