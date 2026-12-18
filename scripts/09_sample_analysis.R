# ==============================================================================
# Agency-level fatal OIS: pre-registered analysis of the protocol-v1.0 sample
# ==============================================================================
#
# Author:   Justin Nix (with Claude Code)
# Source:   Protocol v1.0, section 7 (manuscript/protocol/protocol.md;
#           doi:10.5281/zenodo.24248721)
#
# Purpose:
#   Compare, within the same agencies, the people shot and killed by on-duty
#   officers before 1995 with those killed in 2015-2025, for the 56 agencies
#   of the protocol-v1.0 draw (28 certainty, 28 sampled from 8 strata).
#   - Entry rule: at least 5 exposure-years in each era. Recall rule: an
#     agency below 70% recall is a non-respondent (LASD is the approved
#     exception). Agencies that fail either rule are reweighted away
#     within their stratum.
#   - Two estimands, in counts and in rates per 100,000. Population is the
#     SHR median over 1985-94 and 2015-24; an early era that reaches back
#     before 1985 (existing series only) still uses the 1985-94 population.
#     The estimands:
#     the pooled ratio (design-weighted Poisson with agency fixed effects)
#     and the typical-agency ratio (design-weighted mean of agency log rate
#     ratios).
#   - Per-agency exact Poisson tests, the representativeness of the usable
#     universe, the pre-registered sensitivity runs, and the SHR's undercount
#     by era (RQ3).
#
# Inputs:
#   - output/tables/era_series.csv             -- 07: the series behind the era
#     comparison (agency-years plus period totals, with exposure)
#   - output/tables/sample_draw.csv            -- 08c: design and weights
#   - output/tables/sampling_frame_coverage.csv -- 08b: frame plus audit status
#   - output/agency_year_panel.csv             -- 05: slugs, WaPo, FE, SHR
#   - data/historical/recall_checks.csv        -- recall per drawn agency
#   - data/historical/historical_ois_evidence.csv -- to find paper-stated years
#   - data/clean/wapo_agency_oris.csv          -- 02: ORI groups
#   - data/clean/shr_agency_year.csv           -- 04c: SHR killings by ORI-year
#   - data/historical/early_cases.csv          -- case-level early newspaper deaths
#     (counted and excluded), for the capture-recapture check
#   - data/raw/shr/shr_1976_2024.rds           -- population served (not
#     redistributed, see data/README.md)
#   - data/raw/35158-0001-Data.rda             -- LEAIC 2012 population, used
#     only where SHR has no 2015-24 population (not redistributed)
#
# Outputs (output/tables/):
#   - sample_agencies.csv          -- one row per drawn agency: status, weight,
#     counts, populations, log ratios, exact tests
#   - sample_estimates.csv         -- main estimates and every sensitivity run
#   - sample_representativeness.csv, sample_representativeness_region.csv
#   - sample_shr_undercount.csv    -- RQ3
#   - sample_certainty_unusable.csv -- the 11 certainty agencies without an archive
#   - sample_paper_stated_years.csv -- agency-years treated as paper-stated
#   - sample_attrition.csv         -- drawn, entered, and excluded by stratum
#   - sample_summary.csv           -- every number quoted from this script
#   - sample_homicide_check.csv    -- deaths per SHR homicide by era (not pre-registered)
#   - sample_capture_recapture.csv -- two-list estimates by agency (not pre-registered)
#   - sample_capture_recapture_matches.csv -- each SHR victim's match decision
#   - sample_ratio_of_sums.csv     -- ratio of design-weighted sums of deaths per
#     year, beside the Poisson pooled ratio (not pre-registered)
#   - sample_undercount_stress.csv -- estimates with missed early deaths added,
#     or a common early recall applied, plus the tipping point (not pre-registered)
#   - sample_tipping_points.csv -- typical-agency tipping points under three
#     error models for missed early deaths (not pre-registered)
#   - sample_recent_sources.csv    -- hand-built vs. WaPo recent counts by agency
#
# Also reads (2026-12-02): data/raw/wapo/fatal-police-shootings-data.csv (for
# multi-agency crediting) and data/crosswalks/nix_nonwapo_sources.csv.
#
# Runtime: ~1 min (reading the SHR .rds)
# ==============================================================================

# 0. Setup ---------------------------------------------------------------------
library(tidyverse)
library(here)
library(survey)
library(fixest)
source(here("scripts", "functions.R"))

tab_dir <- here("output", "tables")
dir.create(tab_dir, recursive = TRUE, showWarnings = FALSE)

SHR_PATH         <- here("data", "raw", "shr", "shr_1976_2024.rds")
SHR_SHA256       <- "fa7569f31451cec5703e0031b89931ac73bd38d5fc127b4f19e4199fc0454c4a"
LEAIC_PATH       <- here("data", "raw", "35158-0001-Data.rda")
LEAIC_SHA256     <- "5393f91e09f1d005b73f0a39a16520cf400f11092c8303ad46224d165b5cf0d8"
WAPO_PATH        <- here("data", "raw", "wapo", "fatal-police-shootings-data.csv")
NONWAPO_PATH     <- here("data", "crosswalks", "nix_nonwapo_sources.csv")
STRESS_ADD       <- c(0.5, 1, 1.5, 2, 3)   # missed early deaths added to every agency
STRESS_RECALL    <- c(0.9, 0.8, 0.7)       # early recall applied to every agency
TIP_MAX          <- 5                      # tipping-point search: most deaths added per agency
TIP_TOL          <- 1e-4
EARLY_ERA        <- 1970:1994   # years before 1985 come only from existing series
RECENT_ERA       <- 2015:2025
POP_EARLY_YEARS  <- 1985:1994
POP_RECENT_YEARS <- 2015:2024   # SHR ends in 2024
MIN_ERA_YEARS    <- 5           # protocol section 7
RECALL_MIN       <- 0.70        # protocol section 6
CHANGE_ALPHA     <- 0.05
CONTINUITY       <- 0.5         # added to each era's count in the typical-agency ratio
N_LARGEST        <- 4           # sensitivity: drop the four largest departments
PER              <- 1e5
CI_Q             <- 1 - CHANGE_ALPHA / 2   # two-sided 95% intervals
CHECK_TOL        <- 1e-6        # survey vs. fixest point estimates
WAPO_YEARS       <- 2015:2024   # representativeness: WaPo's full years
FE_YEARS         <- 2000:2021   # Fatal Encounters' coverage
N_EXTRA          <- 21          # protocol: 20 rebuilt before the protocol, not drawn;
                                # plus Lansing (MI), added Dec. 2026 (results.md, departure 10)
USABLE           <- c("strong", "usable", "already rebuilt")  # as in 08c
MURDER_TYPES     <- c("murder and nonnegligent manslaughter", "murder and non-negligent manslaughter")
HOMICIDE_LAST    <- 2020        # deaths-per-homicide check: before the FBI's NIBRS switch
POLICE_CIRC      <- "felon killed by police"   # as in 04c
FIREARMS         <- c("handgun", "rifle", "shotgun", "other firearm", "firearm (type not stated)")
MATCH_MONTH_TOL  <- 1           # capture-recapture: months apart a newspaper case and an SHR victim may be
MATCH_AGE_TOL    <- 2           # capture-recapture: years of age apart
# Census resident population (decennial counts), the denominators for the share
# of U.S. residents the population agencies serve; each sits near its era's middle
US_POP_1990      <- 248709873
US_POP_2020      <- 331449281
# Recall statuses with no recall value that still count as respondents:
# no FE cases to test, or a department/paper-stated series with no recall run
RECALL_NA_OK     <- c("not measurable", "not applicable")

# Below 70% recall but entered by an approved deviation (protocol section 8)
RECALL_DEVIATIONS <- c(
  "CA01900" = "LASD: entered on the Daily News period total plus Bobb (JN, 2026-11-15)"
)
# Frame ORI -> panel agency where the WaPo ORI groups do not link them
PANEL_ID_OVERRIDES <- c(
  "KY05602" = "KY05680"   # Louisville PD: series summed into Louisville Metro (JN, 2026-11-26)
)
# Series that sum predecessor agencies: early-era population sums them too
POP_PREDECESSORS <- list(
  "KY05680" = c("KY05601", "KY05602")   # Jefferson County PD + Louisville PD
)
# Paper-stated years the evidence text rule below does not catch
PAPER_STATED_EXTRA <- tribble(
  ~slug,            ~year,
  "chicago_il",     1992L,   # spokesman's count (memory: paper-stated department counts)
  "los_angeles_ca", 1993L,   # Use of Force Review Section figures printed in the Daily News
  "los_angeles_ca", 1994L
)

options(survey.lonely.psu = "adjust")

era_of <- function(year) case_when(year %in% EARLY_ERA ~ "early",
                                   year %in% RECENT_ERA ~ "recent")

# 1. Load ----------------------------------------------------------------------
if (!file.exists(SHR_PATH)) {
  stop("SHR file not found at data/raw/shr/shr_1976_2024.rds. ",
       "See data/README.md for where to download it.")
}
check_sha256(SHR_PATH, SHR_SHA256, strict = FALSE)
shr_raw <- readRDS(SHR_PATH)

draw <- read_csv(file.path(tab_dir, "sample_draw.csv"), show_col_types = FALSE)
coverage <- read_csv(file.path(tab_dir, "sampling_frame_coverage.csv"), show_col_types = FALSE)
long_panel <- read_csv(file.path(tab_dir, "then_vs_now.csv"), show_col_types = FALSE)
series <- read_csv(file.path(tab_dir, "era_series.csv"), show_col_types = FALSE,
                   col_types = cols(era = col_character(), src = col_character()))
