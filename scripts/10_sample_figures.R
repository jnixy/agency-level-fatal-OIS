# ==============================================================================
# Agency-level fatal OIS: figures for the protocol-v1.0 sample
# ==============================================================================
#
# Author:   Justin Nix (with Claude Code)
# Source:   Protocol v1.0 (doi:10.5281/zenodo.24248721); estimates from 09
#
# Purpose:
#   Figures for the pre-registered sample, numbered in the order the paper
#   will use them:
#     Fig 1  where the 56 drawn agencies are (map)
#     Fig 2  the headline: pooled vs. typical-agency ratios
#     Fig 3  why the two differ: each agency's rate then vs. now
#     Fig 4  agency by agency: rates then and now (dumbbell)
#     Fig 5  year by year, with the SHR for the same agencies
#     Fig A1 every robustness run (appendix)
#   Every estimate comes from 09's tables; only the year index in Fig 5 is
#   fit here. Titles are built from the data so they cannot go stale.
#
# Inputs:
#   - output/tables/sample_agencies.csv   -- 09: one row per drawn agency
#   - output/tables/sample_estimates.csv  -- 09: estimates and sensitivity runs
#   - output/tables/sample_shr_undercount.csv -- 09: SHR share by era
#   - output/tables/era_series.csv        -- 07: agency-year counts
#   - output/agency_year_panel.csv        -- 05: SHR and Fatal Encounters counts
#   - data/raw/35158-0001-Data.rda        -- LEAIC 2012: agency coordinates
#     (not redistributed, see data/README.md)
#
# Outputs:
#   - output/figures/fig1_sample_map.png, fig2_estimates.png,
#     fig3_rate_scatter.png, fig4_then_vs_now.png, fig5_trend_shr.png,
#     figA1_robustness.png
#   - output/figures/print/ -- the same six figures for the paper: no
#     in-figure titles (they become captions), sized so figure plus a
#     double-spaced caption fits a page
#   - output/tables/sample_trend_index.csv -- the Fig 5 index
#   - output/tables/sample_figure_captions.csv -- each figure's title, subtitle
#     and note, for the manuscript captions
#   - output/tables/sample_trend_index_fe.csv -- Fig 5's Fatal Encounters
#     years (2000-14): index and SHR share (not pre-registered)
#
# Runtime: < 30 sec
# ==============================================================================

# 0. Setup ---------------------------------------------------------------------
library(tidyverse)
library(here)
library(fixest)
library(patchwork)
library(ggrepel)
library(usmap)
library(sf)
source(here("scripts", "functions.R"))

