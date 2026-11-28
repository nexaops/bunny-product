# Try a delivery scenario

[Follow the vehicle and job walkthrough](../docs/vehicles-and-jobs.md) to read these requests alongside a dispatch scenario.

[Supplier-to-store transfer](supplier-to-store.json) has a saved Dubai road matrix. [Follow the shipment and travel matrix walkthrough](../docs/shipments-and-travel-matrices.md).

[Coordinate-only transfer](supplier-to-store-coordinates.json) · [Run with OSRM or generate a saved road matrix](../docs/coordinates-to-osrm.md).

The two mixed-fleet examples below use synthetic orders and travel times, with the travel matrix
included in the JSON. They model actual operational constraints without
requiring a map service. To explore plans on real roads, use the public
[Dubai](https://bunny-dubai-500-shipments.nexaops.org/) or
[Riyadh](https://bunny-dubai-500-shipments.nexaops.org/riyadh) demo.

| Scenario | What it demonstrates | Observed result |
|---|---|---|
| [Mixed fleet](mixed-fleet.json) | Four deliveries, a tote return, a paired chilled transfer and a heterogeneous van/EV fleet. Four dimensions are grams, liters, totes and chilled totes | All six task legs assigned in one route |
| [Van unavailable](van-unavailable.json) | Only the EV is available, with a qualified driver and no chilled capacity. The range and shift still apply | Two task legs assigned, four unassigned. The chilled transfer stays unassigned as a pair |

The outage case changes the available fleet and the replacement driver's skills.
The EV can take regular work while the chilled jobs remain explicit exceptions.

Save a copy of either input beside the activated `bunny` executable:

```bash
./bunny -i mixed-fleet.json -o plan.json --quality 10 --limit 1s -t 2
```

Look at `summary.routes`, `summary.unassigned` and `routes[].steps`. The resulting
order or cost can vary by configuration. Treat coverage and feasibility as the
first acceptance checks.

Both examples were run against Bunny's customer release source and the
returned routes independently checked against the original inputs.