panel <- read_csv(here("output", "agency_year_panel.csv"), show_col_types = FALSE)
recall <- read_csv(here("data", "historical", "recall_checks.csv"), show_col_types = FALSE)
evidence <- read_csv(here("data", "historical", "historical_ois_evidence.csv"),
                     col_types = cols(.default = col_character()))
wapo_groups <- read_csv(here("data", "clean", "wapo_agency_oris.csv"),
                        col_types = cols(.default = "c")) |>
  distinct(ori7, primary_ori7)
shr_counts <- read_csv(here("data", "clean", "shr_agency_year.csv"), show_col_types = FALSE)
# Case-level list of the early newspaper rebuilds (counted and excluded deaths),
# extracted from the rebuild notes for the capture-recapture check
early_cases <- read_csv(here("data", "historical", "early_cases.csv"),
                        col_types = cols(year = "i", month = "i", day = "i", age = "i",
                                         .default = "c"))
if (!file.exists(LEAIC_PATH)) {
  stop("LEAIC file not found at data/raw/35158-0001-Data.rda. ",
       "See data/README.md for where to download it.")
}
check_sha256(LEAIC_PATH, LEAIC_SHA256, strict = FALSE)
leaic_env <- new.env()
load(LEAIC_PATH, envir = leaic_env)
leaic <- get(ls(leaic_env)[1], envir = leaic_env) |>
  as_tibble() |>
  transmute(ori7 = toupper(str_squish(as.character(ORI7))), leaic_pop = as.numeric(U_TPOP)) |>
  filter(leaic_pop > 0) |>
  group_by(ori7) |>
  summarise(leaic_pop = max(leaic_pop), .groups = "drop")

# 2. Clean ---------------------------------------------------------------------
# 2a. Frame ORI -> panel agency_id (the WaPo primary ORI, or an override)
frame_ids <- coverage |>
  distinct(ori) |>
  left_join(wapo_groups, by = c("ori" = "ori7")) |>
  mutate(agency_id = coalesce(unname(PANEL_ID_OVERRIDES[ori]), primary_ori7, ori)) |>
  select(ori, agency_id)
stopifnot(!anyDuplicated(frame_ids$ori), !anyDuplicated(frame_ids$agency_id))

# 2b. Population served, per era. SHR has one row per homicide record, so
# collapse to one value per ORI-year. An agency's series may sit under any ORI
# in its WaPo group (Providence: RI00400 in the panel, RI00409 in SHR), so take
# the largest population the group reports each year, then the era median.
shr_pop <- shr_raw |>
  mutate(ori = toupper(str_squish(ori))) |>
  filter(year %in% c(POP_EARLY_YEARS, POP_RECENT_YEARS), !is.na(population), population > 0) |>
  group_by(ori, year) |>
  summarise(pop = max(population), .groups = "drop")

# 2b'. SHR murder victims per ORI-year, for the deaths-per-homicide check (not
# pre-registered; added 2026-11-27). Exact duplicate records are dropped as in
# 04c. Only agency-years with at least one SHR record appear: a year an agency
# filed with no homicides at all leaves no record and drops out of the check.
shr_murders <- shr_raw |>
  distinct() |>
  mutate(ori = toupper(str_squish(ori)), year = as.integer(year),
         murder = str_to_lower(str_squish(as.character(homicide_type))) %in% MURDER_TYPES,
         people = 1L + coalesce(as.integer(additional_victim_count), 0L)) |>
  group_by(ori, year) |>
  summarise(murders = sum(people[murder]), .groups = "drop")

# 2b''. SHR police-killing victims, one row per person, for the capture-recapture
# check (not pre-registered; added 2026-11-27). Same definition as 04c: an
# offender slot with the police circumstance and a firearm.
circ_cols <- paste0("offender_", 1:11, "_circumstance")
weapon_cols <- paste0("offender_", 1:11, "_weapon")
norm_code <- function(x) str_to_lower(str_squish(as.character(x)))
shr_pk <- shr_raw |> distinct()
police_gun <- Reduce(`|`, map2(circ_cols, weapon_cols, \(cc, wc)
  norm_code(shr_pk[[cc]]) %in% POLICE_CIRC & norm_code(shr_pk[[wc]]) %in% FIREARMS))
shr_pk <- shr_pk[police_gun, ] |>
  mutate(ori = toupper(str_squish(ori)), year = as.integer(year),
         month = match(norm_code(month_of_offense), str_to_lower(month.name)),
         people = 1L + coalesce(as.integer(additional_victim_count), 0L),
         rec = row_number())
shr_victims <- map_dfr(1:max(shr_pk$people), \(k) shr_pk |>
  filter(people >= k) |>
  transmute(ori, year, month, rec, k = k,
            age = suppressWarnings(as.integer(.data[[paste0("victim_", k, "_age")]])),
            sex = recode(norm_code(.data[[paste0("victim_", k, "_sex")]]),
                         male = "M", female = "F", .default = NA_character_)))
rm(shr_pk, police_gun, shr_raw)
# SHR codes age as a number of years (unknown -> NA after coercion); 99 means
# "99 or older", never "unknown"
stopifnot(all(shr_victims$age %in% c(NA, 0:99)))

# Agencies needing a population: the frame, plus the long-panel agencies
# outside it (the "adding the earlier rebuilds" sensitivity run)
pop_ids <- union(frame_ids$agency_id, long_panel$agency_id)
# The agency's own ORIs (panel ID, frame ORI) come first; other ORIs in its
# WaPo group fill only years the agency's own ORIs did not file, so a larger
# jurisdiction in the same group can't inflate the denominator
pop_members <- bind_rows(
  frame_ids |> transmute(agency_id, member = ori, own = TRUE),
  tibble(agency_id = pop_ids, member = pop_ids, own = TRUE),
  wapo_groups |> transmute(agency_id = primary_ori7, member = ori7, own = FALSE)
) |>
  filter(agency_id %in% pop_ids) |>
  arrange(desc(own)) |>
  distinct(agency_id, member, .keep_all = TRUE)

group_pop <- pop_members |>
  # many-to-many by design: an ORI files many years, and a frame ORI can sit
  # in its own group as well as a merged agency's (Louisville PD)
  inner_join(shr_pop, by = c("member" = "ori"), relationship = "many-to-many") |>
  group_by(agency_id, year) |>
  summarise(pop = if (any(own)) max(pop[own]) else max(pop), .groups = "drop")
# Merged agencies: sum the predecessors, and only in years all of them filed
pred_pop <- enframe(POP_PREDECESSORS, name = "agency_id", value = "member") |>
  unnest(member) |>
  inner_join(shr_pop |> filter(year %in% POP_EARLY_YEARS), by = c("member" = "ori")) |>
  group_by(agency_id, year) |>
  summarise(pop = sum(pop), n = n(), .groups = "drop") |>
  filter(n == lengths(POP_PREDECESSORS)[agency_id]) |>
  select(-n)

era_pop <- bind_rows(
  group_pop |> filter(year %in% POP_EARLY_YEARS, !agency_id %in% names(POP_PREDECESSORS)),
  pred_pop,
  group_pop |> filter(year %in% POP_RECENT_YEARS)
) |>
  mutate(era = era_of(year)) |>
  group_by(agency_id, era) |>
  summarise(pop = median(pop), pop_years = n(), .groups = "drop") |>
  pivot_wider(names_from = era, values_from = c(pop, pop_years))

# Where SHR has no 2015-24 population (Volusia SO: Florida files no SHR),
# fall back to the LEAIC 2012 population of the agency's ORIs
leaic_group <- pop_members |>
  inner_join(leaic, by = c("member" = "ori7")) |>
  group_by(agency_id) |>
  summarise(leaic_pop = max(leaic_pop), .groups = "drop")
agency_pop <- tibble(agency_id = pop_ids) |>
  left_join(era_pop, by = "agency_id") |>
  left_join(leaic_group, by = "agency_id") |>
  mutate(pop_recent_source = case_when(!is.na(pop_recent) ~ "SHR 2015-24 median",
                                       !is.na(leaic_pop) ~ "LEAIC 2012"),
         pop_recent = coalesce(pop_recent, leaic_pop)) |>
  select(agency_id, pop_early, pop_years_early, pop_recent, pop_years_recent, pop_recent_source)

# Murders per agency-year (deaths-per-homicide check): the agency's own ORIs
# only, taking the largest filing in a year, so a larger jurisdiction in its
# WaPo group can't inflate the denominator. A merged agency's early years sum
# its predecessors, only in years all of them filed.
pred_members <- enframe(POP_PREDECESSORS, name = "agency_id", value = "member") |>
  unnest(member)
agency_murders <- bind_rows(
  pop_members |>
    filter(own) |>
    inner_join(shr_murders, by = c("member" = "ori"), relationship = "many-to-many") |>
    filter(!(agency_id %in% names(POP_PREDECESSORS) & year %in% EARLY_ERA)) |>
    group_by(agency_id, year) |>
    summarise(murders = max(murders), .groups = "drop"),
  pred_members |>
    inner_join(shr_murders |> filter(year %in% EARLY_ERA), by = c("member" = "ori")) |>
    group_by(agency_id, year) |>
    summarise(murders = sum(murders), n = n(), .groups = "drop") |>
    filter(n == lengths(POP_PREDECESSORS)[agency_id]) |>
    select(-n)
)
stopifnot(!anyDuplicated(agency_murders[c("agency_id", "year")]))

