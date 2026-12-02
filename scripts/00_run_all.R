# ==============================================================================
# Agency-level fatal OIS: run the full pipeline
# ==============================================================================
#
# Author:   Justin Nix (with Claude Code)
#
# Purpose:
#   Run scripts 01-10 (including 04b, 04c, 08b and 08c) in order, each in a fresh environment so no script can
#   depend on another's leftover objects.
#
# Inputs:   raw files described in data/README.md (the LEAIC must be
#           downloaded from ICPSR separately)
# Outputs:  data/clean/, output/ (see each script's header), and
#           output/session_info.txt (R and package versions; dated, so it
#           changes on every run)
#
# Usage (from the project root):  Rscript scripts/00_run_all.R
# Runtime: ~1 min
# ==============================================================================

library(here)

steps <- c("01_nix_long.R", "02_wapo.R", "03_fe_crosswalk.R", "04_fe.R",
           "04b_mpv.R", "04c_shr.R", "05_combine.R", "06_figures.R",
           "07_figures_trends.R", "08_sampling_frame.R", "08b_coverage_audit.R",
           "08c_draw_sample.R", "09_sample_analysis.R", "10_sample_figures.R")

for (s in steps) {
  message("== ", s)
  source(here("scripts", s), local = new.env())
}

# Record the R and package versions behind these outputs (survey and fixest
# defaults have changed across versions)
pkgs <- c("tidyverse", "here", "janitor", "digest", "scales", "fixest", "patchwork",
          "survey", "sf", "usmap", "ggrepel")
writeLines(c(paste("Pipeline run:", format(Sys.time(), "%Y-%m-%d")), R.version.string,
             sprintf("%s %s", pkgs, vapply(pkgs, \(p) if (requireNamespace(p, quietly = TRUE))
               as.character(packageVersion(p)) else "not installed", "")),
             "", capture.output(sessionInfo())),
           here("output", "session_info.txt"))
