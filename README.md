# Bunny by Nexa Ops · Vehicle route optimization for supply chains

Bunny plans pickups and deliveries for distributors, retailers and logistics teams. Give it your orders, vehicles and delivery windows. It assigns stops to vehicles, checks capacity and driver shifts, and returns a route for each vehicle, the modeled fleet cost and any orders that still need a dispatcher’s decision.

[Try the interactive playground](https://demos.nexaops.io/) · [Compare results across 20 cities](https://nexaops.github.io/bunny-product/) · [Download the evaluation CLI](distribution/README.md)

[![Dubai dispatch plan showing vehicle routes and assigned deliveries](assets/dubai-500.png)](https://bunny.nexaops.io/)

## Try a dispatch problem in your browser

In the [playground](https://demos.nexaops.io/), choose **UAE** and **Dubai — 120 stops with chilled deliveries**. Select **Load**, then **Optimize**. Check which vehicles carry the chilled orders and which stops have delivery windows.

Prefer to explore a finished plan? Open the [Dubai map](https://bunny.nexaops.io/), the [Riyadh map](https://bunny.nexaops.io/riyadh) or a [supplier-to-store transfer](https://bunny.nexaops.io/transfer).

## What happens when ten vans are unavailable?

In Dubai and Riyadh, we simulated 500 orders per city. With 50 vans available, Bunny, VROOM and OR-Tools all covered every order. VROOM had the lowest modeled cost in both cities. With only 40 vans available, the plans covered different orders, so we compared service first.

**Orders assigned out of 500 with 40 vans**

| Solver | Dubai | Riyadh |
|---|---:|---:|
| Bunny | 495 | 495 |
| VROOM | 493 | 493 |
| OR-Tools | 485 | 486 |

These are medians of three runs per solver on static road tables. The [benchmark article](https://nexaops.github.io/bunny-product/article.html) explains how we checked coverage and priority.

## Cost and speed across 20 Gulf cities

In a separate December 2026 development study, two versions of Bunny, VROOM and OR-Tools each served the same **3,468 simulated orders** per pass. Bunny had lower modeled cost than VROOM in **14 of 20 cities**, with a **0.46% median advantage**. VROOM cost less in three of the four cases with one-hour delivery windows.

Bunny finished sooner than its previous build in all 20 cities. The median reduction in elapsed time was **25.34%** across the paired city comparisons. This local test used precomputed road tables. Actual results depend on your fleet, rates and hardware.

[Explore every city and compare solvers](https://nexaops.github.io/bunny-product/#cities) · [Read how Nexa Ops ran the tests](https://nexaops.github.io/bunny-product/#methods)

## Where Bunny fits in your operation

| Planning problem | What Bunny checks |
|---|---|
| Store replenishment | Receiving windows, unloading time and driver shifts |
| Supplier transfers | The same vehicle collects and delivers each shipment, in that order |
| Refrigerated deliveries | Vehicle eligibility and chilled capacity alongside weight and volume |
| Returns | Space for empty totes collected on the way back |
| A van goes out of service | Committed stops and the orders the remaining fleet can cover |

## Evaluate Bunny with your own orders

The downloadable routing command-line tool (CLI) and local HTTP API require a customer key and internet access to authorize each solve. The [evaluation licence](LICENSE) covers internal evaluation. Production use requires a separate agreement.

1. [Request a key](https://nexaops.io/#contact) and tell us your daily order volume, fleet size and hardest planning constraint.
2. [Download Bunny for macOS, Linux or Windows](distribution/README.md) and [activate your key](distribution/ACTIVATION.md).
3. Run the [mixed-fleet and van-outage examples](examples/README.md). Compare the priority orders covered before comparing fleet cost.

The [latest release](https://github.com/nexaops/bunny-product/releases/latest) includes an optional `--capacity-aware` routing search. The workforce scheduling preview is separate from this download.

## Developer guides

[CLI and local HTTP API](docs/getting-started.md) · [Input fields and planning limits](docs/parameters.md) · [Sample requests](examples/README.md)

- [Model vehicle capacities and delivery windows](docs/vehicles-and-jobs.md)
- [Plan supplier pickups and store deliveries](docs/shipments-and-travel-matrices.md)
- [Generate road times from coordinates using OSRM](docs/coordinates-to-osrm.md)

## About the Dubai and Riyadh maps

The recorded maps use a November 2026 development build with 500 simulated orders and 50 available vans per city. Both plans assigned every order. The median times were 2.39 seconds for Dubai and 2.86 seconds for Riyadh, including local road-table lookup. See the [November test conditions](docs/benchmarks.md).

Road data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright) via [Geofabrik](https://download.geofabrik.de/asia/gcc-states.html).
