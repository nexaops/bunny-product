# Bunny by Nexa Ops

**Give each driver a route that fits the van, the shift and the promises you made to customers.**

A shop can only receive its delivery before noon. A driver has a return to collect on the way back. The chilled order needs the refrigerated van, and that van is already half full. Bunny plans those decisions together. Dispatch gets a stop-by-stop schedule for each vehicle and a list of orders that still need attention.

[Explore a day in Riyadh](https://bunny-dubai-500-shipments.nexaops.org/riyadh) · [Explore Dubai](https://bunny-dubai-500-shipments.nexaops.org/) · [Download Bunny](distribution/README.md)

[![Explore the Dubai route map, with a different color for each vehicle](assets/dubai-500.png)](https://bunny-dubai-500-shipments.nexaops.org/)

## What can you plan with Bunny?

| When dispatch hears… | How Bunny helps |
|---|---|
| “The receiving dock closes at noon.” | Schedule the start of the visit inside the receiving window, allowing time for setup and unloading within the driver’s shift. |
| “It fits by weight, but there’s no space left.” | Check weight, volume, totes and chilled capacity together as the load changes at each stop. |
| “Collect it here and take it to our other branch.” | Keep pickup and delivery on the same vehicle, in that order, alongside ordinary deliveries and returns. |
| “Only one van can carry that order.” | Match work to vehicle equipment or driver qualifications, with each vehicle’s own shift, depot and travel limits. |
| “A van is out and drivers have already left.” | Replan around the stops you have committed to. See which orders still fit and which need a dispatcher’s decision. |
| “Is it worth sending another van?” | Compare plans using your vehicle, distance and driving-time costs. Set how long Bunny can spend looking for a better plan. |

## See a dispatch day on the map

We gave Bunny **500 fictional parcel orders and 50 available vans in each city**, using actual road networks. Open either map, select a van and zoom in to follow its stops.

| City | Orders assigned | Vans dispatched | Time to plan, including road-matrix lookup |
|---|---:|---:|---:|
| [Riyadh](https://bunny-dubai-500-shipments.nexaops.org/riyadh) | 500 of 500 | 46 | 2.86 seconds |
| [Dubai](https://bunny-dubai-500-shipments.nexaops.org/) | 500 of 500 | 43 | 2.39 seconds |

These are median times across eight-thread benchmark runs with local road routing and a one-second search budget. The benchmark used a development build. [Read the benchmark conditions and results](docs/benchmarks.md).

## Try it with your team

1. [Download Bunny for your computer](distribution/README.md). Each package includes sample orders and an offline guide.
2. [Request a customer key from Nexa Ops](https://nexaops.io/#contact). Tell us the size of your fleet and the dispatch problem you want to try.
3. [Activate Bunny and run your first plan](distribution/ACTIVATION.md). Then try the [van-outage example](examples/README.md) to see how losing refrigerated capacity changes what you can deliver.

**For developers and integration teams** · [Input fields and planning limits](docs/parameters.md) · [CLI and local API walkthrough](docs/getting-started.md) · [Sample requests](examples/README.md)
