# Deployment sequence

The offline workflow needs no Azure credentials. A real deployment requires an existing parent management group, four existing subscriptions, approved identity groups, registered providers and authorised deployment identities. Review subscription moves separately from ordinary resource changes.

1. Validate inventory and compare with actual estate addressing.
2. Configure remote state per root with restricted access and locking.
3. Plan governance in Audit mode; review inherited access and policy impact.
4. Plan connectivity with explicit provider subscription IDs; verify both peering permissions.
5. Plan management exports with permissions on monitored subscriptions and workspace.
6. Review plans and apply only through approved change control.
7. Verify effective policy, access, peering, DNS and activity log ingestion.

No authenticated deployment pipeline is supplied. The CI workflow validates syntax and inventory only. Do not apply against an employer or customer tenant using these examples.
