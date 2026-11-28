# Plan a morning distribution run with Bunny

At 08:00 a distributor has two vehicles at the depot, a refrigerated van and a small electric van. Four customers need deliveries. One wants an empty tote collected at the same visit. A supplier also has a chilled transfer ready for another branch. Which orders should go on each vehicle, and can the drivers get back before their shifts end?

Work through the [complete mixed-fleet request](../examples/mixed-fleet.json) alongside this guide. It contains fictional orders and travel data so you can repeat the exercise without connecting a map service. The short JSON blocks below are individual records from that file.

## 1. Decide what counts as work

| Dispatch instruction | How to enter it | Why |
|---|---|---|
| Deliver groceries from the depot to a store | One job with `delivery` | The goods for that job are on board when the route starts. |
| Collect empty crates for return to the depot | One job with `pickup` | The crates take up space from collection until the route ends. |
| Deliver cartons and take back a tote at the same counter | One job with both `delivery` and `pickup` | The driver unloads and collects in a single visit. |
| Collect a chilled order at the supplier and take that same order to a branch | One shipment with a pickup leg and a delivery leg | Bunny keeps both legs on one vehicle, visits the supplier first and carries the load between those stops. |
| Visit a customer to inspect equipment | One job with a location and `service` time | A visit can take time without moving any goods. |

In this example, dispatch has **five orders, six task legs**: four single-site jobs plus two legs of one shipment. This distinction matters when setting a driver's task limit and when reading unassigned work.

## 2. Map your locations and units

Give every site a row and column in the travel table. Here, index 0 is the depot, 1 is the grocery, 2 is the parcel-and-return customer, 3 is the pharmacy, 4 is the supplier, 5 is the receiving branch and 6 is the retail store. A job's business ID can stay the same even if you rebuild this table.

For example, `matrices.car.durations[0][1]` is 475 seconds from depot to grocery. The reverse trip is 490 seconds. Read the **row as the origin** and the **column as the destination**. Distances use meters. If you have street coordinates instead, use the coordinate fields throughout the request and configure a routing service. Coordinates are written as `[longitude, latitude]`.

Choose one load convention across the fleet. This distributor uses **[grams, liters, total totes, chilled totes]**. Count a chilled tote in both tote columns. Bunny compares the numbers in matching positions independently. Your order system supplies the relationship between those columns.

## 3. Describe a vehicle

A vehicle is one resource you can dispatch on this run. Enter each available van or truck as a separate record so it can have its own shift, capabilities, limits and costs.

```json
{
  "id": 11, "description": "Refrigerated van",
  "start_index": 0, "end_index": 0,
  "capacity": [70000, 420, 14, 8], "skills": [1, 2],
  "time_window": [28800, 39600],
  "costs": {"fixed": 1600, "per_hour": 1800, "per_km": 70},
  "max_distance": 35000, "max_travel_time": 5800, "max_tasks": 6
}
```

