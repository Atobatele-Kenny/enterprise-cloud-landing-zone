# Operational boundaries

Activity logs record control-plane events. The management root exports selected categories to a central workspace; it does not collect VM guest logs, application traces, network flows or Defender alerts. Set retention according to investigation and regulatory requirements, and model ingestion cost before adding high-volume sources.

For a new workload, confirm subscription ownership, policy compliance, address allocation, access, DNS and required traffic paths. For a failed deployment, inspect the policy denial and effective role assignments before requesting broader privileges. For connectivity incidents, inspect both peering states, effective routes, NSG rules and DNS resolution from the affected subnet.

Record exceptions with scope, owner, expiry and compensating controls. Reconcile changes through version control. A platform team should provide a repeatable onboarding contract rather than manually configure every workload.
