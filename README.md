# Enterprise Cloud Landing Zone

The problem I wanted to explore here is how to organise an Azure estate when the infrastructure is no longer owned by a single engineering team. As an organisation grows, applications acquire different operational requirements, budgets and security constraints. Some infrastructure still needs to be shared, but that does not mean every team should depend on the platform team to make routine changes.

I have drawn on Microsoft's Cloud Adoption Framework (CAF) to model this arrangement using four existing subscriptions in a fictional organisation. Two are reserved for platform services, with the remaining two representing application environments.

## How the estate is organised

```mermaid
flowchart TD
 Parent[Existing parent management group] --> Enterprise
 Enterprise --> Platform
 Enterprise --> Landing[Landing zones]
 Platform --> Connectivity
 Platform --> Management
 Landing --> Corp
 Landing --> Online
```

I have kept connectivity and management in separate subscriptions because their operational responsibilities are quite different. A change to a shared network should not require administrative access to the monitoring environment, and neither should require the privileges used to administer the management group hierarchy.

There are three Terraform roots for this reason: `governance`, `connectivity` and `management`. Each can have its own state and deployment identity. The separation does mean that deployment order and cross-subscription permissions need to be considered explicitly.

The governance configuration places existing subscriptions beneath the relevant management groups and assigns a regional resource policy at enterprise scope. I have left the policy in Audit mode by default. In an established estate, moving a subscription into a new hierarchy can introduce inherited restrictions that were not present when its applications were originally deployed. It makes sense to understand that impact before enforcing Deny. A supplied platform identity group also receives Network Contributor at connectivity subscription scope; application team access is left to the organisation to define.

## Networking

```mermaid
flowchart TD
 Hub["Connectivity hub: 10.0.0.0/16"] --- Corp["Corp spoke: 10.10.0.0/16"]
 Hub --- Online["Online spoke: 10.20.0.0/16"]
 Hub --- DNS[Shared Blob private DNS zone]
 DNS -. DNS link .- Corp
 DNS -. DNS link .- Online
```

Both workload networks use the same spoke module, but they sit in different subscriptions. Each has a workload subnet with an NSG that denies unsolicited inbound traffic, and default outbound access is disabled.

The hub is peered with both spokes. There is no direct peering between the spokes, nor is there a transit device in the hub. If the organisation later needs central traffic inspection, I would introduce an Azure Firewall or an appropriate network virtual appliance and design the routing around it. Peering alone cannot provide that transit path.

Private DNS is managed centrally, with the Blob private DNS zone linked to all three networks. The zone is a starting point for private service connectivity; the private endpoints and their records would be introduced alongside the services that need them.

## Keeping the configuration consistent

One issue with maintaining a separate network inventory is that it can gradually diverge from the infrastructure code. A perfectly valid address allocation in a spreadsheet or JSON file is of little use if Terraform deploys a different one.

All three Terraform roots therefore read the same [estate inventory](examples/estate.json). The Python validator checks for overlapping IPv4 networks, invalid subnet allocations, duplicate subscription identifiers and missing subscription roles. It runs before infrastructure planning as a separate check.

The example contains four fixed subscription roles. Introducing another workload archetype would require extending both the Terraform configuration and the inventory schema. The validator also has no knowledge of networks outside the supplied inventory, so an actual deployment would need an assessment of existing Azure and on-premises address space.

## Operational visibility

The management subscription contains a Log Analytics workspace with 90-day retention. Administrative, Security and Policy activity logs from the four subscriptions are exported to it.

I have limited this part of the implementation to control-plane visibility. Application telemetry, guest operating system logs and network flow data have different collection requirements and potentially very different ingestion costs. Those decisions belong in a wider monitoring design rather than being enabled indiscriminately here.

## Working with the repository

The example inventory uses synthetic subscription identifiers. The following checks can be run without connecting to an Azure tenant:

```bash
python3 -m unittest discover -s tests -v
python3 -m tools.validate_inventory examples/estate.json

for root in governance connectivity management; do
  terraform -chdir="$root" init -backend=false &&
  terraform -chdir="$root" validate || break
done
```

For a real plan, supply a reviewed inventory through the `inventory_path` variable, relative to each Terraform root. Validate that exact file first; invoking Terraform directly does not run the Python checks. Remote state, deployment identities and the permissions required to move subscriptions must also be established beforehand.

Further design and implementation notes:

- [Architecture and ownership](docs/architecture.md)
- [Governance and access](docs/governance.md)
- [Connectivity and DNS](docs/networking.md)
- [Operational responsibilities](docs/operations.md)
- [Deployment sequence](docs/deployment.md)

This is an independent, CAF-informed reference architecture rather than an implementation of Microsoft's full landing zone accelerator. I have deliberately left subscription vending, tenant bootstrap, firewall deployment and application infrastructure outside its scope. The repository provides offline validation; live policy enforcement, network connectivity and telemetry ingestion have not been tested against an Azure estate.
