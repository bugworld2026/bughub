# Bugworld transition table — Lunar New Year new moons, to microseconds

Computed 2026-12-16 with Skyfield 1.55 `almanac.moon_phases` (phase 0 =
new moon, ecliptic conjunction) over JPL DE440s (`de440s.bsp`), UTC via
Skyfield timescale (TT -> UTC with its ΔT model). Transition instant =
the new moon instant itself (Dbug). Lunar New Year date is determined by
the Beijing calendar date of the new moon; e.g. the 2030 new moon
2030-02-02T16:07 UTC is 2030-02-03 00:07 in Beijing.

| Into Bugworld | Transition instant (UTC) | Beijing |
|---|---|---|
| 2027 | 2027-02-06T15:56:07.253204Z | 2027-02-06 23:56 |
| 2028 | 2028-01-26T15:12:31.044744Z | 2028-01-26 23:12 |
| 2029 | 2029-02-13T10:31:31.675719Z | 2029-02-13 18:31 |
| 2030 | 2030-02-02T16:07:31.715394Z | 2030-02-03 00:07 |
| 2031 | 2031-01-23T04:31:01.021972Z | 2031-01-23 12:31 |
| 2032 | 2032-02-11T06:24:16.960850Z | 2032-02-11 14:24 |

Verification: the 2027 computation here gave 2027-02-06T15:56:07.253406Z,
202 microseconds after Dbug's canonical 2027-02-06T15:56:07.253204Z —
the same instant to within ΔT-model/timescale-version differences. The
canonical Dbug value is kept for 2027 in the script table; the rest are
as computed above.

Caveats: microsecond digits are model precision, not physical accuracy.
UTC conversion depends on ΔT (TT-UTC), which for future years is a
prediction (Earth rotation); leap seconds after the timescale's table
would also shift UTC labelling. The TT instants are the stable part.
Orchestrator port ending follows the Bugworld year (26, 27, 28, ...);
cells lease only endings 40-99 partly because year endings through
2031 are reserved.