fig_dir <- here("output", "figures")
tab_dir <- here("output", "tables")
# Not "manuscript": .gitignore keeps every folder of that name local
ms_dir  <- here("output", "figures", "print")
dir.create(fig_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(ms_dir, recursive = TRUE, showWarnings = FALSE)
MS_MAX_HEIGHT <- 7   # inches: figure plus double-spaced caption must fit in 9in

#' APA: spell out whole numbers below 10 in caption prose
num_word <- function(x) if (x >= 0 && x < 10 && x == round(x)) {
  c("zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine")[x + 1]
} else format(x, big.mark = ",")

#' Record a figure's title, subtitle and note as caption text, one line each
captions <- list()
record_caption <- function(name, title, subtitle = NA, note = NA) {
  one_line <- \(x) if (is.null(x) || all(is.na(x))) NA_character_ else str_squish(x)
  captions[[name]] <<- tibble(figure = name, title = one_line(title),
                              subtitle = one_line(subtitle), note = one_line(note))
}

#' Save a figure twice: the README version as drawn, and a manuscript version
#' with the title, subtitle and caption removed (they go in the paper's
#' caption) at `ms_height`. `ms_plot` replaces the plot when the manuscript
#' layout differs (Fig 4).
save_both <- function(p, name, height, ms_height, ms_plot = NULL) {
  labs_ <- get_labs(p)
  record_caption(name, labs_$title, labs_$subtitle, labs_$caption)
  ggsave(file.path(fig_dir, paste0(name, ".png")), p,
         width = FIG_WIDTH, height = height, dpi = 300, bg = "white")
  stopifnot(ms_height <= MS_MAX_HEIGHT)
  ms <- (ms_plot %||% p) + labs(title = NULL, subtitle = NULL, caption = NULL)
  ggsave(file.path(ms_dir, paste0(name, ".png")), ms,
         width = FIG_WIDTH, height = ms_height, dpi = 300, bg = "white")
}

LEAIC_PATH   <- here("data", "raw", "35158-0001-Data.rda")
INDEX_EARLY  <- 1970:1994   # the pre-registered early era
INDEX_BASE   <- 1985:1994   # base 100: the years nearly every agency has
INDEX_RECENT <- 2015:2025
SHR_FIRST    <- 1976L       # first SHR year in the panel
SHR_LAST     <- 2024L
N_LABEL      <- 4           # largest departments labeled on the map and scatter
N_LARGE      <- 10          # Fig 3 title: the largest vs. the rest
N_EXTREME    <- 6           # scatter: also label the agencies farthest from no change
PSEUDO_SIGMA <- 0.02        # pseudo-log axis: linear below ~0.02 per 100k, so zeros show
RATE_BREAKS  <- c(0, 0.05, 0.1, 0.2, 0.5, 1, 2)
FIG_WIDTH    <- 6.5
# Fig 5 gap years: Fatal Encounters in its own model (not pre-registered)
FE_GAP_YEARS <- 2000:(min(INDEX_RECENT) - 1)   # FE's first year to the year before the recent era
FE_DRIFT_TOL <- 0.15        # max log-point shift the overlay model may cause in era years

direction_colors <- c("Fewer now" = source_colors[["Hand-built (Nix)"]],
                      "About the same" = "grey55",
                      "More now" = "#b5462f")
estimand_colors <- c("pooled" = "grey25", "typical agency" = newspaper_color)
shr_color <- source_colors[["FBI SHR"]]
fe_color  <- "grey35"     # Fatal Encounters gap years in Fig 5

#' Short agency label, e.g. "Chicago", "Harris Co. SO", "Fairfax Co. PD"
#' @param name lower-case agency name; @param state postal code
short_label <- function(name, state) {
  x <- name |>
    str_to_title() |>
    str_replace_all("'S\\b", "'s") |>
    str_replace("^New York City Police Department$", "New York") |>
    str_replace("^Louisville Pd$", "Louisville") |>
    str_replace("^Miami-Dade \\(County\\) Police Department$", "Miami-Dade") |>
    str_replace("^Amherst Town Police Department$", "Amherst") |>
    str_replace(" (County|Parish) Sheriff's (Office|Department)$", " \\1 SO") |>
    str_replace(" County Police (Department|Dept)$", " Co. PD") |>
    str_replace(" County SO$", " Co. SO") |>
    str_replace(" (Police Department|Police Dept|Police)$", "")
  x <- if_else(state == "DC", "Washington", x)
  paste0(x, ", ", state)
}

# 1. Load ----------------------------------------------------------------------
agencies <- read_csv(file.path(tab_dir, "sample_agencies.csv"), show_col_types = FALSE) |>
  mutate(short = short_label(agency_name, state_abb),
         design = if_else(stratum == "certainty", "Certainty (500,000+)", "Sampled"))
estimates <- read_csv(file.path(tab_dir, "sample_estimates.csv"), show_col_types = FALSE)
shr_share <- read_csv(file.path(tab_dir, "sample_shr_undercount.csv"), show_col_types = FALSE)
series <- read_csv(file.path(tab_dir, "era_series.csv"), show_col_types = FALSE,
                   col_types = cols(era = col_character(), src = col_character()))
panel_shr <- read_csv(here("output", "agency_year_panel.csv"), show_col_types = FALSE,
                      col_select = c(agency_id, year, n_shr))

if (!file.exists(LEAIC_PATH)) {
  stop("LEAIC file not found at data/raw/35158-0001-Data.rda. ",
       "See data/README.md for where to download it.")
}
leaic_env <- new.env()
load(LEAIC_PATH, envir = leaic_env)
stopifnot(length(ls(leaic_env)) == 1)
coords <- get(ls(leaic_env), envir = leaic_env) |>
  as_tibble() |>
  transmute(ori = toupper(str_squish(as.character(ORI7))),
            lat = as.numeric(INTPTLAT), lon = as.numeric(INTPTLONG)) |>
  filter(!is.na(lat), !is.na(lon)) |>
  distinct(ori, .keep_all = TRUE)
rm(leaic_env)

stopifnot(nrow(agencies) == 56, !anyDuplicated(agencies$agency_id),
          !anyDuplicated(agencies$short))

entered <- agencies |> filter(status == "entered")
informative <- entered |> filter(deaths_early + deaths_recent > 0)
main <- estimates |> filter(run == "Main")
stopifnot(nrow(main) == 4, all(main$agencies == nrow(informative)))

#' "0.97 (0.69–1.35)"
fmt_est <- function(est, lo, hi) sprintf("%.2f (%.2f–%.2f)", est, lo, hi)
get_est <- function(estimand_, measure_) main |> filter(estimand == estimand_, measure == measure_)

# 2. Fig 1: map ------------------------------------------------------------------
NO_DEATHS <- "No deaths in either era"
map_fills <- c(direction_colors, setNames("grey88", NO_DEATHS), "Did not enter" = "white")
map_pts <- agencies |>
  left_join(coords, by = "ori") |>
  mutate(direction = case_when(status != "entered" ~ "Did not enter",
                               deaths_early + deaths_recent == 0 ~ NO_DEATHS,
                               TRUE ~ change_rate),
         direction = factor(direction, levels = names(map_fills)))
stopifnot(!anyNA(map_pts$lat), !anyNA(map_pts$pop_recent), !anyNA(map_pts$direction))
map_sf <- usmap_transform(map_pts, input_names = c("lon", "lat")) |> arrange(desc(pop_recent))
largest <- map_pts |> slice_max(pop_recent, n = N_LABEL) |> pull(agency_id)
n_cert <- sum(agencies$stratum == "certainty")
n_samp <- sum(agencies$stratum != "certainty")
n_strata <- n_distinct(agencies$stratum[agencies$stratum != "certainty"])

# Labels for the largest departments, pushed off their markers (metres in the
# usmap projection): New York into the Atlantic, the rest to open land
label_nudge <- tribble(
  ~agency_id, ~dx,   ~dy,
  "NY03030",  4e5,   -2e5,
  "CA01942",  -1e5,  -3.5e5,
  "ILCPD00",  -4e5,  2.5e5,
  "TXHPD00",  3e5,   -3e5
)
map_labels <- map_sf |>
  filter(agency_id %in% largest) |>
  mutate(x = st_coordinates(geometry)[, 1], y = st_coordinates(geometry)[, 2]) |>
  st_drop_geometry() |>
  left_join(label_nudge, by = "agency_id")
# A changed top 4 must get its own nudges, not labels sitting on their markers
stopifnot(setequal(label_nudge$agency_id, largest), nrow(map_labels) == N_LABEL)
# The sample has no agency in Alaska or Hawaii, so the insets are left off
stopifnot(!any(agencies$state_abb %in% c("AK", "HI")))

p_map <- plot_usmap(regions = "states", exclude = c("AK", "HI"),
                    fill = "grey96", color = "grey75", linewidth = 0.2) +
  geom_sf(data = map_sf, aes(size = pop_recent, fill = direction, shape = design),
          color = "grey15", stroke = 0.3, alpha = 0.9) +
  geom_segment(data = map_labels, aes(x = x, y = y, xend = x + dx * 0.8, yend = y + dy * 0.8),
               color = "grey30", linewidth = 0.3) +
  geom_label(data = map_labels, aes(x = x + dx, y = y + dy, label = str_remove(short, ", [A-Z]{2}$")),
             size = 2.8, color = "grey20", fill = "white", linewidth = 0, label.padding = unit(1, "pt")) +
  scale_fill_manual(values = map_fills, drop = FALSE,
                    name = "Deaths per 100,000 residents, 2015–25 vs. before 1995") +
  scale_shape_manual(values = c("Certainty (500,000+)" = 21, "Sampled" = 24), name = NULL) +
  scale_size_area(max_size = 9, breaks = c(1e5, 5e5, 1e6, 4e6),
                  labels = c("100,000", "500,000", "1 million", "4 million"),
                  name = "Population served") +
  # The fill key is drawn as its own panel (below) so its second row can be centered
  guides(fill = "none",
         shape = guide_legend(override.aes = list(size = 3.5, fill = "grey80"), order = 1),
         size = guide_legend(override.aes = list(shape = 21, fill = "grey80"), order = 2)) +
  labs(title = str_wrap(sprintf(
         "The %d agencies drawn: all %d usable agencies serving 500,000 or more, and %d sampled from %s region-by-size strata",
         nrow(agencies), n_cert, n_samp, num_word(n_strata)), 70),
       subtitle = str_wrap(sprintf(paste0(
         "Of these, %d have at least five years in each era and %s have too few years before 1995. ",
         "Fill gives each agency's change in deaths per 100,000 residents (exact Poisson test, p < .05). ",
         "Markers sit at each agency's location in the Law Enforcement Agency Identifiers Crosswalk (LEAIC), so a city and its county overlap."),
         nrow(entered), num_word(nrow(agencies) - nrow(entered))), 100)) +
  theme(plot.title = element_text(face = "bold", size = 11),
        plot.subtitle = element_text(size = 8.5),
        legend.position = "bottom", legend.box = "vertical",
        legend.title = element_text(size = 8), legend.text = element_text(size = 8),
        legend.title.position = "top", legend.spacing.y = unit(2, "pt"),
        axis.title = element_blank())

# Fill key: three outcomes on the first row, the two remaining states centered
# beneath them. ggplot's legend cannot center a partial row, so the key is a
# small plot in inches, with label widths estimated at 8pt (~0.064 in a character)
KEY_ROWS <- list(c("Fewer now", "More now", "Did not enter"),
                 c("About the same", NO_DEATHS))
stopifnot(setequal(unlist(KEY_ROWS), names(map_fills)))
key_pts <- imap_dfr(KEY_ROWS, \(labs_, i) {
  w <- 0.14 + 0.08 + nchar(labs_) * 0.064      # key + gap + text
  gap <- 0.35
  left <- FIG_WIDTH / 2 - (sum(w) + gap * (length(w) - 1)) / 2
  tibble(direction = labs_, y = -i, x = left + c(0, head(cumsum(w + gap), -1)) + 0.07)
})
p_key <- ggplot(key_pts, aes(x, y)) +
  geom_point(aes(fill = direction), shape = 21, size = 3.5, color = "grey15", stroke = 0.3) +
  geom_text(aes(x = x + 0.15, label = direction), hjust = 0, size = 8 / .pt) +
  annotate("text", x = FIG_WIDTH / 2, y = -0.3, label = "Deaths per 100,000 residents, 2015–25 vs. before 1995",
           size = 8 / .pt) +
  scale_fill_manual(values = map_fills, guide = "none") +
  scale_x_continuous(limits = c(0, FIG_WIDTH), expand = c(0, 0)) +
  scale_y_continuous(limits = c(-2.35, -0.05), expand = c(0, 0)) +
  theme_void()

#' Map, then the fill key, then the shape and size legends
fig1_layout <- function(map) {
  map + p_key + guide_area() +
    plot_layout(ncol = 1, heights = c(1, 0.16, 0.2), guides = "collect") &
    theme(legend.position = "bottom", legend.box = "vertical",
          legend.title = element_text(size = 8), legend.text = element_text(size = 8),
          legend.title.position = "top", legend.spacing.y = unit(0, "pt"),
          legend.margin = margin(0, 0, 0, 0))
}
record_caption("fig1_sample_map", get_labs(p_map)$title, get_labs(p_map)$subtitle)
ggsave(file.path(fig_dir, "fig1_sample_map.png"),
       fig1_layout(p_map + labs(title = NULL, subtitle = NULL)) +
         plot_annotation(title = get_labs(p_map)$title, subtitle = get_labs(p_map)$subtitle,
                         theme = theme(plot.title = element_text(face = "bold", size = 11),
                                       plot.subtitle = element_text(size = 8.5))),
       width = FIG_WIDTH, height = 6, dpi = 300, bg = "white")
ggsave(file.path(ms_dir, "fig1_sample_map.png"),
       fig1_layout(p_map + labs(title = NULL, subtitle = NULL)),
       width = FIG_WIDTH, height = 5.2, dpi = 300, bg = "white")

# 3. Fig 2: headline estimates -----------------------------------------------------
# Deaths per SHR homicide sit beside the main rows, starred: not pre-registered,
# and limited to the agencies and years the SHR covers
RUN_HOM <- "Deaths per SHR homicide, years filed through 2020 (not pre-registered)"
hom_est <- estimates |> filter(run == RUN_HOM, measure == "per homicide")
stopifnot(nrow(hom_est) == 2, n_distinct(hom_est$agencies) == 1)
est_plot <- bind_rows(main, hom_est) |>
  mutate(estimand_lab = if_else(estimand == "pooled", "Pooled ratio", "Typical-agency ratio"),
         measure_lab = case_when(measure == "count" ~ "Deaths a year",
                                 measure == "rate" ~ "Deaths per 100,000 residents",
                                 measure == "per homicide" ~ "Deaths per SHR murder victim*"),
         measure_lab = factor(measure_lab, levels = c("Deaths a year", "Deaths per 100,000 residents",
                                                      "Deaths per SHR murder victim*"))) |>
  arrange(estimand_lab, measure_lab) |>
  mutate(row = fct_rev(fct_inorder(paste(estimand_lab, measure_lab, sep = "\n"))),
         lab = fmt_est(est, ci_lo, ci_hi))
stopifnot(nrow(est_plot) == 6)

pc <- get_est("pooled", "count")
tc <- get_est("typical agency", "count")
stopifnot(nrow(pc) == 1, nrow(tc) == 1)
p_est <- ggplot(est_plot, aes(est, row, color = estimand)) +
  geom_vline(xintercept = 1, color = "grey60", linewidth = 0.4) +
  geom_errorbar(aes(xmin = ci_lo, xmax = ci_hi), width = 0, orientation = "y", linewidth = 1.1) +
  geom_point(size = 3.2) +
  geom_text(aes(x = ci_hi, label = lab), hjust = -0.12, size = 3.2, show.legend = FALSE) +
  # Beside the line, not across it
  annotate("text", x = 0.98, y = 6.55, label = "No change", hjust = 1, size = 3, color = "grey45") +
  scale_color_manual(values = estimand_colors, guide = "none") +
  scale_x_continuous(trans = "log", breaks = c(0.5, 0.75, 1, 1.5, 2, 3),
                     labels = c("0.5", "0.75", "1", "1.5", "2", "3"),
                     limits = c(0.5, 6)) +
  scale_y_discrete(expand = expansion(add = c(0.6, 0.9))) +
  labs(x = "Ratio, 2015–25 to before 1995 (log scale)", y = NULL,
       title = str_wrap(sprintf(paste0(
         "In total, fatal police shootings are about where they were before 1995 (%.2f); ",
         "the typical agency kills about %s as many people a year (%.2f)"),
         pc$est, if (round(tc$est) == 2) "twice" else sprintf("%.1f times", tc$est), tc$est), 62),
       subtitle = str_wrap(sprintf(paste0(
         "Estimates cover the %d agencies in the analytic sample, design-weighted, with 95%% CIs (t on %d df). The pooled ratio weights ",
         "agencies by their deaths, so large departments dominate it; the typical-agency ratio ",
         "is the mean of each agency's own log ratio. *Not pre-registered: deaths per SHR murder ",
         "victim, in years the agency filed through 2020 (%d agencies, t on %d df)."),
         unique(main$agencies), unique(main$df), hom_est$agencies[1], hom_est$df[1]), 95)) +
  theme_project() +
  theme(plot.title.position = "plot", plot.subtitle = element_text(size = 9),
        panel.grid.major.y = element_blank(), axis.text.y = element_text(hjust = 0))

save_both(p_est, "fig2_estimates", height = 4.6, ms_height = 3.6)

# 4. Fig 3: rate then vs. now ------------------------------------------------------
scatter <- informative |>
  mutate(below = rate_recent < rate_early,
         rank = min_rank(desc(pop_recent)),
         large = rank <= N_LARGE,
         # Distance from the no-change line on the plotted (pseudo-log) scale, so the
         # labeled extremes are the points that look farthest from the diagonal
         off_diag = abs(asinh(rate_recent / (2 * PSEUDO_SIGMA)) - asinh(rate_early / (2 * PSEUDO_SIGMA))),
         labeled = rank <= N_LABEL | min_rank(desc(off_diag)) <= N_EXTREME |
           rate_early == max(rate_early) | rate_recent == min(rate_recent))
n_large_down <- sum(scatter$large & scatter$below)
n_rest <- sum(!scatter$large)
n_rest_up <- sum(!scatter$large & scatter$rate_recent > scatter$rate_early)
n_rate_detect <- sum(scatter$change_rate != "About the same")
stopifnot(!anyNA(scatter$change_rate))
rate_lims <- c(0, max(c(scatter$rate_early, scatter$rate_recent)) * 1.1)

p_scatter <- ggplot(scatter, aes(rate_early, rate_recent)) +
  geom_abline(slope = 1, intercept = 0, color = "grey60", linetype = "22") +
  annotate("text", x = 0.012, y = 0.012, label = "No change", angle = 45, vjust = -0.6,
           size = 3, color = "grey45") +
  annotate("text", x = 0.03, y = 1.3, label = "Higher now", hjust = 0, size = 3.2,
           color = direction_colors[["More now"]], fontface = "bold") +
  annotate("text", x = 1.3, y = 0.03, label = "Lower now", hjust = 1, size = 3.2,
           color = direction_colors[["Fewer now"]], fontface = "bold") +
  geom_point(aes(size = pop_recent, fill = large), shape = 21, color = "grey15",
             stroke = 0.3, alpha = 0.85) +
  geom_text_repel(data = scatter |> filter(labeled),
                  aes(label = str_remove(short, ", [A-Z]{2}$")), size = 2.6, color = "grey20",
                  min.segment.length = 0, box.padding = 0.6, point.padding = 0.4,
                  max.overlaps = Inf, seed = 1) +
  scale_fill_manual(values = c(`TRUE` = "grey25", `FALSE` = newspaper_color),
                    labels = c(`TRUE` = sprintf("%d largest", N_LARGE), `FALSE` = "Others"),
                    breaks = c("TRUE", "FALSE"), name = NULL) +
  scale_size_area(max_size = 10, guide = "none") +
  scale_x_continuous(trans = scales::pseudo_log_trans(sigma = PSEUDO_SIGMA),
                     breaks = RATE_BREAKS, limits = rate_lims) +
  scale_y_continuous(trans = scales::pseudo_log_trans(sigma = PSEUDO_SIGMA),
                     breaks = RATE_BREAKS, limits = rate_lims) +
  coord_equal() +
  guides(fill = guide_legend(override.aes = list(size = 3.5))) +
  labs(x = "Deaths per 100,000 a year, before 1995", y = "Deaths per 100,000 a year, 2015–25",
       title = str_wrap(sprintf(paste0(
         "%s of the %d largest departments have lower death rates than before 1995; ",
         "%d of the other %d have higher rates (point estimates)"), str_to_sentence(num_word(n_large_down)), N_LARGE, n_rest_up, n_rest), 60),
       subtitle = str_wrap(paste0(
         "One point per agency, sized by population served. Departments with high rates before 1995 ",
         "mostly fell and those with low rates mostly rose. Part of that pattern would appear by chance ",
         "alone when early counts are small (regression to the mean), although ", n_rate_detect, " of the ",
         nrow(scatter), " agencies show a statistically detectable change in deaths per 100,000 residents. Axes are log-like ",
         "above 0.05 and linear near zero, so agencies with no deaths in an era sit on the axis."), 92)) +
  theme_project() +
  theme(plot.title.position = "plot", plot.subtitle = element_text(size = 9),
        legend.position = "inside", legend.position.inside = c(0.98, 0.3),
        legend.justification = c(1, 0))

save_both(p_scatter, "fig3_rate_scatter", height = 7, ms_height = 6.2)

# 5. Fig 4: dumbbell ---------------------------------------------------------------
dumbbell <- informative |>
  mutate(direction = factor(change_rate, levels = names(direction_colors))) |>
  arrange(rate_early) |>
  mutate(short = fct_inorder(short))
stopifnot(!anyNA(dumbbell$direction))
n_dir <- count(dumbbell, direction, .drop = FALSE) |> deframe()
# The eras are named in the subtitle rather than on a row: the top rows'
# dots sit too close together for direct labels
p_dumbbell <- ggplot(dumbbell, aes(y = short)) +
  geom_segment(aes(x = rate_early, xend = rate_recent, yend = short, color = direction),
               linewidth = 1.2, alpha = 0.35) +
  # The early ring is drawn last and unfilled, so where the eras nearly coincide the
  # recent dot shows through it and the two never read as identical gray dots
  geom_point(aes(x = rate_recent, color = direction, shape = "2015–25"), size = 2.4) +
  geom_point(aes(x = rate_early, shape = "Before 1995"), color = "grey20", fill = NA,
             size = 2.6, stroke = 0.7) +
  scale_color_manual(values = direction_colors, name = NULL, drop = FALSE) +
  scale_shape_manual(values = c("Before 1995" = 21, "2015–25" = 16), name = NULL,
                     breaks = c("Before 1995", "2015–25")) +
  guides(shape = guide_legend(order = 1, override.aes = list(color = "grey20", size = 2.6)),
         color = guide_legend(order = 2, override.aes = list(shape = 16))) +
  scale_x_continuous(trans = scales::pseudo_log_trans(sigma = PSEUDO_SIGMA),
                     breaks = RATE_BREAKS, expand = expansion(mult = c(0.04, 0.1))) +
  scale_y_discrete(expand = expansion(add = 0.6)) +
  facet_grid(rows = vars(design), scales = "free_y", space = "free_y") +
  labs(x = "Deaths per 100,000 residents a year (log-like scale; zero at left)", y = NULL,
       title = str_wrap(sprintf(paste0(
         "Per 100,000 residents, %d of the %d agencies kill clearly fewer people than before 1995, ",
         "%d clearly more"), n_dir[["Fewer now"]], nrow(dumbbell), n_dir[["More now"]]), 62),
       subtitle = str_wrap(sprintf(paste0(
         "Open circle: before 1995; filled dot: 2015–25, colored by the direction of change. ",
         "The other %d (gray) show no statistically detectable change (exact Poisson test, p < .05); ",
         "some have long bars because they recorded few deaths in either era, which a test of ",
         "counts cannot tell apart from chance. Population is the SHR median for ",
         "1985–94 and 2015–24 (LEAIC 2012 where the SHR has none)."),
         n_dir[["About the same"]]), 95)) +
  theme_project(base_size = 10) +
  theme(plot.title.position = "plot", panel.grid.major.y = element_blank(),
        plot.subtitle = element_text(size = 9), legend.position = "top",
        legend.justification = "left", legend.box = "vertical", legend.box.just = "left",
        legend.spacing.y = unit(0, "pt"), strip.text.y = element_text(angle = 270))

# One column of 52 rows is too tall for a manuscript page, so the paper's
# version puts the certainty and sampled agencies side by side
ms_rows <- max(count(dumbbell, design)$n)
p_dumbbell_ms <- p_dumbbell +
  facet_wrap(~design, ncol = 2, scales = "free_y") +
  # Half-width panels have room for fewer ticks
  scale_x_continuous(trans = scales::pseudo_log_trans(sigma = PSEUDO_SIGMA),
                     breaks = c(0, 0.1, 0.5, 2), labels = c("0", "0.1", "0.5", "2"),
                     expand = expansion(mult = c(0.04, 0.1))) +
  labs(x = "Deaths per 100,000 residents a year (log-like scale)") +
  theme(strip.text = element_text(size = 9, hjust = 0), panel.spacing.x = unit(10, "pt"))
save_both(p_dumbbell, "fig4_then_vs_now", height = 1.8 + 0.17 * nrow(dumbbell),
          ms_height = 1.2 + 0.2 * ms_rows, ms_plot = p_dumbbell_ms)

# 6. Fig 5: year index and the SHR's coverage --------------------------------------
# Top: a design-weighted Poisson index with agency fixed effects, fit to the
# count alone (hand-built, or WaPo/MPV where 07 splices them in), only in the
# two eras the sample was built for. A model that also put the SHR on the
# agencies' shared baseline was tried and moved this line by up to 30%: the
# SHR's coverage differs too much across agencies for a shared baseline.
# Middle: the SHR's share of the deaths counted here, year by year, over
# agency-years with both a count and an SHR filing (NA = not filed), as in 09.
# Gap years (not pre-registered): Fatal Encounters, the only agency-level count
# for 2000-14, in its own model so the era index and every estimate stay as
# they were. FE was built retrospectively from news reports and is thinner in
# its early years, so these years are drawn dashed and enter no estimate.
idx_ids <- informative |> select(agency_id, w)
stopifnot(!anyNA(idx_ids$w))
own <- series |>
  filter(src != "period total", year %in% c(INDEX_EARLY, INDEX_RECENT)) |>
  inner_join(idx_ids, by = "agency_id") |>
  group_by(agency_id) |>
  filter(sum(y) > 0) |>
  ungroup()
stopifnot(!anyDuplicated(own[c("agency_id", "year")]),
          n_distinct(own$agency_id) == nrow(informative))

ref_year <- max(INDEX_EARLY)
fml <- as.formula(sprintf("y ~ i(year, ref = %d) | agency_id", ref_year))

#' Year index from a weighted Poisson fit with agency fixed effects
#' @param dat agency-year rows with agency_id, year, y, w
#' @return tibble of year, est, se (log points vs. ref_year)
fit_year_index <- function(dat) {
  m <- fepois(fml, data = dat, weights = ~w, cluster = ~agency_id, notes = FALSE)
  stopifnot(nobs(m) == nrow(dat))
  out <- as_tibble(coeftable(m), rownames = "term") |>
    transmute(year = as.integer(str_extract(term, "\\d{4}$")), est = Estimate, se = `Std. Error`) |>
    bind_rows(tibble(year = ref_year, est = 0, se = 0)) |>
    arrange(year)
  # A year fixest drops (collinear or separated) would vanish silently
  stopifnot(nrow(out) == n_distinct(dat$year))
  out
}

#' Base 100 = the geometric mean of the 1985-94 year effects; t(agencies - 1)
#' CIs because few clusters inform the early years, as in 07
scale_index <- function(idx, n_by_year) {
  base <- mean(idx$est[idx$year %in% INDEX_BASE])
  idx |>
    left_join(n_by_year, by = "year") |>
    mutate(crit = qt(0.975, df = pmax(agencies - 1, 1)),
           index = 100 * exp(est - base),
           lo = 100 * exp(est - base - crit * se),
           hi = 100 * exp(est - base + crit * se))
}

agencies_by_year <- own |> count(year, name = "agencies")
trend <- fit_year_index(own) |>
  scale_index(agencies_by_year) |>
  mutate(segment = if_else(year %in% INDEX_EARLY, "early", "recent"))
stopifnot(!anyNA(trend$agencies))

# FE agency-years for the same agencies. NA n_fe = FE name never linked: drop, not zero
fe_rows <- read_csv(here("output", "agency_year_panel.csv"), show_col_types = FALSE,
                    col_select = c(agency_id, year, n_fe, n_fe_flagged, n_shr)) |>
  mutate(agency_id = toupper(str_squish(agency_id))) |>
  filter(year %in% FE_GAP_YEARS, !is.na(n_fe))
stopifnot(!anyNA(fe_rows$n_fe_flagged))
fe_rows <- fe_rows |>
  # Flagged: FE's description suggests off-duty, self-inflicted or accidental
  transmute(agency_id, year, y = n_fe - n_fe_flagged, n_shr) |>
  inner_join(idx_ids |> mutate(agency_id = toupper(str_squish(agency_id))), by = "agency_id") |>
  # idx_ids also holds informative agencies that own drops (all-zero counts)
  filter(agency_id %in% toupper(own$agency_id))
stopifnot(!anyDuplicated(fe_rows[c("agency_id", "year")]), all(fe_rows$y >= 0))

fe_agencies <- fe_rows |> count(year, name = "agencies")
trend_fe <- own |>
  mutate(agency_id = toupper(str_squish(agency_id))) |>
  select(agency_id, year, y, w) |>
  bind_rows(fe_rows |> select(agency_id, year, y, w)) |>
  fit_year_index() |>
  scale_index(bind_rows(agencies_by_year, fe_agencies))
# Adding the FE years re-estimates the agency effects, so the era years can move
fe_drift <- trend_fe |>
  filter(!year %in% FE_GAP_YEARS) |>
  inner_join(trend |> select(year, index_main = index), by = "year") |>
  summarise(max_abs = max(abs(log(index / index_main))))
stopifnot(fe_drift$max_abs < FE_DRIFT_TOL)
gap_fe <- trend_fe |> filter(year %in% FE_GAP_YEARS)
stopifnot(!anyNA(gap_fe$agencies), nrow(gap_fe) == length(FE_GAP_YEARS))

coverage <- own |>
  filter(!is.na(n_shr), year <= SHR_LAST) |>
  group_by(year) |>
  summarise(agencies = n(), deaths = sum(y), shr_deaths = sum(n_shr), .groups = "drop") |>
  mutate(share = shr_deaths / deaths,
         segment = if_else(year %in% INDEX_EARLY, "early", "recent"))
shr_early <- shr_share |> filter(agencies_set == "all", era == "early")
shr_recent <- shr_share |> filter(agencies_set == "all", era == "recent")
stopifnot(nrow(shr_early) == 1, nrow(shr_recent) == 1)
# The panel's era totals must reproduce 09's (same rows, all informative agencies
# enter both; 09's all-zero agencies add no deaths)
cov_era <- coverage |> group_by(segment) |> summarise(share = sum(shr_deaths) / sum(deaths))
stopifnot(abs(cov_era$share[cov_era$segment == "early"] - shr_early$shr_share) < 1e-3,
          abs(cov_era$share[cov_era$segment == "recent"] - shr_recent$shr_share) < 1e-3)
# Gap years: the SHR's count over FE's, in agency-years the agency filed
coverage_fe <- fe_rows |>
  filter(!is.na(n_shr)) |>
  group_by(year) |>
  summarise(agencies = n(), deaths = sum(y), shr_deaths = sum(n_shr), .groups = "drop") |>
  mutate(share = shr_deaths / deaths)
stopifnot(all(coverage_fe$deaths > 0))

gap <- c(max(INDEX_EARLY) + 0.5, min(INDEX_RECENT) - 0.5)
x_lim <- c(min(INDEX_EARLY) - 0.5, max(INDEX_RECENT) + 0.5)
x_breaks <- seq(min(INDEX_EARLY), max(INDEX_RECENT), 5)
gap_layer <- annotate("rect", xmin = gap[1], xmax = gap[2], ymin = -Inf, ymax = Inf,
                      fill = "grey93")
y_top <- max(c(trend$hi, gap_fe$hi)) * 1.05
# Arithmetic mean, as the manuscript text reports for 1970-75, 1985-94, and 2015-25
recent_mean <- mean(trend$index[trend$year %in% INDEX_RECENT])
count_color <- source_colors[["Hand-built (Nix)"]]
fe_span <- sprintf("%d–%s", min(FE_GAP_YEARS), str_sub(max(FE_GAP_YEARS), 3, 4))

p_trend <- ggplot(trend, aes(year)) +
  # A log axis cannot take -Inf, so this panel's shading starts just above zero
  annotate("rect", xmin = gap[1], xmax = gap[2], ymin = 1e-3, ymax = Inf, fill = "grey93") +
  annotate("text", x = mean(gap), y = y_top, size = 2.8, color = "grey30", vjust = 1,
           label = sprintf("Not rebuilt, %d–%d\nDashed: Fatal Encounters",
                           max(INDEX_EARLY) + 1, min(INDEX_RECENT) - 1)) +
  geom_hline(yintercept = 100, color = "grey70", linewidth = 0.4) +
  geom_ribbon(aes(ymin = lo, ymax = hi, group = segment), fill = count_color, alpha = 0.18) +
  geom_line(aes(y = index, group = segment), color = count_color, linewidth = 0.9) +
  geom_point(aes(y = index), color = count_color, size = 1.5) +
  geom_ribbon(data = gap_fe, aes(ymin = lo, ymax = hi), fill = fe_color, alpha = 0.12) +
  geom_line(data = gap_fe, aes(y = index), color = fe_color, linewidth = 0.7, linetype = "22") +
  geom_point(data = gap_fe, aes(y = index), color = fe_color, size = 1.2, shape = 21,
             fill = "white") +
  scale_x_continuous(breaks = x_breaks, limits = x_lim) +
  scale_y_continuous(trans = "log2", breaks = c(25, 50, 100, 200, 400, 800)) +
  coord_cartesian(ylim = c(min(c(trend$lo, gap_fe$lo)) * 0.95, y_top)) +
  labs(x = NULL, y = sprintf("Deaths a year\n(%d–%s = 100, log scale)", min(INDEX_BASE),
                             str_sub(max(INDEX_BASE), 3, 4)),
       title = str_wrap(sprintf(paste0(
         "In years agencies filed, the SHR's totals came to %s of the fatal police shootings counted here ",
         "before 1995, but only %s since 2015"),
         scales::percent(shr_early$shr_share, accuracy = 1),
         scales::percent(shr_recent$shr_share, accuracy = 1)), 62),
       subtitle = str_wrap(sprintf(paste0(
         "Top: deaths a year in the %d agencies of the analytic sample, design-weighted and scaled ",
         "so that %d–%s equals 100 (log scale), with 95%% CIs from a Poisson model with agency ",
         "fixed effects. They average about %.0f in 2015–25. Before 1985 only a few agencies, mostly large cities, ",
         "have counts, and those ran far higher, so the pre-registered pooled ratio over 1970–94 is %s. ",
         "Middle: the SHR's count as a share of the count used here, in years the agency filed; because the SHR ",
         "both misses deaths and adds some outside the counting rules, this is not a match rate ",
         "(Florida agencies filed none in 1997–2016). Bottom: the number of agencies with a count in each year. ",
         "The years %d–%d were not rebuilt. The dashed series there, which was not pre-registered ",
         "and enters no estimate, uses Fatal Encounters for the same agencies in %s, fit in a separate ",
         "model and, in the middle panel, as the denominator; it was compiled retrospectively and is ",
         "likely least complete in its earliest years."),
         n_distinct(own$agency_id), min(INDEX_BASE), str_sub(max(INDEX_BASE), 3, 4), recent_mean,
         sprintf("%.2f (95%% CI [%.2f, %.2f])", pc$est, pc$ci_lo, pc$ci_hi), max(INDEX_EARLY) + 1, min(INDEX_RECENT) - 1,
         fe_span), 100)) +
  theme_project() +
  theme(plot.title.position = "plot", plot.subtitle = element_text(size = 9),
        axis.text.x = element_blank())

p_cov <- ggplot(coverage, aes(year, share)) +
  gap_layer +
  geom_hline(yintercept = 1, color = "grey70", linewidth = 0.4) +
  geom_line(aes(group = segment), color = shr_color, linewidth = 0.8) +
  geom_point(color = shr_color, size = 1.5) +
  geom_line(data = coverage_fe, color = fe_color, linewidth = 0.7, linetype = "22") +
  geom_point(data = coverage_fe, color = fe_color, size = 1.2, shape = 21, fill = "white") +
  scale_x_continuous(breaks = x_breaks, limits = x_lim) +
  scale_y_continuous(labels = scales::percent,
                     limits = c(0, max(1.05, coverage$share, coverage_fe$share)),
                     breaks = c(0, 0.5, 1)) +
  labs(x = NULL, y = "SHR share\nof deaths") +
  theme_project(base_size = 10) +
  theme(axis.text.x = element_blank())

n_both <- bind_rows(agencies_by_year |> mutate(source = "count"),
                    fe_agencies |> mutate(source = "fe"))
p_n <- ggplot(n_both, aes(year, agencies, fill = source)) +
  gap_layer +
  geom_col(width = 0.8) +
  scale_fill_manual(values = c(count = "grey60", fe = "grey82"), guide = "none") +
  scale_x_continuous(breaks = x_breaks, limits = x_lim) +
  labs(x = NULL, y = "Agencies",
       caption = str_wrap(sprintf(paste0(
         "Counts are hand-built, or WaPo/MPV where 07 splices them in. The SHR share uses agency-years ",
         "where the agency filed (Florida agencies filed none in 1997–2016) and ends in %d; the drop after 2020 ",
         "coincides with the FBI's move to NIBRS. In %s the share's denominator is Fatal Encounters' ",
         "count, excluding deaths it describes as off-duty, self-inflicted or accidental. The LA County ",
         "Sheriff's 1985–90 period total has no yearly breakdown and is left out of this figure."),
         SHR_LAST, fe_span), 110)) +
  theme_project(base_size = 10) +
  theme(panel.grid.major.x = element_blank(), plot.caption = element_text(hjust = 0, size = 8),
        plot.caption.position = "plot")

# Three stacked panels: save_both takes one ggplot, so this figure is saved here
fig5_heights <- c(3.2, 1.3, 0.9)
record_caption("fig5_trend_shr", get_labs(p_trend)$title, get_labs(p_trend)$subtitle,
               get_labs(p_n)$caption)
ggsave(file.path(fig_dir, "fig5_trend_shr.png"),
       p_trend / p_cov / p_n + plot_layout(heights = fig5_heights),
       width = FIG_WIDTH, height = 6.4, dpi = 300, bg = "white")
strip_labs <- labs(title = NULL, subtitle = NULL, caption = NULL)
ggsave(file.path(ms_dir, "fig5_trend_shr.png"),
       (p_trend + strip_labs) / p_cov / (p_n + strip_labs) + plot_layout(heights = fig5_heights),
       width = FIG_WIDTH, height = 5.4, dpi = 300, bg = "white")

# 7. Fig A1: robustness ------------------------------------------------------------
run_order <- c("Main",
               "Newspaper years raised to SHR where higher (upper bound)",
               "Excluding paper-stated years",
               "Excluding the 4 largest departments",
               "Excluding LASD (recall deviation)",
               "Adding the agencies rebuilt before the protocol but not drawn (weight 1; in-frame ones also in their pools)",
               "Finite-population correction (certainty agencies fixed)",
               "Typical agency: all-zero agencies kept as no change",
               "Typical agency: continuity correction only for agencies with a zero era",
               "Early era 1985-94 only (not pre-registered)",
               "Early newspaper years raised to a capture-recapture estimate (not pre-registered)",
               "Deaths per SHR homicide, years filed through 2020 (not pre-registered)",
               "Recent era from WaPo throughout 2015-24 (not pre-registered)",
               "Multi-agency WaPo deaths credited 1/k to each agency (not pre-registered)")
stopifnot(setequal(run_order, unique(estimates$run)))
# Runs added after the results sit at the bottom, below a rule
n_post_hoc <- sum(str_detect(run_order, "not pre-registered"))
# Agencies the "adding" run brings in: its count-run agencies beyond the main 52
n_added <- estimates |> filter(str_starts(run, "Adding"), estimand == "pooled", measure == "count") |>
  pull(agencies) - nrow(informative)
stopifnot(length(n_added) == 1, n_added > 0)
rob <- estimates |>
  mutate(run_lab = run |>
           str_replace("^Adding the agencies rebuilt before the protocol but not drawn.*$",
                       sprintf("Adding the %d agencies rebuilt before the protocol", n_added)) |>
           str_replace("paper-stated years", "printed-tally years") |>   # the manuscript's term
           str_remove("^Typical agency: ") |>
           str_to_sentence() |>
           str_replace("\\blasd\\b", "LASD") |>
           str_replace("\\bshr\\b", "SHR") |>
           str_replace("1985-94", "1985–94") |>
           str_replace("2015-24", "2015–24") |>
           str_replace("\\bwapo\\b", "WaPo") |>
           str_remove(fixed(" (not pre-registered)")) |>
           str_wrap(34),
         run_lab = fct_rev(factor(run_lab, levels = unique(run_lab[order(match(run, run_order))]))),
         estimand_lab = if_else(estimand == "pooled", "Pooled ratio", "Typical-agency ratio"),
         measure_lab = case_when(measure == "count" ~ "Deaths a year",
                                 measure == "rate" ~ "Deaths per 100,000 residents",
                                 measure == "per homicide" ~ "Deaths per homicide"),
         measure_lab = factor(measure_lab, c("Deaths a year", "Deaths per 100,000 residents",
                                             "Deaths per homicide")))
stopifnot(!anyNA(rob$measure_lab),
          all(str_detect(tail(run_order, n_post_hoc), "not pre-registered")))
p_rob <- ggplot(rob, aes(est, run_lab, color = measure_lab)) +
  geom_vline(xintercept = 1, color = "grey60", linewidth = 0.4) +
  geom_hline(yintercept = n_post_hoc + 0.5, color = "grey50", linewidth = 0.3, linetype = "22") +
  geom_errorbar(aes(xmin = ci_lo, xmax = ci_hi), width = 0, orientation = "y", linewidth = 0.8,
                 position = position_dodge(width = 0.6)) +
  geom_point(size = 2, position = position_dodge(width = 0.6)) +
  facet_wrap(~estimand_lab) +
  scale_color_manual(values = c("Deaths a year" = "grey25",
                                "Deaths per 100,000 residents" = source_colors[["Hand-built (Nix)"]],
                                "Deaths per homicide" = newspaper_color),
                     name = NULL) +
  scale_x_continuous(trans = "log", breaks = c(0.5, 0.75, 1, 1.5, 2, 3),
                     labels = c("0.5", "0.75", "1", "1.5", "2", "3")) +
  labs(x = "Ratio, recent era to early era (log scale, 95% CI)", y = NULL,
       title = str_wrap(paste0("The typical-agency ratio stays above 1.00 in every sensitivity run; the pooled ratio ",
                               "depends on a few large departments and on the early 1970s"), 70),
       subtitle = str_wrap(paste0(
         "The pooled ratio rises without the four largest departments, and when the early era ",
         "starts in 1985, since a few large cities ran far higher in the 1970s. Runs below the ",
         "dashed rule were added after the results and were not pre-registered. Zero-handling ",
         "runs apply to the typical-agency ratio only."), 100)) +
  theme_project(base_size = 10) +
  theme(plot.title.position = "plot", plot.subtitle = element_text(size = 8.5),
        panel.grid.major.y = element_blank(), legend.position = "top",
        legend.justification = "left", axis.text.y = element_text(size = 8))

save_both(p_rob, "figA1_robustness", height = 7.6, ms_height = 6.8)

# 8. Export ----------------------------------------------------------------------
write_csv(trend |>
            select(year, agencies, est, se, index, lo, hi) |>
            left_join(coverage |> select(year, shr_agency_years = agencies, deaths, shr_deaths,
                                         shr_share = share), by = "year") |>
            mutate(across(where(is.double), \(x) round(x, 4))),
          file.path(tab_dir, "sample_trend_index.csv"))
write_csv(gap_fe |>
            select(year, agencies, est, se, index, lo, hi) |>
            left_join(coverage_fe |> select(year, shr_agency_years = agencies, fe_deaths = deaths,
                                            shr_deaths, shr_share = share), by = "year") |>
            mutate(era_year_drift = fe_drift$max_abs,
                   across(where(is.double), \(x) round(x, 4))),
          file.path(tab_dir, "sample_trend_index_fe.csv"))
caption_tbl <- bind_rows(captions)
stopifnot(nrow(caption_tbl) == 6, !anyNA(caption_tbl$title),
          all(file.exists(file.path(ms_dir, paste0(caption_tbl$figure, ".png")))))
write_csv(caption_tbl, file.path(tab_dir, "sample_figure_captions.csv"))

message("10: six figures; index from ", n_distinct(own$agency_id), " agencies; 2015-25 mean ",
        round(recent_mean), " vs. ", min(INDEX_BASE), "-", max(INDEX_BASE), " = 100")