# 2c. Paper-stated years: an evidence row used in the panel whose note opens
# "Paper-stated", or whose scope says the series is paper-stated and not
# case-by-case, plus the listed extras. Period totals built from a paper's
# stated total (LASD) count as paper-stated too.
paper_rows <- evidence |>
  filter(str_to_lower(str_squish(use_in_panel)) == "yes") |>
  mutate(year = as.integer(year),
         by_note = str_detect(note, regex("^\\s*paper[- ]stated", ignore_case = TRUE)),
         by_scope = str_detect(scope, regex("\\(paper-stated", ignore_case = TRUE)) &
           !str_detect(scope, regex("case-by-case", ignore_case = TRUE))) |>
  filter(by_note | by_scope) |>
  transmute(slug, year, rule = if_else(by_note, "note", "scope")) |>
  bind_rows(PAPER_STATED_EXTRA |> mutate(rule = "listed")) |>
  mutate(slug_key = str_to_upper(str_squish(slug))) |>
  distinct(slug_key, year, .keep_all = TRUE)
slug_years <- panel |>
  filter(!is.na(slugs)) |>
  distinct(agency_id, year, slugs) |>
  separate_longer_delim(slugs, ";") |>
  mutate(slug_key = str_to_upper(str_squish(slugs)))
paper_stated <- paper_rows |>
  inner_join(slug_years, by = c("slug_key", "year")) |>
  distinct(agency_id, year, slug, rule)
# Every paper-stated slug-year lands on exactly one panel agency-year
stopifnot(nrow(anti_join(paper_rows, paper_stated, by = c("slug", "year"))) == 0,
          !anyDuplicated(paper_stated[c("agency_id", "year")]))
paper_periods <- recall |>
  filter(str_detect(pre_source_type, "paper-stated period total")) |>
  left_join(frame_ids, by = "ori") |>
  pull(agency_id)

# 2d. The era series, with the paper-stated flag
series <- series |>
  mutate(era = coalesce(era, era_of(year))) |>
  filter(!is.na(era)) |>
  left_join(paper_stated |> distinct(agency_id, year) |> mutate(paper = TRUE),
            by = c("agency_id", "year")) |>
  mutate(paper = coalesce(paper, FALSE) |
           (src == "period total" & agency_id %in% paper_periods))

# 3. Sample --------------------------------------------------------------------
drawn <- draw |>
  filter(selected) |>
  left_join(frame_ids, by = "ori") |>
  left_join(recall |> select(ori, recall, recall_status = status), by = "ori") |>
  left_join(agency_pop, by = "agency_id") |>
  mutate(respondent = (is.na(recall) & recall_status %in% RECALL_NA_OK) |
           (!is.na(recall) & recall >= RECALL_MIN) | ori %in% names(RECALL_DEVIATIONS),
         label = city_label(agency_name, state_abb))
# A missing recall must carry a status that explains it, never a silent pass
stopifnot(nrow(drawn) == 56, !anyNA(drawn$recall_status),
          all(drawn$recall_status[is.na(drawn$recall)] %in% RECALL_NA_OK),
          all(drawn$agency_id %in% series$agency_id),
          all(names(RECALL_DEVIATIONS) %in% drawn$ori))

# The 20 agencies rebuilt before the protocol that the draw did not select,
# plus Lansing (MI), added from OpenPoliceData in Dec. 2026 (a departure);
# they enter only the sensitivity run that adds them, each with weight 1.
# The 17 inside the frame are also counted in their strata's pools, so that
# run counts them twice by construction (it is a convenience-sample check).
extra <- long_panel |>
  filter(!agency_id %in% drawn$agency_id) |>
  select(agency_id, agency_name, state) |>
  left_join(coverage |> left_join(frame_ids, by = "ori") |>
              select(agency_id, ori, pop_median_1985_94), by = "agency_id") |>
  left_join(agency_pop, by = "agency_id") |>
  mutate(stratum = "not drawn (pre-protocol)", pool_n = NA_real_, design_weight = 1,
         respondent = TRUE, label = city_label(agency_name, state))
stopifnot(nrow(extra) == N_EXTRA)

#' Collapse an agency-year series to one row per agency with both eras, apply
#' the entry rule, and adjust the weights. Sampled strata are reweighted to
#' their usable pool over the agencies that enter; certainty and non-drawn
#' agencies keep weight 1.
#' @param rows era-series rows (y, exposure, era) for the agencies in `agencies`
#' @param agencies one row per agency: agency_id, stratum, pool_n,
#'   design_weight, respondent, pop_early, pop_recent, label
#' @return the agencies with deaths/years by era, `status`, and weight `w`
build_wide <- function(rows, agencies) {
  eras <- rows |>
    group_by(agency_id, era) |>
    summarise(deaths = sum(y), years = sum(exposure),
              first = min(coalesce(year, year_first)), last = max(coalesce(year, year_last)),
              .groups = "drop") |>
    pivot_wider(names_from = era, values_from = c(deaths, years, first, last))
  agencies |>
    left_join(eras, by = "agency_id") |>
    mutate(across(c(years_early, years_recent), \(x) coalesce(x, 0)),
           status = case_when(!respondent ~ "non-respondent (recall below 70%)",
                              years_early < MIN_ERA_YEARS ~ "fewer than 5 years before 1995",
                              years_recent < MIN_ERA_YEARS ~ "fewer than 5 years since 2015",
                              TRUE ~ "entered")) |>
    group_by(stratum) |>
    mutate(n_entered = sum(status == "entered"),
           w = case_when(status != "entered" ~ NA_real_,
                         stratum == "certainty" | is.na(pool_n) ~ 1,
                         TRUE ~ pool_n / n_entered)) |>
    ungroup()
}

agency_cols <- c("agency_id", "ori", "label", "stratum", "pool_n", "design_weight",
                 "respondent", "pop_median_1985_94", "pop_early", "pop_recent")
main_wide <- build_wide(series |> filter(agency_id %in% drawn$agency_id),
                        drawn |> select(all_of(agency_cols)))
entered <- main_wide |> filter(status == "entered")

# Every sampled stratum keeps at least two agencies, and the adjusted weights
# still add up to each stratum's usable pool
sampled_check <- entered |>
  filter(stratum != "certainty") |>
  group_by(stratum) |>
  summarise(n = n(), w_sum = sum(w), pool = first(pool_n), .groups = "drop")
stopifnot(all(sampled_check$n >= 2), all(abs(sampled_check$w_sum - sampled_check$pool) < 1e-9),
          !anyNA(entered$pop_early), !anyNA(entered$pop_recent))

# 4. Estimation ----------------------------------------------------------------
#' Add the design columns: fpc_n is each stratum's population size (the usable
#' pool for sampled strata; for certainty and non-drawn agencies, the agencies
#' themselves, so n = N), and `informative` marks agencies with any death.
add_design_cols <- function(wide) {
  wide |>
    group_by(stratum) |>
    mutate(fpc_n = if_else(stratum == "certainty" | is.na(pool_n), as.numeric(n()), pool_n)) |>
    ungroup() |>
    mutate(informative = deaths_early + deaths_recent > 0)
}

#' Design degrees of freedom: clusters minus strata, over every agency in the
#' design (not only those a domain keeps). Under the finite-population
#' correction the certainty and non-drawn strata are censuses and add no
#' variance, so only the sampled strata count.
design_df <- function(wide, fpc = FALSE) {
  if (fpc) wide <- wide |> filter(stratum != "certainty", !is.na(pool_n))
  sum(count(wide, stratum)$n - 1)
}

#' Pooled ratio: design-weighted quasi-Poisson with agency fixed effects on
#' agency-era totals (the same estimate as on agency-years, since agency and
#' era totals are sufficient). Variance by linearization, clustered on agency
#' within strata; CI from t on the design df. All-zero agencies carry no
#' information about the ratio, so the fit runs over the domain of agencies
#' with any death; as in fit_typical, they stay in the design (with zero
#' scores) so the stratum variances and the df count them.
#'
#' With unequal era lengths this is NOT the ratio of design-weighted sums of
#' deaths per year (see fit_sums): it weights each agency's ratio by roughly
#' w * y0 * T1 / (T0 + exp(b) * T1), which grows with the early era's length.
#' @param rate TRUE for deaths per 100,000 (population in the offset)
#' @param fpc TRUE to treat each stratum as sampled without replacement from
#'   its pool (certainty agencies then contribute no variance)
#' @return tibble(estimand, measure, agencies, est, ci_lo, ci_hi, df)
fit_pooled <- function(wide, rate = FALSE, fpc = FALSE) {
  if (rate) wide <- wide |> filter(!is.na(pop_early), !is.na(pop_recent))
  wide <- add_design_cols(wide)
  df <- design_df(wide, fpc)
  # The fixed effects need at least one death per agency, so the fit runs on
  # the domain of informative agencies (subset() keeps the rest in the design)
  long <- wide |>
    select(agency_id, stratum, w, fpc_n, informative, deaths_early, deaths_recent,
           years_early, years_recent, pop_early, pop_recent) |>
    pivot_longer(c(deaths_early, deaths_recent, years_early, years_recent, pop_early, pop_recent),
                 names_to = c(".value", "era"), names_sep = "_") |>
    mutate(recent = as.integer(era == "recent"),
           off = log(years * if (rate) pop / PER else 1))
  des <- svydesign(ids = ~agency_id, strata = ~stratum, weights = ~w, data = long,
                   fpc = if (fpc) ~fpc_n else NULL) |>
    subset(informative)
  m <- svyglm(deaths ~ recent + factor(agency_id) + offset(off), design = des,
              family = quasipoisson())
  b <- coef(m)[["recent"]]
  se <- SE(m)[["recent"]]
  tibble(estimand = "pooled", measure = if (rate) "rate" else "count",
         agencies = sum(wide$informative), est = exp(b),
         ci_lo = exp(b - qt(CI_Q, df) * se), ci_hi = exp(b + qt(CI_Q, df) * se), df = df)
}

