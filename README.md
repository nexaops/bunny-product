# Bunny by Nexa Ops · Vehicle route optimization for supply chains

**Route planning for supply chains, from the distribution center to the last mile.**

A retailer needs its shelves replenished before the morning rush. A supplier has a chilled order ready for collection. Yesterday’s empty totes need a ride back to the depot. Which vehicle should take each load, in what order, and what will the day’s plan cost?

Bunny is a pickup and delivery route planner for distributors, retailers and third-party logistics providers. It assigns orders across a fleet while respecting vehicle capacity, driver shifts and customer time windows. Give Bunny the day’s orders, available vehicles and receiving windows. Bunny returns a route and schedule for each vehicle, the modeled transport cost, and the orders that still need a decision before dispatch.

[Explore the Dubai supplier-to-store route map](https://bunny-dubai-500-shipments.nexaops.org/transfer) · [Explore a day in Riyadh](https://bunny-dubai-500-shipments.nexaops.org/riyadh) · [Explore Dubai](https://bunny-dubai-500-shipments.nexaops.org/) · [Download Bunny](distribution/README.md)

[![Explore the Dubai route map, with a different color for each vehicle](assets/dubai-500.png)](https://bunny-dubai-500-shipments.nexaops.org/)

## Where Bunny fits in your operation

| Distribution problem | What your planner can do with Bunny |
|---|---|
| Store replenishment | Schedule arrivals around each store’s receiving window. Allow time for unloading and keep the work within the driver’s shift. |
| Supplier pickups and branch transfers | Assign collection and delivery to the same vehicle, with collection first. Combine transfers with other stops on the route. |
| Cold-chain distribution | Reserve work for vehicles with the required equipment. Check chilled capacity alongside total weight, volume and tote space after each stop. |
| Returns and reusable packaging | Plan a delivery and an empty-tote collection at the same stop. Account for the space those returns take on the way back. |
| Last-mile parcel delivery | Assign orders across the fleet using delivery windows, driver qualifications and vehicle range. Review unassigned orders before releasing the plan. |
| A vehicle goes out of service | Replan the remaining work around committed stops. See what the available vehicles can cover and which orders need another arrangement. |

To evaluate a plan against your current operation, start with the same orders, vehicles and road data. Check which priority orders each plan covers, then compare vehicles used and modeled transport cost at comparable coverage.

[Walk through a morning dispatch, from vehicle capacities and job windows to the finished route](docs/vehicles-and-jobs.md).

[Run a supplier-to-store transfer and see how road times become pickup and delivery appointments](docs/shipments-and-travel-matrices.md).

[Start with three map pins and plan the same transfer using OSRM road times](docs/coordinates-to-osrm.md).

## See a dispatch day on the map

We gave Bunny **500 fictional parcel orders and 50 available vans in each city**, using actual road networks. Open either map, select a van and zoom in to follow its stops.

| City | Orders assigned | Vans dispatched | Time to plan, including road-matrix lookup |
|---|---:|---:|---:|
| [Riyadh](https://bunny-dubai-500-shipments.nexaops.org/riyadh) | 500 of 500 | 46 | 2.86 seconds |
| [Dubai](https://bunny-dubai-500-shipments.nexaops.org/) | 500 of 500 | 43 | 2.39 seconds |

These are median times across eight-thread benchmark runs with local road routing and a one-second search budget. The benchmark used a development build. [Read the benchmark conditions and results](docs/benchmarks.md).

## Try it with your team

1. [Download Bunny for your computer](distribution/README.md). Each package includes sample orders and an offline guide.
2. [Request a customer key from Nexa Ops](https://nexaops.io/#contact). Tell us what you move, how many stops you serve and which constraint makes planning difficult.
3. [Activate Bunny and run your first plan](distribution/ACTIVATION.md). Then try the [van-outage example](examples/README.md) to see how losing refrigerated capacity changes what you can deliver.

**For developers and integration teams** · [Input fields and planning limits](docs/parameters.md) · [CLI and local API walkthrough](docs/getting-started.md) · [Sample requests](examples/README.md)
