# Bunny input and controls

The tables describe the target customer CLI. Your access policy may cap the
number of tasks, vehicles and dimensions or the effort, threads and time
available. A shipment is two task legs for size limits.

For worked examples of each field, [plan a morning distribution run](vehicles-and-jobs.md).

For paired pickups and deliveries, [build and run a shipment with a road travel matrix](shipments-and-travel-matrices.md).

## JSON input

| Section | Fields | Meaning |
|---|---|---|
| Vehicles | `id`, `description`, `profile`, `start`, `end` or `start_index`, `end_index` | Vehicle identity, travel profile and start/end locations |
| Vehicle resources | `capacity`, `skills`, `time_window`, `max_tasks`, `max_travel_time`, `max_distance` | Independent load capacities, eligibility, shift and hard route limits |
| Vehicle costs | `costs.fixed`, `costs.per_hour`, `costs.per_km`, `costs.per_hour_on_tasks`, `costs.service_in_cost` | Activation, travel and supported setup/service cost settings. Use one money unit consistently |
| Driver breaks | `breaks[].id`, `service`, `time_windows` | One stationary break per used vehicle. The input can have at most 256 task legs when breaks are present |
| Standalone jobs | `id`, `description`, `location` or `location_index`, `delivery`, `pickup`, `skills`, `priority`, `setup`, `service`, `time_windows` | A single site visit can deliver, collect, or do both |
| Paired shipments | `amount`, `skills`, `priority`, plus a `pickup` and `delivery` object | The same vehicle collects then delivers. Each leg has its own ID, location, setup, service and windows |
| Travel data | `matrices.<profile>.durations`, `matrices.<profile>.distances` | Directed square tables indexed by location. Durations in seconds, distances in meters |
| Search options | `options.quality`, `options.search_time_ms`, `options.g` | Effort, a cooperative search budget in milliseconds and a geometry request |
| Replanning | `reoptimization.routes`, `locked_prefix`, `preserve_assignments` | Start with a checked plan, lock committed stops and optionally keep original vehicle assignments |
| Plan validation | `vehicles[].steps` or CLI `--choose-eta` | Validate a supplied order and choose feasible arrival times under supported constraints |

Use one location style throughout a request. Indexed locations are zero based.
Coordinates are `[longitude, latitude]`. Use consistent units and ordering in
every capacity or demand array (for example grams, liters, totes, chilled totes).
Times and service durations are seconds on your planning timeline. Task windows
bound when setup or service can start. Maximum travel time covers driving,
while the vehicle shift also constrains work and waiting. Maximum distance and
per-km costs require matrix distances.

In route optimization, Bunny ranks plans by served priority, then the number
of assigned task legs, then modeled route cost. Check coverage before comparing
cost. Inspect `summary`, `routes[].steps` and `unassigned` in the result.

## CLI controls

| Flag | Example | What it does |
|---|---|---|
| `-i / --input` | `-i orders.json` | Read a JSON file or pass JSON via stdin |
| `-o / --output` | `-o plan.json` | Write the result to a file or read it from stdout |
| `--quality` | `--quality 10` | Set effort from 1 to 20. A higher setting can explore more alternatives |
| `-l / --limit` | `--limit 1s` | Set a cooperative deadline, subject to the customer grant |
| `-t / --threads` | `-t 4` | Set the number of parallel searches, subject to the customer grant |
| `--router`, `--router-host`, `--router-profile` | `--router osrm --router-host http://127.0.0.1:5000 --router-profile car` | Configure a routing backend for coordinate input |
| `-g / --geometry` | `-g` | Request route geometry with a configured router |
| `--cost-unit`, `--cost-scale` | `--cost-unit SAR --cost-scale 100` | Format the CLI cost display when input units are halalas. JSON cost stays in input units |
| `--serve` | `--serve 127.0.0.1:8080` | Run the local HTTP service |
| `-q / --quiet` | `--quiet` | Suppress progress, retaining errors and JSON |

The customer grant may shorten effective deadlines or cap thread count and
effort. The deadline is cooperative and wall time also includes input and
authorization work. Geometry and any extra network steps can affect end-to-end
time. Effort is not a percentage of optimality.

## Compatibility boundaries

- Use matrices keyed by profile with integer durations and distances. Custom
  cost matrices and the deprecated singular `matrix` format are rejected.
- Non-default `speed_factor` and per-vehicle-type setup/service overrides are
  rejected. Express different travel models using the supported profile matrices.
- Break `max_load` is unsupported. Reoptimization with breaks and plan mode
  with breaks or task-time costs are rejected in this release.
- Reoptimization requires a feasible incumbent. Locked stops keep their original
  vehicle, order and planning time. A frozen pickup keeps its delivery on the
  same vehicle. Plan validation and reoptimization are separate modes.
- Confirm support for your actual workload and routing provider during evaluation.