#' Ratio of design-weighted sums: the sum over agencies of recent deaths per
#' year divided by the same sum for the early era (in rates, each era's sum is
#' also divided by that era's design-weighted population). Not pre-registered
#' as an estimator; it is the quantity the protocol's wording of the pooled
#' ratio describes, and it equals the Poisson estimate only when every agency
#' has the same ratio of recent to early exposure. Estimated over the domain
#' of informative agencies, by linearization of the log ratio.
#' @return tibble(estimand = "pooled (ratio of sums)", measure, agencies, est, ci_lo, ci_hi, df)
fit_sums <- function(wide, rate = FALSE, fpc = FALSE) {
  if (rate) wide <- wide |> filter(!is.na(pop_early), !is.na(pop_recent))
  wide <- add_design_cols(wide) |>
    mutate(a = deaths_recent / years_recent, b = deaths_early / years_early)
  des <- svydesign(ids = ~1, strata = ~stratum, weights = ~w, data = wide,
                   fpc = if (fpc) ~fpc_n else NULL) |>
    subset(informative)
  tot <- svytotal(if (rate) ~a + b + pop_recent + pop_early else ~a + b, des)
  lr <- svycontrast(tot, if (rate) quote(log(a) - log(b) - log(pop_recent) + log(pop_early))
                         else quote(log(a) - log(b)))
  b <- coef(lr)[[1]]
  se <- SE(lr)[[1]]
  df <- design_df(wide, fpc)
  tibble(estimand = "pooled (ratio of sums)", measure = if (rate) "rate" else "count",
         agencies = sum(wide$informative), est = exp(b),
         ci_lo = exp(b - qt(CI_Q, df) * se), ci_hi = exp(b + qt(CI_Q, df) * se), df = df)
}

#' Agency log rate ratio (recent vs. early) with `cc` added to each era's
#' count so agencies with a zero era have a finite ratio
log_rr <- function(wide, rate = FALSE, cc = CONTINUITY) {
  lr <- log((wide$deaths_recent + cc) / wide$years_recent) -
    log((wide$deaths_early + cc) / wide$years_early)
  if (rate) lr - log(wide$pop_recent / wide$pop_early) else lr
}

#' Typical-agency ratio: design-weighted mean of agency log rate ratios
#' @param zero "set aside" estimates over the domain of agencies with any
#'   death (the design keeps every agency, so the variance and df are right);
#'   "as no change" keeps all-zero agencies at no change per year, which in
#'   rates means the ratio implied by the population change alone
#' @param cc_zero_only TRUE adds the continuity correction only to agencies
#'   with a zero era
fit_typical <- function(wide, rate = FALSE, zero = "set aside", cc_zero_only = FALSE,
                        fpc = FALSE) {
  if (rate) wide <- wide |> filter(!is.na(pop_early), !is.na(pop_recent))
  wide <- add_design_cols(wide)
  any_zero <- wide$deaths_early == 0 | wide$deaths_recent == 0
  cc <- if (cc_zero_only) if_else(any_zero, CONTINUITY, 0) else CONTINUITY
  wide$lrr <- log_rr(wide, rate, cc)
  if (zero == "as no change") {
    wide$lrr[!wide$informative] <- if (rate) {
      -log(wide$pop_recent / wide$pop_early)[!wide$informative]
    } else 0
  }
  des <- svydesign(ids = ~1, strata = ~stratum, weights = ~w, data = wide,
                   fpc = if (fpc) ~fpc_n else NULL)
  if (zero == "set aside") des <- subset(des, informative)
  est <- svymean(~lrr, des)
  b <- coef(est)[[1]]
  se <- SE(est)[[1]]
  df <- design_df(wide, fpc)
  tibble(estimand = "typical agency", measure = if (rate) "rate" else "count",
         agencies = if (zero == "set aside") sum(wide$informative) else nrow(wide),
         est = exp(b), ci_lo = exp(b - qt(CI_Q, df) * se), ci_hi = exp(b + qt(CI_Q, df) * se),
         df = df)
}

#' All four estimates (pooled and typical, counts and rates) for one run
fit_all <- function(wide, run, fpc = FALSE, ...) {
  wide <- wide |> filter(status == "entered")
  bind_rows(fit_pooled(wide, FALSE, fpc), fit_pooled(wide, TRUE, fpc),
            fit_typical(wide, FALSE, fpc = fpc, ...), fit_typical(wide, TRUE, fpc = fpc, ...)) |>
    mutate(run = run, .before = 1)
}

# Correctness check: with equal weights, the survey point estimates must equal
# fixest's agency fixed-effects Poisson on the same agency-years, for counts
# and for rates (population in the offset)
check_rows <- series |>
  inner_join(entered |> filter(deaths_early + deaths_recent > 0) |>
               select(agency_id, pop_early, pop_recent), by = "agency_id") |>
  # fixest evaluates the offset inside the data, so build it as a column
  mutate(pop = if_else(era == "early", pop_early, pop_recent),
         pop_years = exposure * pop / PER)
fe_count <- fepois(y ~ i(era, ref = "early") | agency_id, data = check_rows,
                   offset = ~log(exposure), notes = FALSE)
fe_rate <- fepois(y ~ i(era, ref = "early") | agency_id, data = check_rows,
                  offset = ~log(pop_years), notes = FALSE)
stopifnot(abs(log(fit_pooled(entered |> mutate(w = 1))$est) -
                coef(fe_count)[["era::recent"]]) < CHECK_TOL,
          abs(log(fit_pooled(entered |> mutate(w = 1), rate = TRUE)$est) -
                coef(fe_rate)[["era::recent"]]) < CHECK_TOL)

estimates_main <- fit_all(main_wide, "Main")

# 5. Per-agency comparisons ------------------------------------------------------
#' Exact Poisson test of two eras' yearly rates (counts), or of rates per
#' person-year (rates)
exact_p <- function(dr, de, tr, te) {
  map_dbl(seq_along(dr), \(i) poisson.test(round(c(dr[i], de[i])), c(tr[i], te[i]))$p.value)
}
classify <- function(p, lrr) case_when(p >= CHANGE_ALPHA ~ "About the same",
                                       lrr < 0 ~ "Fewer now",
                                       TRUE ~ "More now")

sample_agencies <- main_wide |>
  left_join(drawn |> select(agency_id, agency_name, state_abb, recall, recall_status,
                            pop_recent_source), by = "agency_id") |>
  mutate(per_year_early = deaths_early / years_early,
         per_year_recent = deaths_recent / years_recent,
         rate_early = per_year_early / pop_early * PER,
         rate_recent = per_year_recent / pop_recent * PER,
         all_zero = deaths_early + deaths_recent == 0,
         log_rr_count = if_else(all_zero, NA_real_, log_rr(pick(everything()), FALSE)),
         log_rr_rate = if_else(all_zero, NA_real_, log_rr(pick(everything()), TRUE)))
tested <- sample_agencies$status == "entered" & !sample_agencies$all_zero
sample_agencies <- sample_agencies |>
  mutate(p_count = NA_real_, p_rate = NA_real_)
sample_agencies$p_count[tested] <- with(sample_agencies[tested, ],
  exact_p(deaths_recent, deaths_early, years_recent, years_early))
sample_agencies$p_rate[tested] <- with(sample_agencies[tested, ],
  exact_p(deaths_recent, deaths_early, years_recent * pop_recent, years_early * pop_early))
sample_agencies <- sample_agencies |>
  mutate(change_count = if_else(tested, classify(p_count, per_year_recent - per_year_early), NA),
         change_rate = if_else(tested, classify(p_rate, rate_recent - rate_early), NA)) |>
  arrange(stratum != "certainty", stratum, desc(pop_median_1985_94))

# 6. Sensitivity runs ------------------------------------------------------------
#' Newspaper-year count raised to SHR's where SHR is higher (as in 07)
shr_bound <- function(y, shr, newspaper) if_else(newspaper & !is.na(shr), pmax(y, shr), y)

drawn_rows <- series |> filter(agency_id %in% drawn$agency_id)
drawn_agencies <- drawn |> select(all_of(agency_cols))
largest <- entered |> slice_max(pop_median_1985_94, n = N_LARGEST) |> pull(agency_id)
extra_agencies <- extra |> select(all_of(agency_cols))

paper_wide <- build_wide(drawn_rows |> filter(!paper), drawn_agencies)
# Not pre-registered (added 2026-11-27, after the results): the early era cut
# to 1985-94, the years nearly every sampled agency has. The protocol's era
# reaches back to 1970 where an existing series does, and a few large cities
# ran far higher in the 1970s. The entry rule is reapplied to the shorter era.
# Period totals stay in when they fall inside the window (LASD 1985-90).
window_rows <- drawn_rows |>
  filter(era == "recent" | coalesce(year, year_first) >= min(POP_EARLY_YEARS))
stopifnot(all(window_rows$era == "recent" |
                coalesce(window_rows$year, window_rows$year_last) <= max(POP_EARLY_YEARS)))
window_wide <- build_wide(window_rows, drawn_agencies)

