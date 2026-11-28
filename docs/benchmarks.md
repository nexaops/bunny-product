# Dubai and Riyadh road-routing benchmarks

Date: 28 November 2026. Each city has 500 synthetic parcel orders (490
standalone jobs and 10 two-leg shipments), 511 road locations including
the depot, and 50 available vans. Every case uses the local OSRM car graph
generated from the GCC OpenStreetMap extract. Costs apply synthetic sample
rates denominated in the local currency. No live traffic or scheduled
breaks are modeled.

On an Apple M5 Pro (18 cores, 48 GiB), each thread and routing setting had
three runs at effort 20 and a one-second search budget. All 48 plans across
the two cities passed independent checks against the exact indexed
inputs and assigned all 500 orders. Table entries are medians. [Download the median results as CSV](benchmark-results.csv).

| City | Threads | Live OSRM wall | Saved matrix wall | Live modeled cost | Saved modeled cost |
|---|---:|---:|---:|---:|---:|
| Dubai | 1 | 2.398 s | 1.053 s | AED 4,728.62 | AED 4,728.62 |
| Dubai | 2 | 2.379 s | 1.060 s | AED 4,519.65 | AED 4,519.65 |
| Dubai | 4 | 2.395 s | 1.065 s | AED 4,109.49 | AED 4,109.49 |
| Dubai | 8 | 2.392 s | 1.079 s | AED 3,824.61 | AED 3,824.61 |
| Riyadh | 1 | 2.874 s | 1.088 s | SAR 4,736.69 | SAR 4,697.97 |
| Riyadh | 2 | 2.893 s | 1.059 s | SAR 4,697.97 | SAR 4,697.97 |
| Riyadh | 4 | 2.903 s | 1.093 s | SAR 4,059.92 | SAR 4,059.92 |
| Riyadh | 8 | 2.859 s | 1.085 s | SAR 3,910.96 | SAR 3,910.96 |

Live wall time includes the road-table request. Saved-matrix wall time
includes reading the matrix and running the solver. The map geometry was
fetched after optimization and is excluded from both timings. The reported
runs used the QS-4 benchmark build. Measure your licensed evaluation build
on your hardware before setting a service target. These figures do not
compare Bunny to another solver or predict savings for a live operation.

Explore the recorded [Dubai plan](https://bunny-dubai-500-shipments.nexaops.org/)
and [Riyadh plan](https://bunny-dubai-500-shipments.nexaops.org/riyadh).
Road data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).
