# From three map pins to a Bunny dispatch plan

You have the depot pin, the supplier’s loading entrance and the supermarket’s receiving entrance. OSRM uses the road network to estimate how long a van would drive between each pair and how far it would travel. Bunny combines those estimates with the van’s shift, load capacity and the two appointments to plan the transfer.

This is the same [eight-tote dairy transfer](shipments-and-travel-matrices.md). The order is fictional. The checked example uses the Dubai road network with a car profile and traffic-free estimates. Use the entrances a driver can actually reach when substituting your own sites.

[Explore the interactive Dubai transfer map with pickup and delivery times](https://bunny-dubai-500-shipments.nexaops.org/transfer).

## 1. Start with coordinates

[Download the coordinate input](../examples/supplier-to-store-coordinates.json?raw=true) beside your [activated Bunny executable](../distribution/ACTIVATION.md). It already contains the shipment and vehicle. These are its three distinct locations in **longitude, latitude** order.

| Position in the road table | Site | Longitude | Latitude | Field in the request |
|---|---|---:|---:|---|
| 0 | Depot | 55.2414 | 25.1447 | Vehicle `start` and `end` |
| 1 | Supplier | 55.321504 | 25.259475 | Shipment `pickup.location` |
| 2 | Supermarket | 55.139886 | 25.039453 | Shipment `delivery.location` |

Use an OSRM endpoint with road coverage for Dubai. If you have one already, substitute its base URL for `http://127.0.0.1:5500` below. To run your own, see [local OSRM setup](#local-osrm-setup). The commands use a macOS, Linux or WSL shell.

## 2. Let Bunny fetch the road table and plan the transfer

From the folder containing Bunny and the downloaded input, run:

```sh
./bunny -i supplier-to-store-coordinates.json -o live-plan.json \
  --router osrm --router-host http://127.0.0.1:5500 --router-profile car \
  --quality 10 --limit 1s -t 2
```

Bunny reports **Fetching road matrices** before optimizing the route. Open `live-plan.json` to find vehicle 11, pickup 201 and delivery 202 in stop order. This is the shortest path from coordinates to a dispatch plan. The next steps show where the numbers came from and how to reuse them.

## 3. Inspect what OSRM returns

With `curl` and `jq` installed, request the same three sites in **depot, supplier, store** order. Keep the URL quoted. The semicolons separate locations. The two annotations request seconds and meters together.

```sh
curl -fsS 'http://127.0.0.1:5500/table/v1/driving/55.2414,25.1447;55.321504,25.259475;55.139886,25.039453?annotations=duration,distance' -o road-table.json
jq '{code, durations, distances}' road-table.json
```

Look for `"code": "Ok"` and two three-by-three tables. Each row is the **origin**, each column the **destination**. On the checked graph, the supplier-to-store cell at `[1][2]` was **1704.1 seconds and 34209.7 meters**. The return direction at `[2][1]` was **1919 seconds and 35395.1 meters**. Use each direction as returned. OSRM’s `sources` and `destinations` also show the road positions it matched to your pins. [OSRM Table service reference](https://project-osrm.org/docs/v5.24.0/api/#table-service)

If a cell is `null`, OSRM could not find a driveable connection. Check the graph’s coverage and the site entrances before planning. Filling a missing journey with zero would make it appear instantaneous.

## 4. Save the table in a Bunny input and rerun it

[Download the example conversion file](../examples/supplier-to-store-matrix.jq?raw=true) into the same folder. It checks that both tables have three reachable sites, rounds to whole seconds and meters, and writes the arrays under `matrices.car`. It replaces the coordinate fields with indices 0, 1 and 2 while preserving the shipment’s handling times, windows and vehicle limits.

```sh
jq --slurpfile table road-table.json -f supplier-to-store-matrix.jq \
  supplier-to-store-coordinates.json > transfer-with-matrix.json &&
./bunny -i transfer-with-matrix.json -o saved-plan.json --quality 10 --limit 1s -t 2
```

The replay reads the saved table without contacting OSRM. The licensed CLI still checks customer access online. This converter is specific to the three positions above. When you change the pins, regenerate the road table from the new coordinates in the same order. If you add sites or change their order, update all corresponding indices.

## 5. Compare the two plans

```sh
jq '.summary | {routes, unassigned, distance, duration, service}' live-plan.json saved-plan.json
```

On the tested Dubai graph both modes served the entire shipment with **one vehicle, zero unassigned legs, 73,535 meters driven, 4,397 seconds driving and 1,020 seconds handling**. Both schedules returned the van at **09:30:17** after an 08:00 departure. The converted request also matched the [published saved-matrix example](../examples/supplier-to-store.json). Rebuilding from a newer map or using a different vehicle profile can change the road estimates.

## Local OSRM setup

With Docker running, use a new folder and a GCC road extract that covers Dubai. The download and graph preparation are one-time steps and require disk space for both the extract and the processed graph. Run these shell commands in order, continuing after each succeeds.

```sh
mkdir -p dubai-osrm
data="$PWD/dubai-osrm"
image=ghcr.io/project-osrm/osrm-backend@sha256:e1929ae2818226284d7ef007329098a30851c11528ab3712bc9c8d68da78278b
curl -fL --retry 2 'https://download.geofabrik.de/asia/gcc-states-latest.osm.pbf' -o "$data/gcc.osm.pbf"
docker run --rm -v "$data:/data" "$image" osrm-extract -p /opt/car.lua /data/gcc.osm.pbf
docker run --rm -v "$data:/data" "$image" osrm-partition /data/gcc.osrm
docker run --rm -v "$data:/data" "$image" osrm-customize /data/gcc.osrm
docker run -d --name bunny-dubai-router -p 127.0.0.1:5500:5000 \
  -v "$data:/data:ro" "$image" osrm-routed --algorithm mld /data/gcc.osrm
```

Use the Table request in step 3 to check readiness. To stop or restart this container later, use `docker stop bunny-dubai-router` or `docker start bunny-dubai-router`. Road data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). [OSRM project and Docker instructions](https://github.com/Project-OSRM/osrm-backend)