# Not pre-registered (added 2026-11-27): deaths per SHR murder victim, a crude
# control for crime. Agency-years where the agency filed SHR, through 2020: the
# FBI's 2021 switch to NIBRS left many agencies' SHR files empty or partial.
# The rate denominator becomes the agency's murders a year over the same years,
# so the "rate" ratio is the change in police killings per homicide. Agencies
# with no murders in an era have no ratio and drop from the fit.
hom_rows <- drawn_rows |>
  filter(!is.na(year), year <= HOMICIDE_LAST) |>
  inner_join(agency_murders, by = c("agency_id", "year")) |>
  # An agency with no murders in an era has no ratio. Drop its rows before
  # build_wide, so it is treated as not entering and the stratum is reweighted.
  group_by(agency_id) |>
  filter(sum(murders[era == "early"]) > 0, sum(murders[era == "recent"]) > 0) |>
  ungroup()
hom_den <- hom_rows |>
  group_by(agency_id, era) |>
  summarise(murders_per_year = mean(murders), .groups = "drop") |>
  pivot_wider(names_from = era, values_from = murders_per_year, names_prefix = "hom_")
hom_wide <- build_wide(hom_rows, drawn_agencies) |>
  left_join(hom_den, by = "agency_id") |>
  mutate(pop_early = hom_early, pop_recent = hom_recent)
stopifnot(!anyNA(hom_wide$pop_early[hom_wide$status == "entered"]),
          !anyNA(hom_wide$pop_recent[hom_wide$status == "entered"]))
HOM_RUN <- "Deaths per SHR homicide, years filed through 2020 (not pre-registered)"

# Not pre-registered (added 2026-11-27): two-list capture-recapture on the early
# years that were rebuilt case by case from a newspaper in an agency that also
# filed SHR. List 1 is the newspaper's counted deaths; list 2 is SHR's police
# killings with a firearm. Each SHR victim is matched to a newspaper case
# (counted or excluded) by month and, where both give them, age and sex.
# SHR victims that match an excluded case (off-duty, another agency, suicide...)
# are out of scope; unmatched SHR victims are taken as deaths the paper missed,
# which leans high (an SHR death the rebuild never logged, e.g. an off-duty
# killing it did not note, also lands there).
# Chapman's estimator per agency then gives the deaths both lists missed. The
# lists are probably positively dependent (both rely on the department
# disclosing the death), so this is still a floor, a higher one.
cr_years <- drawn_rows |>
  filter(agency_id %in% entered$agency_id, era == "early", newspaper, !paper,
         !is.na(n_shr), !is.na(year)) |>
  select(agency_id, year, y, n_shr)
cr_cases <- early_cases |>
  semi_join(cr_years, by = c("agency_id", "year")) |>
  mutate(case_id = row_number(), counted = status == "counted")
# The case list reproduces the counts it stands for, year by year
case_check <- cr_years |>
  left_join(cr_cases |> filter(counted) |> count(agency_id, year, name = "n_cases"),
            by = c("agency_id", "year")) |>
  mutate(n_cases = coalesce(n_cases, 0L))
stopifnot(all(cr_cases$status %in% c("counted", "excluded")),
          all(case_check$n_cases == case_check$y))
# SHR victims filed under the agency's own ORIs in those years; their total
# must equal the n_shr the series carries
own_oris <- pop_members |> filter(own) |> distinct(agency_id, ori = member)
cr_shr <- shr_victims |>
  inner_join(own_oris, by = "ori", relationship = "many-to-many") |>
  semi_join(cr_years, by = c("agency_id", "year")) |>
  mutate(shr_id = row_number())
# No SHR victim may be credited to two agencies
stopifnot(!anyDuplicated(cr_shr[c("rec", "k")]))

#' Greedy one-to-one match of SHR victims to newspaper cases within an agency.
#' A pair is compatible when the months are within MATCH_MONTH_TOL (a case with
#' no month matches any month of its year) and, where both are known, ages are
#' within MATCH_AGE_TOL and sexes agree. Pairs are taken best first: exact
#' month, then known and closer ages, then sex, then counted before excluded
#' cases. Greedy, not globally optimal; with a handful of deaths per agency the
#' difference is negligible.
#' @return the SHR victims with the matched case's status (NA if unmatched)
match_cases <- function(shr, cases) {
  if (nrow(shr) == 0 || nrow(cases) == 0) return(shr |> mutate(status = NA_character_))
  pairs <- cross_join(shr |> select(shr_id, s_year = year, s_month = month, s_age = age, s_sex = sex),
                      cases |> select(case_id, counted, c_year = year, c_month = month,
                                      c_age = age, c_sex = sex)) |>
    mutate(gap = abs((s_year * 12 + s_month) - (c_year * 12 + c_month)),
           month_ok = if_else(is.na(c_month) | is.na(s_month), s_year == c_year,
                              gap <= MATCH_MONTH_TOL),
           age_ok = is.na(s_age) | is.na(c_age) | abs(s_age - c_age) <= MATCH_AGE_TOL,
           sex_ok = is.na(s_sex) | is.na(c_sex) | s_sex == c_sex) |>
    filter(month_ok, age_ok, sex_ok) |>
    mutate(age_gap = coalesce(abs(s_age - c_age), 0L),
           score = 4 * coalesce(gap == 0, FALSE) + 2 * (!is.na(s_age) & !is.na(c_age)) +
             (!is.na(s_sex) & !is.na(c_sex)) + 0.5 * counted - 0.1 * age_gap) |>
    arrange(desc(score), shr_id, case_id)
  taken_s <- integer(0); taken_c <- integer(0); hits <- list()
  for (i in seq_len(nrow(pairs))) {
    if (pairs$shr_id[i] %in% taken_s || pairs$case_id[i] %in% taken_c) next
    taken_s <- c(taken_s, pairs$shr_id[i]); taken_c <- c(taken_c, pairs$case_id[i])
    hits[[length(hits) + 1]] <- pairs[i, c("shr_id", "counted")]
  }
  hits <- bind_rows(tibble(shr_id = integer(0), counted = logical(0)), hits)
  shr |> left_join(hits, by = "shr_id") |>
    mutate(status = case_when(is.na(counted) ~ NA_character_, counted ~ "counted", TRUE ~ "excluded"))
}

cr_matched <- cr_shr |>
  group_by(agency_id) |>
  group_modify(\(s, k) match_cases(s, cr_cases |> filter(agency_id == k$agency_id))) |>
  ungroup()
#' Chapman's two-list estimate of the total, and of the deaths both lists missed
chapman <- function(n1, n2, m) (n1 + 1) * (n2 + 1) / (m + 1) - 1
#' Its variance (Seber 1982)
chapman_var <- function(n1, n2, m) (n1 + 1) * (n2 + 1) * (n1 - m) * (n2 - m) / ((m + 1)^2 * (m + 2))
cr_agencies <- cr_years |>
  group_by(agency_id) |>
  summarise(years = n(), newspaper = sum(y), shr_filed = sum(n_shr), .groups = "drop") |>
  left_join(cr_matched |>
              group_by(agency_id) |>
              summarise(shr_victims = n(), both = sum(status %in% "counted"),
                        shr_out_of_scope = sum(status %in% "excluded"),
                        shr_only = sum(is.na(status)), .groups = "drop"),
            by = "agency_id") |>
  mutate(across(c(shr_victims, both, shr_out_of_scope, shr_only), \(x) coalesce(x, 0L)),
         shr_in_scope = both + shr_only,
         seen = newspaper + shr_only,
         est_total = chapman(newspaper, shr_in_scope, both),
         est_var = chapman_var(newspaper, shr_in_scope, both),
         unseen = est_total - seen,
         added = est_total - newspaper)
stopifnot(all(cr_agencies$shr_victims == cr_agencies$shr_filed),
          all(cr_agencies$unseen >= -1e-9))
cr_total <- cr_agencies |>
  summarise(agency_id = "All (sum of agency estimates)", years = sum(years),
            across(c(newspaper, shr_filed, shr_victims, both, shr_out_of_scope, shr_only,
                     shr_in_scope, seen, est_total, est_var, unseen, added), sum)) |>
  bind_rows(cr_agencies |>
              summarise(agency_id = "All (one pooled estimate)", years = sum(years),
                        across(c(newspaper, shr_filed, shr_victims, both, shr_out_of_scope,
                                 shr_only, shr_in_scope, seen), sum)) |>
              mutate(est_total = chapman(newspaper, shr_in_scope, both),
                     est_var = chapman_var(newspaper, shr_in_scope, both),
                     unseen = est_total - seen, added = est_total - newspaper))
capture_recapture <- bind_rows(cr_agencies, cr_total) |>
  mutate(est_lo = pmax(seen, est_total - qnorm(CI_Q) * sqrt(est_var)),
         est_hi = est_total + qnorm(CI_Q) * sqrt(est_var))
# The run spreads each agency's added deaths evenly over its rebuilt years
CR_RUN <- "Early newspaper years raised to a capture-recapture estimate (not pre-registered)"
cr_rows <- drawn_rows |>
  left_join(cr_years |> select(agency_id, year) |> mutate(cr = TRUE), by = c("agency_id", "year")) |>
  left_join(cr_agencies |> transmute(agency_id, add_per_year = added / years), by = "agency_id") |>
  mutate(y = if_else(coalesce(cr, FALSE), y + add_per_year, y)) |>
  select(-cr, -add_per_year)
stopifnot(abs(sum(cr_rows$y) - sum(drawn_rows$y) - sum(cr_agencies$added)) < 1e-6)
homicide_check <- hom_wide |>
  filter(status == "entered") |>
  # murders before years: summarise() would otherwise see the summed years
  summarise(agencies = n(),
            murders_early = sum(hom_early * years_early), murders_recent = sum(hom_recent * years_recent),
            deaths_early = sum(deaths_early), deaths_recent = sum(deaths_recent),
            years_early = sum(years_early), years_recent = sum(years_recent)) |>
  mutate(per_100_murders_early = 100 * deaths_early / murders_early,
         per_100_murders_recent = 100 * deaths_recent / murders_recent)

