# ==============================================================================
# Agency-level fatal OIS: stratified random draw for the long-run comparison
# ==============================================================================
#
# Author:   Justin Nix (with Claude Code)
#
# Purpose:
#   Attach the protocol-v1.0 draw to the frame. The universe is every frame
#   agency (08_sampling_frame.R) with a usable local archive per the
#   outcome-blind NewsBank audit (08b_coverage_audit.R) as of the draw
#   (2026-11-15). Agencies serving 500,000 or more are taken with certainty.
#   The other 8 strata were sampled without replacement, 28 in all, with at
#   least 2 per stratum. The allocation was set by hand from each stratum's
#   proportional share of the usable pool and is close to, not exactly,
#   proportional (see ALLOCATION); the design weights use the allocation
#   actually drawn. Agencies already rebuilt are part of the pool and count
#   only if drawn.
#
#   The draw is FROZEN: data/protocol/sample_draw_v1.0.csv is the universe,
#   pools, allocation, and selection as drawn (commit 8a0e0e5) and governs
#   everything downstream. 08b later relabels any agency rebuilt since then as
#   "already rebuilt", so re-deriving the universe from today's audit_status
#   could change a pool and hence the draw. The draw is still re-run from the
#   seed over the frozen universe, which checks only that the seed still
#   reproduces the draw (i.e., that R's sampler and seed handling have not
#   changed): a mismatch is reported, never used. Drift in live audit status
#   is reported separately (n_drift, section 3).
#
# Inputs:
#   - output/tables/sampling_frame_coverage.csv -- frame plus audit status
#   - data/protocol/sample_draw_v1.0.csv        -- the frozen protocol draw
#
# Outputs:
#   - output/tables/sample_draw.csv -- every universe agency, with stratum,
#     pool size, allocation, selected flag, and design weight
#
# Runtime: < 5 sec
# ==============================================================================

# 0. Setup ---------------------------------------------------------------------
library(tidyverse)
library(here)

SEED <- 20261115
USABLE <- c("strong", "usable", "already rebuilt")
ALLOCATION <- c(
  "South 100-250k"     = 7,
  "West 100-250k"      = 4,
  "South 250-500k"     = 4,
  "Northeast 100-250k" = 3,
  "West 250-500k"      = 3,
  "Midwest 100-250k"   = 3,
  "Midwest 250-500k"   = 2,
  "Northeast 250-500k" = 2
)
FROZEN_PATH <- here("data", "protocol", "sample_draw_v1.0.csv")

# 1. Load ----------------------------------------------------------------------
coverage <- read_csv(here("output", "tables", "sampling_frame_coverage.csv"),
                     show_col_types = FALSE)
frozen <- read_csv(FROZEN_PATH, show_col_types = FALSE)

# 2. Universe (frozen) ---------------------------------------------------------
stopifnot(!anyDuplicated(frozen$ori), !anyDuplicated(coverage$ori),
          all(frozen$ori %in% coverage$ori),
          all(frozen$audit_status_at_draw %in% USABLE),
          sum(frozen$selected) == 56,
          # the design columns come only from the frozen file
          !any(c("pool_n", "alloc_n", "selected", "design_weight", "audit_status_at_draw") %in%
                 names(coverage)))
universe <- coverage |>
  inner_join(frozen |> select(ori, stratum_at_draw = stratum, audit_status_at_draw), by = "ori") |>
  arrange(stratum, ori)
stopifnot(nrow(universe) == nrow(frozen), all(universe$stratum == universe$stratum_at_draw))
universe <- universe |> select(-stratum_at_draw)

pools <- frozen |> filter(stratum != "certainty") |> distinct(stratum, pool_n)
stopifnot(setequal(pools$stratum, names(ALLOCATION)),
          sum(ALLOCATION) == 28,
          all(ALLOCATION[pools$stratum] <= pools$pool_n),
          all(frozen$alloc_n[frozen$stratum != "certainty"] ==
                ALLOCATION[frozen$stratum[frozen$stratum != "certainty"]]))

# 3. Re-run the draw: checks that the seed reproduces it ------------------------
set.seed(SEED)
redrawn <- map(names(ALLOCATION), \(s) {
  ids <- universe$ori[universe$stratum == s]
  sample(ids, ALLOCATION[[s]])
}) |> unlist()
frozen_drawn <- frozen$ori[frozen$selected & frozen$stratum != "certainty"]
if (!setequal(redrawn, frozen_drawn)) {
  warning("08c: re-running the draw from the seed no longer reproduces the frozen ",
          "protocol-v1.0 draw; the frozen draw is used.", call. = FALSE)
}
# Live audit_status may drift from the draw (agencies rebuilt since); report it
n_drift <- sum(!universe$audit_status %in% USABLE)
if (n_drift > 0) {
  warning(sprintf("08c: %d frozen-universe agencies no longer carry a usable audit status",
                  n_drift), call. = FALSE)
}

sample_draw <- universe |>
  left_join(frozen |> select(ori, pool_n, alloc_n, selected, design_weight), by = "ori")

message(sprintf("08c: %d certainty + %d sampled agencies (frozen protocol-v1.0 draw; %d sampled ones rebuilt before the draw)",
                sum(sample_draw$stratum == "certainty"), length(frozen_drawn),
                sum(sample_draw$selected & sample_draw$stratum != "certainty" &
                      sample_draw$audit_status_at_draw == "already rebuilt")))

# 4. Export --------------------------------------------------------------------
write_csv(sample_draw, here("output", "tables", "sample_draw.csv"))
