# Move eight chilled totes from a supplier to a store

A Dubai supermarket expects eight totes of dairy before its morning receiving window closes. The goods are still at the supplier. Dispatch needs a refrigerated van to leave its depot, collect the totes, deliver them to the store and get back before the driver’s shift ends.

[Download the complete example JSON](../examples/supplier-to-store.json?raw=true). The order, facilities and appointment times are illustrative. The driving times and distances come from three locations in the Dubai demo’s saved OSRM car matrix, calculated on OpenStreetMap roads without live traffic. The example includes the matrix, so you can run it without a routing server. Road data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).

Only have map pins? [Run this same transfer from depot, supplier and store coordinates using OSRM](coordinates-to-osrm.md).

[Explore the interactive Dubai transfer map with pickup and delivery times](https://bunny-dubai-500-shipments.nexaops.org/transfer).

## 1. Enter one shipment with two stops

Put one record in the top-level `shipments` list. This links the two stops so the same vehicle collects the goods before delivering them. The van starts empty, carries the goods between the supplier and store, then returns empty. With other orders on the route, the two stops can have other visits between them.

| Field | What dispatch enters in this example |
|---|---|
| `amount` | `[8,160]` means eight totes weighing 160 kg in total. We chose **[totes, kilograms]** for this request. Vehicle 11 has capacity `[12,240]` in that same order. Enter the load once on the shipment. |
| `skills` | `[2]` is our code for chilled handling. Put it on both the shipment and the qualified vehicle. The description is for people, while this code controls eligibility. |
| `priority` | `5` expresses this transfer’s importance when orders compete for space or time. Choose the value relative to other orders in your operation. |
| `pickup` | Stop ID `201`, site index `1`. The supplier accepts loading starts from 08:20 to 08:45. Loading takes 600 seconds. |
| `delivery` | Stop ID `202`, site index `2`. The store accepts unloading starts from 08:45 to 09:30. Unloading takes 420 seconds. |

Inside **each stop**, enter an `id` to match it to your order system, a readable `description`, a `location_index` for its matrix position, `time_windows` for permitted start times, and `service` for seconds spent handling the goods. Optional `setup` can account for preparation such as checking in at the gate. The shipment carries the shared load, eligibility and priority. The stops carry their own appointments and handling times.

Use the same planning clock throughout. With midnight as zero, the supplier’s `[[30000,31500]]` means 08:20–08:45. If a store must **finish** unloading by 09:30, reserve its seven minutes of service by setting the latest start to 09:23, or 33780 seconds, assuming zero setup.

## 2. Enter travel times and distances

Give each physical location an index. In this request, **0 = depot, 1 = supplier, 2 = store**. The van uses `start_index: 0` and `end_index: 0`. Pickup ID 201 uses `location_index: 1`. An order ID identifies the work. The index tells Bunny where to find the travel data.

Read **across a row** to go **from** that site **to** the site named at the top. Each cell below shows **seconds driving / meters traveled**.

| From ↓ / To → | Depot (0) | Supplier (1) | Store (2) |
|---|---:|---:|---:|
| Depot (0) | 0 / 0 | 1290 / 18357 | 1379 / 20577 |
| Supplier (1) | 1192 / 18229 | 0 / 0 | 1704 / 34210 |
| Store (2) | 1403 / 20968 | 1919 / 35395 | 0 / 0 |

In the JSON file those are two tables, named `durations` and `distances`, under the van’s travel profile `matrices.car`. For example, the **second row, third column** gives 1704 seconds and 34210 meters from supplier to store. Going back takes 1919 seconds over 35395 meters. Keep both directions when road access or turn restrictions differ.

```json
{
  "car": {
    "durations": [[0, 1290, 1379], [1192, 0, 1704], [1403, 1919, 0]],
    "distances": [[0, 18357, 20577], [18229, 0, 34210], [20968, 35395, 0]]
  }
}
```

**To use your own sites**, list the depot and all distinct pickup and delivery sites in a fixed order. Request a road travel table for those sites from your routing provider using the appropriate vehicle profile. Convert minutes to whole seconds and kilometers to whole meters before entering the values. Copy both square tables in the same site order, including a zero diagonal. A fourth location needs a fourth row **and** column in both tables. Check that every required pair is reachable before using the table. A zero for a missing journey would tell Bunny it takes no travel. Put loading and unloading time on the stops so it is counted once.

## 3. Run the transfer

[Download and activate Bunny](../distribution/ACTIVATION.md), then save [supplier-to-store.json](../examples/supplier-to-store.json?raw=true) in the folder containing the executable. From that folder run:

```sh
./bunny -i supplier-to-store.json -o transfer-plan.json --quality 10 --limit 1s -t 2
```

In Windows PowerShell use `.\bunny.exe` in place of `./bunny`. The licensed CLI checks access online. Open `transfer-plan.json` to see the vehicle, stop IDs and schedule.

## 4. Check the result like a dispatcher

| Stop in the checked plan | Arrival | Work at the stop | Load on departure |
|---|---:|---|---|
| Depot | 08:00:00 | Begin shift | Empty |
| Supplier · pickup 201 | 08:21:30 | Load for 10 minutes | 8 totes, 160 kg |
| Supermarket · delivery 202 | 08:59:54 | Unload for 7 minutes | Empty |
| Depot | 09:30:17 | End route | Empty |

Both task legs appear in `routes[0].steps` on vehicle 11. The `unassigned` list is empty. The three driven legs add up to **73.535 km** (18357 + 34210 + 20968 meters) and **1 h 13 min 17 s of driving** (1290 + 1704 + 1403 seconds). Add 17 minutes of handling and the van is away for **1 h 30 min 17 s**. These totals let you reconcile `summary.distance`, `summary.duration` and `summary.service` directly against your dispatch sheet. The example uses default driving-time cost units. To estimate a monetary route cost, enter your own vehicle rates as shown in the [vehicle walkthrough](vehicles-and-jobs.md).

**Try a smaller vehicle.** In a copy of the input, change capacity from `[12,240]` to `[7,240]` and run it again. The weight still fits, but the eighth tote has no space. Bunny returns zero routes and lists both pickup 201 and delivery 202 as unassigned. For dispatch that is **one transfer needing a larger vehicle**.