# Recent-era sources (added 2026-12-02; not pre-registered). Where a hand-built
# count exists for 2015-22 it is used in preference to WaPo (07). Record, for
# the entered agencies, which source each recent year uses and where a
# hand-built count differs from WaPo's, and whether a documented non-WaPo
# source (nix_nonwapo_sources.csv) explains the difference.
nonwapo <- read_csv(NONWAPO_PATH, show_col_types = FALSE) |>
  mutate(key = toupper(str_squish(key)))
stopifnot(!anyDuplicated(nonwapo[c("scope", "key")]),
          !anyDuplicated(panel[c("agency_id", "year")]),
          # agency-scope keys must be panel agency IDs, or the join silently misses
          all(nonwapo$key[nonwapo$scope == "agency"] %in% panel$agency_id))
recent_src <- drawn_rows |>
  filter(agency_id %in% entered$agency_id, era == "recent", !is.na(year)) |>
  left_join(panel |> select(agency_id, year, n_wapo), by = c("agency_id", "year")) |>
  left_join(nonwapo |> filter(scope == "agency") |>
              transmute(agency_id = key, nw_first = first, nw_last = last, nw_source = source),
            by = "agency_id") |>
  left_join(nonwapo |> filter(scope == "state") |>
              transmute(state = key, st_first = first, st_last = last, st_source = source),
            by = "state") |>
  mutate(documented = case_when(
    src == "hand-built" & !is.na(nw_source) & year >= nw_first & year <= nw_last ~ nw_source,
    src == "hand-built" & !is.na(st_source) & year >= st_first & year <= st_last ~ st_source))
stopifnot(all(recent_src$src %in% c("hand-built", "WaPo", "MPV")))
recent_sources <- recent_src |>
  filter(src == "hand-built", !is.na(n_wapo)) |>
  group_by(agency_id) |>
  summarise(hand_built_years = n(), differ_years = sum(y != n_wapo),
            hand_built_deaths = sum(y), wapo_deaths = sum(n_wapo),
            documented_source = paste(unique(na.omit(documented)), collapse = "; "),
            .groups = "drop") |>
  left_join(entered |> select(agency_id, label, stratum), by = "agency_id") |>
  arrange(desc(differ_years > 0), desc(abs(hand_built_deaths - wapo_deaths)))

# Not pre-registered (added 2026-12-02): WaPo for every 2015-24 year it covers,
# in place of the hand-built counts, so the recent era has one source (MPV
# on-duty still fills 2025). Years WaPo does not cover keep their count.
WAPO_RUN <- "Recent era from WaPo throughout 2015-24 (not pre-registered)"
wapo_rows <- drawn_rows |>
  left_join(panel |> select(agency_id, year, n_wapo), by = c("agency_id", "year")) |>
  mutate(y = if_else(era == "recent" & src == "hand-built" & year %in% WAPO_YEARS & !is.na(n_wapo),
                     n_wapo, y)) |>
  select(-n_wapo)

# Not pre-registered (added 2026-12-02): the early rule credits a death only to
# agencies whose officer fired; WaPo credits it to every agency listed. Here a
# WaPo death listing k agencies counts 1/k for each, in WaPo-sourced recent
# years (hand-built years mostly copy WaPo but carry no incident list). k counts
# every agency WaPo lists, including those with no ORI (e.g., federal task
# forces); WaPo IDs that share a primary ORI count once.
wapo_inc <- read_csv(WAPO_PATH, col_types = cols(.default = "c"))
wapo_ids <- read_csv(here("data", "clean", "wapo_agency_oris.csv"),
                     col_types = cols(.default = "c")) |>
  distinct(wapo_id, primary_ori7)
stopifnot(!anyDuplicated(wapo_ids$wapo_id))
inc_agency <- wapo_inc |>
  filter(!is.na(agency_ids)) |>
  transmute(id, year = as.integer(str_sub(date, 1, 4)), wapo_id = agency_ids) |>
  separate_longer_delim(wapo_id, ";") |>
  mutate(wapo_id = str_squish(wapo_id)) |>
  left_join(wapo_ids, by = "wapo_id") |>
  mutate(agency_id = coalesce(primary_ori7, paste0("wapo:", wapo_id))) |>
  distinct(id, year, agency_id) |>
  add_count(id, name = "k")
multi_credit <- inc_agency |>
  filter(agency_id %in% entered$agency_id) |>
  group_by(agency_id, year) |>
  summarise(n_full = n(), n_frac = sum(1 / k), n_multi = sum(k > 1), .groups = "drop")
FRAC_RUN <- "Multi-agency WaPo deaths credited 1/k to each agency (not pre-registered)"
frac_rows <- drawn_rows |>
  left_join(multi_credit, by = c("agency_id", "year")) |>
  mutate(y = if_else(era == "recent" & src == "WaPo" & !is.na(n_full), y - (n_full - n_frac), y)) |>
  select(-n_full, -n_frac, -n_multi)
stopifnot(all(frac_rows$y >= 0))
multi_summary <- multi_credit |>
  left_join(entered |> select(agency_id, stratum), by = "agency_id") |>
  summarise(deaths = sum(n_full), multi = sum(n_multi),
            multi_certainty = sum(n_multi[stratum == "certainty"]),
            deaths_certainty = sum(n_full[stratum == "certainty"]))

estimates <- bind_rows(
  estimates_main,
  fit_all(build_wide(drawn_rows |> mutate(y = shr_bound(y, n_shr, newspaper)), drawn_agencies),
          "Newspaper years raised to SHR where higher (upper bound)"),
  fit_all(paper_wide, "Excluding paper-stated years"),
  fit_all(main_wide |> filter(!agency_id %in% largest),
          sprintf("Excluding the %d largest departments", N_LARGEST)),
  fit_all(build_wide(bind_rows(drawn_rows, series |> filter(agency_id %in% extra$agency_id)),
                     bind_rows(drawn_agencies, extra_agencies)),
          "Adding the agencies rebuilt before the protocol but not drawn (weight 1; in-frame ones also in their pools)"),
  fit_all(main_wide |> filter(!ori %in% names(RECALL_DEVIATIONS)),
          "Excluding LASD (recall deviation)"),
  fit_all(main_wide, "Typical agency: all-zero agencies kept as no change", zero = "as no change"),
  fit_all(main_wide, "Typical agency: continuity correction only for agencies with a zero era",
          cc_zero_only = TRUE),
  fit_all(main_wide, "Finite-population correction (certainty agencies fixed)", fpc = TRUE),
  fit_all(window_wide, "Early era 1985-94 only (not pre-registered)"),
  fit_all(build_wide(cr_rows, drawn_agencies), CR_RUN),
  # Only the "rate" fits are per homicide; the count fits repeat the main question
  fit_all(hom_wide, HOM_RUN) |> filter(measure == "rate") |> mutate(measure = "per homicide"),
  fit_all(build_wide(wapo_rows, drawn_agencies), WAPO_RUN),
  fit_all(build_wide(frac_rows, drawn_agencies), FRAC_RUN)
) |>
  # The zero-handling runs change only the typical-agency estimate
  filter(!(str_starts(run, "Typical agency") & estimand == "pooled"))

# The ratio of design-weighted sums of deaths per year, beside the
# pre-registered Poisson, for the runs the manuscript discusses (added
# 2026-12-02; not pre-registered)
sums_runs <- list("Main" = main_wide,
                  "Excluding the 4 largest departments" = main_wide |> filter(!agency_id %in% largest),
                  "Early era 1985-94 only (not pre-registered)" = window_wide)
ratio_of_sums <- imap_dfr(sums_runs, \(wide, run) {
  wide <- wide |> filter(status == "entered")
  bind_rows(fit_sums(wide), fit_sums(wide, rate = TRUE)) |> mutate(run = run, .before = 1)
})
stopifnot(all(is.finite(as.matrix(ratio_of_sums[c("est", "ci_lo", "ci_hi")]))))
# Correctness check: with equal weights, fit_sums is the plain ratio of summed
# per-year deaths over informative agencies
eq <- entered |> filter(deaths_early + deaths_recent > 0)
stopifnot(abs(fit_sums(entered |> mutate(w = 1))$est -
                sum(eq$deaths_recent / eq$years_recent) / sum(eq$deaths_early / eq$years_early)) < CHECK_TOL)

# Stress test for early undercounts (added 2026-12-02; not pre-registered).
# Early counts are floors. Two error models, applied to every agency with any
# death (the analytic domain does not change): (a) a fixed number of missed
# deaths added to each agency's early era, whatever its length or size;
# (b) a common early recall, so each early count is divided by it. The
# tipping point is the number of added deaths at which the typical-agency
# ratio's lower 95% bound reaches 1.
# The two models are run separately (add with recall = 1, or recall with add = 0)
# Two variants of (a), added 2026-12-02 (not pre-registered), enter only the
# tipping points (tip_alt): scope = "all" also gives the missed deaths to the
# entered agencies with no death in either era, which then join the domain as
# declines; per = "decade" adds `add` missed deaths per 10 years of early era,
# since newspaper misses plausibly scale with the years searched.
stress_wide <- function(add = 0, recall = 1, scope = "informative", per = "agency") {
  main_wide |>
    mutate(hit = status == "entered" & (scope == "all" | deaths_early + deaths_recent > 0),
           k = if (per == "decade") add * years_early / 10 else add,
           deaths_early = if_else(hit, deaths_early / recall + k, deaths_early)) |>
    select(-hit, -k)
}
stress <- bind_rows(
  map_dfr(c(0, STRESS_ADD), \(k) fit_all(stress_wide(add = k), "added") |> mutate(add = k, recall = 1)),
  map_dfr(STRESS_RECALL, \(r) fit_all(stress_wide(recall = r), "recall") |> mutate(add = 0, recall = r))
) |>
  select(-run)