| Vehicle field | What to enter | What it means for dispatch |
|---|---|---|
| `id` | A unique nonnegative integer for this vehicle, such as `11` | Match the output field `routes[].vehicle` back to your fleet record. Keep the ID stable across replans. |
| `description` | An optional readable name, such as `"Refrigerated van"` | Helps staff recognize the vehicle. Use skills and capacity to enforce refrigeration. |
| `start_index`, `end_index` | Zero-based site indices when using a travel matrix | `0` and `0` mean leave the depot and return there. Use different indices to finish at another hub. Omitting the end allows an open finish, so model the return explicitly when the van must come back. |
| `start`, `end` | Depot coordinates when using geographic locations, for example `[46.6753, 24.7136]` | Geographic alternatives to the index fields. Each vehicle can start and finish at its own sites. |
| `profile` | The travel model name, such as `"car"`, the default | Selects the matching travel matrix. Different driving times for trucks require a matching truck profile and travel data. |
| `capacity` | Nonnegative whole numbers in your chosen dimension order | `[70000,420,14,8]` allows 70 kg, 420 L, 14 totes total and up to eight chilled totes on board at any point. A load must fit every limit. |
| `skills` | Integer codes defined by your team | Here `1` means standard handling and `2` means chilled handling. A vehicle must have every skill the job requires. Use this for equipment or driver qualifications. |
| `time_window` | One pair of seconds on the planning clock | `[28800,39600]` means 08:00–11:00 when midnight is zero. Driving, waiting, handling and any break must fit the shift, including the trip to the specified end. |
| `max_distance` | Total route distance in meters | `35000` caps the whole route at 35 km. Useful for a range allowance. Supply travel distances as well as durations. |
| `max_travel_time` | Total driving seconds | `5800` allows 1 h 36 min 40 s **driving**. The shift also limits elapsed time, so a long unloading stop can exhaust the shift even on a short route. |
| `max_tasks` | Maximum number of customer task legs on this route | `6` allows four jobs and a two-leg transfer. One job with a delivery and a return uses one slot. The depot departure and return use none. |
| `breaks` | For a scheduled pause, a list with one break object such as `{"id":1,"time_windows":[[32400,34200]],"service":900}` | On a used vehicle, schedule 15 stationary minutes starting between 09:00 and 09:30. This release supports one break per vehicle and up to 256 task legs when breaks are present. |
| `steps` | A supplied sequence of stops for plan validation | Use when checking a route your dispatcher already ordered. For a fresh optimization, give Bunny the vehicles and orders and let it choose the sequence. |

### Put a price on using the vehicle

Pick one money unit for the entire fleet. For example, if your unit is a halala, a fixed charge of 1600 represents SAR 16.00. The supplied example uses illustrative cost units.

| Inside `costs` | Dispatch interpretation |
|---|---|
| `fixed: 1600` | Charge 1600 once if the vehicle is dispatched. An unused spare adds no activation charge. |
| `per_hour: 1800` | Charge 1800 per hour of driving. In this release an omitted or zero driving rate takes the default of 3600 units/hour. |
| `per_km: 70` | Charge 70 per kilometer driven. Input distances are still meters. |
| `per_hour_on_tasks: 1200` | Charge 1200 per hour for setup and service. An explicit positive task rate takes precedence. |
| `service_in_cost: true` | When you have no separate task rate, charge setup and service at the driving rate. Waiting and breaks are excluded from task charges. |

For the sample van, a route with exactly 30 minutes of driving and 10 km costs **3200 units**: 1600 to dispatch, 900 for driving and 700 for distance. The sample sets no task charge. Service still consumes shift time even when you assign it no monetary cost.

## 4. Describe a job

At customer 103 the driver drops off two full totes and takes one empty tote back. Enter a single job because dispatch wants one vehicle to do both at one site.

```json
{
  "id": 103, "description": "Parcel delivery and empty tote return",
  "location_index": 2,
  "delivery": [12000, 70, 2, 0], "pickup": [4000, 32, 1, 0],
  "setup": 45, "service": 130, "skills": [1], "priority": 3,
  "time_windows": [[29600, 35500]]
}
```

