# Enterprise Cloud Landing Zone

A landing zone is the boundary between platform ownership and application ownership. I start with that distinction rather than a list of Azure resources. The platform should establish predictable connectivity, inherited controls and auditable access without requiring a central engineer to approve every application resource.

This reference models a fictional organisation with existing Azure subscriptions. It separates tenant governance from regional connectivity so that changes to routing do not require management-group administration.

```mermaid
flowchart TD
 Root[Existing parent management group] --> Org[Enterprise]
 Org --> Platform
 Org --> Landing[Landing zones]
 Platform --> Connectivity
 Platform --> Management
 Landing --> Corp
 Landing --> Online
 Connectivity --> Hub[Regional hub]
 Corp --> SpokeA[Private workload spoke]
 Online --> SpokeB[Separate workload spoke]
 Hub --- SpokeA
 Hub --- SpokeB
```

The Terraform governance root creates management groups, associates supplied subscriptions, assigns a location policy and grants a supplied platform group scoped network permissions. The connectivity root creates a hub, workload spokes, explicit peerings and private DNS links. The management root creates a central Log Analytics workspace and subscription activity-log exports. Subscription creation, tenant bootstrap, firewall deployment and application workloads are deliberately excluded.

## Engineering decisions

- Separate state and identities for governance, connectivity and monitoring.
- Existing subscriptions are explicit inputs; moving them changes inherited policy and access and requires approval.
- Hub peering does not imply spoke-to-spoke transit. No firewall, gateway or transit routes are deployed.
- Start location policy in audit mode, inspect impact, then explicitly opt into deny.
- Address space and subscription ownership are checked offline against the same JSON inventory consumed by all three Terraform roots.

See [architecture](docs/architecture.md), [governance](docs/governance.md), [networking](docs/networking.md), [operations](docs/operations.md) and [deployment](docs/deployment.md).

## Offline validation

```bash
python3 -m unittest discover -s tests -v
python3 -m tools.validate_inventory examples/estate.json
for root in governance connectivity management; do
  terraform -chdir=$root init -backend=false
  terraform -chdir=$root validate
done
```

All three roots default to the synthetic inventory. For a real plan, select the same reviewed inventory using inventory_path (relative to each root) and validate that exact file first. The four subscription roles are fixed; adding an archetype requires a deliberate Terraform change. Direct Terraform invocation does not automatically run the Python validator.

This is a CAF-informed reference, not the official Azure Landing Zones implementation or a deployed enterprise estate. No live deployment, policy enforcement or traffic validation is claimed.