#' Tipping point: added deaths at which the typical-agency lower bound reaches 1.
#' The search starts just above 0 because with scope = "all" any k > 0 moves the
#' all-zero agencies into the domain (a jump at 0 from the continuity correction).
find_tip <- function(m, scope = "informative", per = "agency") {
  lo_at <- function(k) {
    w <- stress_wide(add = k, scope = scope, per = per) |> filter(status == "entered")
    fit_typical(w, rate = m == "rate")$ci_lo - 1
  }
  # NA if the lower bound already includes 1, or still excludes it at TIP_MAX
  if (lo_at(TIP_TOL) <= 0 || lo_at(TIP_MAX) > 0) NA_real_ else
    uniroot(lo_at, c(TIP_TOL, TIP_MAX), tol = TIP_TOL)$root
}
tip <- map_dfr(c("count", "rate"), \(m)
  tibble(estimand = "typical agency", measure = m, tipping_add = find_tip(m)))
stopifnot(!anyNA(tip$tipping_add))
tip_alt <- tidyr::expand_grid(
  model = c("per agency", "per agency, all-zero agencies included", "per decade of early era"),
  measure = c("count", "rate")) |>
  mutate(tipping_add = map2_dbl(model, measure, \(mod, m) switch(mod,
    "per agency" = find_tip(m),
    "per agency, all-zero agencies included" = find_tip(m, scope = "all"),
    "per decade of early era" = find_tip(m, per = "decade"))))
stopifnot(!anyNA(tip_alt$tipping_add),
          all(abs(tip_alt$tipping_add[tip_alt$model == "per agency"] - tip$tipping_add) < 1e-9))
stopifnot(all(abs(stress$est[stress$add == 0 & stress$recall == 1] -
                    estimates_main$est[match(paste(stress$estimand, stress$measure)[stress$add == 0 & stress$recall == 1],
                                             paste(estimates_main$estimand, estimates_main$measure))]) < 1e-9))

# Each agency's early era cut to 1985-94, for agency-level comparisons on a
# common baseline (e.g., the reform-era departments)
window_agency <- window_wide |>
  transmute(agency_id, deaths_early_8594 = deaths_early, years_early_8594 = years_early)

# 7. Representativeness ----------------------------------------------------------
# Usable vs. unusable frame agencies: SHR police killings per 100,000 a year in
# 1985-94 (years the agency filed), and WaPo deaths per 100,000 a year in
# 2015-24. The frame is built from SHR, so SHR counts join on the frame ORI.
shr_early <- shr_counts |>
  filter(year %in% POP_EARLY_YEARS, !is.na(n_shr)) |>
  group_by(ori = ori7) |>
  summarise(shr_deaths = sum(n_shr), shr_years = n(), .groups = "drop")
wapo_recent <- panel |>
  filter(year %in% WAPO_YEARS) |>
  group_by(agency_id) |>
  summarise(wapo_deaths = sum(n_wapo, na.rm = TRUE), fe_deaths = sum(n_fe, na.rm = TRUE),
            fe_linked = any(!is.na(n_fe)), .groups = "drop")
fe_all <- panel |>
  filter(year %in% FE_YEARS) |>
  group_by(agency_id) |>
  summarise(fe_2000_21 = if (any(!is.na(n_fe))) sum(n_fe, na.rm = TRUE) else NA_real_,
            .groups = "drop")
frame_rates <- coverage |>
  left_join(frame_ids, by = "ori") |>
  left_join(agency_pop |> select(agency_id, pop_recent), by = "agency_id") |>
  left_join(shr_early, by = "ori") |>
  left_join(wapo_recent, by = "agency_id") |>
  mutate(usable = audit_status %in% USABLE,
         group = if_else(usable, "Usable archive (study universe)", "No usable archive"),
         size = if_else(stratum == "certainty", "500k+", size_tier),
         shr_rate_early = shr_deaths / (shr_years * pop_median_1985_94) * PER,
         wapo_rate_recent = wapo_deaths / (length(WAPO_YEARS) * pop_recent) * PER)
stopifnot(nrow(frame_rates) == nrow(coverage))

# Added 2026-12-04 (JN comment): how much of the country the population and the
# frame cover. SHR population served counts a sheriff's unincorporated area
# only, so city and county agencies overlap little and the sums are close to
# the residents served. WaPo deaths count each incident once, however many
# population agencies it lists.
pop_wapo_ids <- inc_agency |> filter(year %in% WAPO_YEARS)
population_share <- frame_rates |>
  summarise(pop_share_us_1990 = sum(pop_median_1985_94) / US_POP_1990,
            frame_share_us_1990 = sum(pop_median_1985_94[usable]) / US_POP_1990,
            pop_share_us_2020 = sum(pop_recent, na.rm = TRUE) / US_POP_2020,
            pop_recent_missing = sum(is.na(pop_recent))) |>
  mutate(pop_wapo_share_2015_24 =
           n_distinct(pop_wapo_ids$id[pop_wapo_ids$agency_id %in% frame_rates$agency_id]) /
           n_distinct(wapo_inc$id[as.integer(str_sub(wapo_inc$date, 1, 4)) %in% WAPO_YEARS]))
stopifnot(with(population_share, pop_share_us_1990 > frame_share_us_1990,
               pop_share_us_1990 < 1, pop_wapo_share_2015_24 < 1))

#' Agencies, median population, and SHR/WaPo rates (mean of agencies, pooled)
summarise_rates <- function(df) {
  df |>
    summarise(agencies = n(),
              median_pop_1985_94 = median(pop_median_1985_94),
              shr_agencies = sum(!is.na(shr_rate_early)),
              shr_rate_mean = mean(shr_rate_early, na.rm = TRUE),
              shr_rate_pooled = sum(shr_deaths, na.rm = TRUE) /
                sum((shr_years * pop_median_1985_94)[!is.na(shr_deaths)]) * PER,
              wapo_agencies = sum(!is.na(wapo_rate_recent)),
              wapo_rate_mean = mean(wapo_rate_recent, na.rm = TRUE),
              wapo_rate_pooled = sum(wapo_deaths[!is.na(wapo_rate_recent)]) /
                sum((length(WAPO_YEARS) * pop_recent)[!is.na(wapo_rate_recent)]) * PER,
              .groups = "drop")
}
#' Wilcoxon rank-sum p, usable vs. unusable agencies
compute_wilcox_p <- function(df, var) {
  x <- df[[var]]
  suppressWarnings(wilcox.test(x[df$usable], x[!df$usable])$p.value)
}
representativeness <- bind_rows(
  frame_rates |> group_by(size = "All", group) |> summarise_rates(),
  frame_rates |> group_by(size, group) |> summarise_rates()
) |>
  left_join(bind_rows(
    tibble(size = "All", p_shr = compute_wilcox_p(frame_rates, "shr_rate_early"),
           p_wapo = compute_wilcox_p(frame_rates, "wapo_rate_recent")),
    frame_rates |> group_by(size) |>
      group_modify(\(d, k) tibble(p_shr = compute_wilcox_p(d, "shr_rate_early"),
                                  p_wapo = compute_wilcox_p(d, "wapo_rate_recent")))
  ), by = "size") |>
  arrange(factor(size, c("All", "500k+", "250-500k", "100-250k")), group)
representativeness_region <- frame_rates |>
  count(group, region) |>
  group_by(group) |>
  mutate(share = n / sum(n)) |>
  ungroup()

# Design-weighted sample vs. the universe it stands for, on the same measures
sample_vs_universe <- entered |>
  left_join(frame_rates |> select(agency_id, shr_rate_early, wapo_rate_recent), by = "agency_id") |>
  summarise(weighted_shr_rate_mean = weighted.mean(shr_rate_early, w, na.rm = TRUE),
            weighted_wapo_rate_mean = weighted.mean(wapo_rate_recent, w, na.rm = TRUE))

# The certainty agencies with no usable archive, reported by name
certainty_unusable <- frame_rates |>
  filter(stratum == "certainty", !usable) |>
  left_join(fe_all, by = "agency_id") |>
  transmute(ori, agency_id, agency_name, state_abb, pop_median_1985_94,
            shr_deaths_1985_94 = shr_deaths, shr_years_filed_1985_94 = shr_years,
            fe_2000_21, wapo_2015_24 = wapo_deaths) |>
  arrange(desc(pop_median_1985_94))
stopifnot(nrow(certainty_unusable) == 11)

# 8. SHR undercount by era (RQ3) ---------------------------------------------------
# Every agency-year of the entered agencies with both a count and an SHR filing
shr_years <- series |>
  filter(src != "period total", !is.na(n_shr)) |>
  inner_join(entered |> select(agency_id, w), by = "agency_id")
#' SHR deaths against the counts used here, per era
#' @param balanced TRUE keeps only agencies with SHR filings in both eras, so
#'   the eras compare the same agencies
summarise_shr <- function(df, balanced) {
  if (balanced) df <- df |> group_by(agency_id) |> filter(n_distinct(era) == 2) |> ungroup()
  df |>
  group_by(era) |>
  summarise(agencies = n_distinct(agency_id), agency_years = n(),
            deaths = sum(y), shr_deaths = sum(n_shr),
            shr_share = shr_deaths / deaths,
            shr_share_weighted = sum(w * n_shr) / sum(w * y),
            years_shr_below = sum(n_shr < y), years_shr_equal = sum(n_shr == y),
            years_shr_above = sum(n_shr > y), .groups = "drop") |>
  mutate(agencies_set = if (balanced) "SHR filed in both eras" else "all", .before = 1)
}
# Recent-era counts come from WaPo and the hand-built series; 2025 has no SHR yet
shr_undercount <- bind_rows(summarise_shr(shr_years, FALSE), summarise_shr(shr_years, TRUE))