| Job field | What to enter | What happens on the route |
|---|---|---|
| `id` | A unique nonnegative integer for each job, such as `103` | Find this order in the vehicle's steps or in the unassigned list. Keep a stable mapping back to your order system. |
| `description` | A short human label | “Parcel delivery and empty tote return” lets a planner recognize the order. Encode the actual quantities below. |
| `location_index` or `location` | The site index, here `2`, or a coordinate pair with a configured router | Identifies where the visit takes place. Multiple jobs at the same site may reuse the **same** location index and keep distinct job IDs. |
| `delivery` | Goods to unload, in fleet dimension order | `[12000,70,2,0]` delivers 12 kg, 70 L and two standard totes. This stock occupies capacity from departure until this stop. |
| `pickup` | Goods to collect, in the same units | `[4000,32,1,0]` collects 4 kg, 32 L and one tote. After both actions, the vehicle carries 8 kg, 38 L and one tote less than on arrival. |
| `skills` | All codes needed for this order | `[1]` allows either vehicle in the normal fleet. Pharmacy job 102 needs `[2]` and space for two chilled totes. |
| `priority` | A whole number from 0 to 100. Default 0 | When everything cannot fit, Bunny favors total served priority, then task coverage, then cost. Higher priority cannot make an infeasible order fit a vehicle. |
| `time_windows` | A list of allowed start intervals in seconds | `[[29600,35500]]` allows work to start from 08:13:20 through 09:51:40. A split receiving day could use `[[28800,32400],[36000,39600]]`. An early vehicle may wait. Omitting windows leaves the customer without a receiving restriction. |
| `setup` | Seconds to prepare at the site | `45` for parking and checking in. Setup can be skipped for consecutive tasks at the same location. |
| `service` | Seconds spent doing this job | `130` for unloading, scanning and collecting the return. Each job takes its own service time. |

**When the dock must be clear by 10:00.** Job windows control when work can **start**. If every visit needs 45 seconds of setup and 130 seconds of service, use 09:57:05 (35,825 seconds) as the latest start to allow all 175 seconds before closing. Use one clock origin for all shifts, breaks and visits.

## 5. Keep a supplier transfer together

For a branch transfer, put the load on the **shipment** as `amount`. In the sample, `[8000,35,2,1]` means 8 kg, 35 L, two totes total, one chilled. Put the required skill and priority on the shipment. Give the pickup and delivery their own IDs, sites, receiving windows and service times.

Bunny can assign pickup 201 at site 4 and delivery 202 at site 5 to the refrigerated van. The load occupies space only between those two visits. If no vehicle can take the transfer, both legs appear in the unassigned list. Two independent jobs would lose the link that tells dispatch these are the same goods.

[Work through a complete supplier-to-store transfer, including how to build its travel matrix](shipments-and-travel-matrices.md).

## 6. Run both mornings and read the plan

[Activate Bunny](../distribution/ACTIVATION.md), then save [mixed-fleet.json](../examples/mixed-fleet.json) and [van-unavailable.json](../examples/van-unavailable.json) alongside the executable. In that folder run the following commands. On Windows PowerShell, use `.\bunny.exe` in place of `./bunny`.

```sh
./bunny -i mixed-fleet.json -o morning.json --quality 10 --limit 1s -t 2
./bunny -i van-unavailable.json -o outage.json --quality 10 --limit 1s -t 2
```

| Observed result | Normal morning | Refrigerated van unavailable |
|---|---:|---:|
| Vehicle dispatched | 11, refrigerated van | 22, replacement EV |
| Task legs assigned | 6 of 6 | 2 of 6 |
| Distance | 26.70 km | 12.57 km |
| Modeled route cost | 5099 units | 1910 units |

Open `morning.json` and follow `routes[0].steps`. In the checked run the van left at 08:00, visited jobs 101 and 102, collected transfer 201, delivered it at 202, served jobs 103 and 104, and reached the depot at 09:10:05. Compare `summary.duration` (3260 seconds driving) with the 4205 seconds from departure to return. The other 945 seconds are setup and service.

In `outage.json`, the replacement driver **has chilled-handling skill**, but the EV has **zero chilled capacity**. In `unassigned` you'll find the pharmacy job and both transfer legs. Retail job 104 also remains unassigned: the three regular deliveries together would leave the depot with 35 kg (9 + 12 + 14), above the EV’s 28 kg capacity. Job 104 has the lowest priority of those three. The EV serves jobs 101 and 103. Its smaller cost comes with four fewer assigned legs, so compare coverage before treating a lower cost as a saving.

For your own pilot, start with a dispatch day you know. Check a driver's shift against the final depot arrival, follow a return through the load calculation, and reconcile unassigned IDs with the orders your dispatchers would need to handle. [Input limits and CLI reference](parameters.md) · [Local API walkthrough](getting-started.md)
