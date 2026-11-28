# The OSRM request lists depot, supplier, store, in that order.
def checked_matrix:
  if type == "array" and length == 3 and
     all(.[]; type == "array" and length == 3 and
              all(.[]; type == "number" and . >= 0))
  then map(map(round))
  else error("Expected a reachable numeric 3 x 3 road table")
  end;

($table[0] | if .code == "Ok" then . else error("OSRM table failed") end) as $road
| .matrices = {car: {durations: ($road.durations | checked_matrix),
                     distances: ($road.distances | checked_matrix)}}
| .vehicles[0] |= (del(.start, .end) + {start_index: 0, end_index: 0})
| .shipments[0].pickup |= (del(.location) + {location_index: 1})
| .shipments[0].delivery |= (del(.location) + {location_index: 2})