# 9. Export --------------------------------------------------------------------
main_est <- estimates_main |> mutate(key = paste(estimand, measure))
get_est <- function(k, col) main_est[[col]][main_est$key == k]
n_tested <- sum(tested)
summary_tbl <- tribble(
  ~metric, ~value,
  "drawn", nrow(drawn),
  "entered", nrow(entered),
  "excluded_nonrespondent", sum(main_wide$status == "non-respondent (recall below 70%)"),
  "excluded_short_early", sum(main_wide$status == "fewer than 5 years before 1995"),
  "excluded_short_recent", sum(main_wide$status == "fewer than 5 years since 2015"),
  "entered_all_zero", sum(entered$deaths_early + entered$deaths_recent == 0),
  "window_1985_94_entered", sum(window_wide$status == "entered"),
  "entered_certainty", sum(entered$stratum == "certainty"),
  "entered_sampled", sum(entered$stratum != "certainty"),
  "deaths_early", sum(entered$deaths_early),
  "deaths_recent", sum(entered$deaths_recent),
  "pooled_count_ratio", get_est("pooled count", "est"),
  "pooled_count_ci_lo", get_est("pooled count", "ci_lo"),
  "pooled_count_ci_hi", get_est("pooled count", "ci_hi"),
  "pooled_rate_ratio", get_est("pooled rate", "est"),
  "pooled_rate_ci_lo", get_est("pooled rate", "ci_lo"),
  "pooled_rate_ci_hi", get_est("pooled rate", "ci_hi"),
  "typical_count_ratio", get_est("typical agency count", "est"),
  "typical_count_ci_lo", get_est("typical agency count", "ci_lo"),
  "typical_count_ci_hi", get_est("typical agency count", "ci_hi"),
  "typical_rate_ratio", get_est("typical agency rate", "est"),
  "typical_rate_ci_lo", get_est("typical agency rate", "ci_lo"),
  "typical_rate_ci_hi", get_est("typical agency rate", "ci_hi"),
  "agencies_tested", n_tested,
  "count_fewer", sum(sample_agencies$change_count == "Fewer now", na.rm = TRUE),
  "count_more", sum(sample_agencies$change_count == "More now", na.rm = TRUE),
  "count_same", sum(sample_agencies$change_count == "About the same", na.rm = TRUE),
  "rate_fewer", sum(sample_agencies$change_rate == "Fewer now", na.rm = TRUE),
  "rate_more", sum(sample_agencies$change_rate == "More now", na.rm = TRUE),
  "rate_same", sum(sample_agencies$change_rate == "About the same", na.rm = TRUE),
  "pop_recent_from_leaic", sum(entered$agency_id %in%
                                 agency_pop$agency_id[agency_pop$pop_recent_source %in% "LEAIC 2012"]),
  "paper_stated_agency_years", nrow(paper_stated),
  "sample_weighted_shr_rate_mean", sample_vs_universe$weighted_shr_rate_mean,
  "sample_weighted_wapo_rate_mean", sample_vs_universe$weighted_wapo_rate_mean,
  # Recent-era sources, entered agencies
  "recent_years", nrow(recent_src),
  "recent_years_hand_built", sum(recent_src$src == "hand-built"),
  "recent_years_wapo", sum(recent_src$src == "WaPo"),
  "recent_years_mpv", sum(recent_src$src == "MPV"),
  "recent_hand_built_differ_years", sum(recent_sources$differ_years),
  "recent_hand_built_differ_agencies", sum(recent_sources$differ_years > 0),
  "recent_hand_built_deaths", sum(recent_sources$hand_built_deaths),
  "recent_hand_built_wapo_deaths", sum(recent_sources$wapo_deaths),
  # Multi-agency WaPo deaths, entered agencies, 2015-24
  "wapo_deaths_credited", multi_summary$deaths,
  "wapo_deaths_multi_agency", multi_summary$multi,
  "wapo_multi_share_certainty", multi_summary$multi_certainty / multi_summary$deaths_certainty,
  "wapo_multi_share_sampled", (multi_summary$multi - multi_summary$multi_certainty) /
    (multi_summary$deaths - multi_summary$deaths_certainty),
  # Undercount stress test
  "tipping_add_count", tip$tipping_add[tip$measure == "count"],
  "tipping_add_rate", tip$tipping_add[tip$measure == "rate"],
  "tipping_allzero_count", tip_alt$tipping_add[tip_alt$model == "per agency, all-zero agencies included" & tip_alt$measure == "count"],
  "tipping_allzero_rate", tip_alt$tipping_add[tip_alt$model == "per agency, all-zero agencies included" & tip_alt$measure == "rate"],
  "tipping_decade_count", tip_alt$tipping_add[tip_alt$model == "per decade of early era" & tip_alt$measure == "count"],
  "tipping_decade_rate", tip_alt$tipping_add[tip_alt$model == "per decade of early era" & tip_alt$measure == "rate"],
  "informative_early_le2", sum(entered$deaths_early <= 2 & entered$deaths_early + entered$deaths_recent > 0),
  "informative_early_le2_wshare", with(entered |> filter(deaths_early + deaths_recent > 0),
                                       sum(w[deaths_early <= 2]) / sum(w)),
  # Share of U.S. residents and WaPo deaths covered by the population and frame
  "pop_share_us_1990", population_share$pop_share_us_1990,
  "frame_share_us_1990", population_share$frame_share_us_1990,
  "pop_share_us_2020", population_share$pop_share_us_2020,
  "pop_recent_missing", population_share$pop_recent_missing,
  "pop_wapo_share_2015_24", population_share$pop_wapo_share_2015_24
)
stopifnot(sum(summary_tbl$value[summary_tbl$metric %in%
                                    c("count_fewer", "count_more", "count_same")]) == n_tested,
          nrow(drawn) == nrow(entered) + sum(main_wide$status != "entered"),
          all(is.finite(estimates$est)), all(is.finite(estimates$ci_lo)),
          all(is.finite(estimates$ci_hi)))
# Who was drawn, who entered, and why the rest did not, by stratum
attrition <- main_wide |>
  count(stratum, pool_n, status) |>
  pivot_wider(names_from = status, values_from = n, values_fill = 0)

round_dbl <- function(df, digits = 3) df |> mutate(across(where(is.double), \(x) round(x, digits)))
write_csv(sample_agencies |>
            left_join(window_agency, by = "agency_id") |>
            select(ori, agency_id, agency_name, state_abb, label, stratum, pool_n, design_weight,
                   w, status, recall, recall_status, deaths_early, years_early, first_early,
                   last_early, deaths_recent, years_recent, first_recent, last_recent,
                   pop_early, pop_recent, pop_recent_source, per_year_early, per_year_recent,
                   rate_early, rate_recent, log_rr_count, log_rr_rate, p_count, p_rate,
                   change_count, change_rate, deaths_early_8594, years_early_8594) |>
            round_dbl(4),
          file.path(tab_dir, "sample_agencies.csv"))
write_csv(estimates |> round_dbl(4), file.path(tab_dir, "sample_estimates.csv"))
write_csv(ratio_of_sums |> round_dbl(4), file.path(tab_dir, "sample_ratio_of_sums.csv"))
write_csv(stress |> left_join(tip, by = c("estimand", "measure")) |> round_dbl(4),
          file.path(tab_dir, "sample_undercount_stress.csv"))
write_csv(tip_alt |> round_dbl(4), file.path(tab_dir, "sample_tipping_points.csv"))
write_csv(recent_sources, file.path(tab_dir, "sample_recent_sources.csv"))
write_csv(representativeness |> round_dbl(4), file.path(tab_dir, "sample_representativeness.csv"))
write_csv(representativeness_region |> round_dbl(4),
          file.path(tab_dir, "sample_representativeness_region.csv"))
write_csv(shr_undercount |> round_dbl(4), file.path(tab_dir, "sample_shr_undercount.csv"))
write_csv(certainty_unusable, file.path(tab_dir, "sample_certainty_unusable.csv"))
write_csv(paper_stated |> arrange(agency_id, year), file.path(tab_dir, "sample_paper_stated_years.csv"))
write_csv(summary_tbl |> mutate(value = round(value, 4)), file.path(tab_dir, "sample_summary.csv"))
write_csv(attrition, file.path(tab_dir, "sample_attrition.csv"))
write_csv(homicide_check |> round_dbl(4), file.path(tab_dir, "sample_homicide_check.csv"))
write_csv(capture_recapture |> round_dbl(2), file.path(tab_dir, "sample_capture_recapture.csv"))
write_csv(cr_matched |> select(agency_id, year, month, age, sex, matched = status) |>
            arrange(agency_id, year, month),
          file.path(tab_dir, "sample_capture_recapture_matches.csv"))

message(sprintf(paste0("09: %d of %d drawn agencies entered; pooled ratio %.2f ",
                       "(%.2f-%.2f) counts, %.2f rates; typical agency %.2f counts, %.2f rates"),
                nrow(entered), nrow(drawn),
                get_est("pooled count", "est"), get_est("pooled count", "ci_lo"),
                get_est("pooled count", "ci_hi"), get_est("pooled rate", "est"),
                get_est("typical agency count", "est"), get_est("typical agency rate", "est")))
