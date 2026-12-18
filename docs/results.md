# Results from the pre-registered sample

[← Back to the README](../README.md)

Of the 56 drawn agencies, 54 have at least five years of data in each era and enter the comparison. Polk County SO (FL) and Baltimore County PD (MD) fall short, because their papers enter NewsBank in August and September 1990. No agency was dropped for low recall. The LA County Sheriff is below the 70% line, but it enters on the *Daily News* period total under an approved deviation (see below). The Stark County SO (OH) and the Amherst (NY) PD had no deaths in either era, so they carry no information about change and are set aside. That leaves 52 agencies, with 3,025 deaths before 1995 and 1,585 since 2015.

![The 56 drawn agencies](../output/figures/fig1_sample_map.png)

The protocol fixed two estimands in advance, each in counts and in rates per 100,000 residents:

| | Counts | Rates per 100,000 |
|---|---|---|
| **Pooled ratio** (pre-registered fixed-effects Poisson) | 0.97 (95% CI 0.69–1.35) | 0.83 (0.61–1.13) |
| Ratio of total deaths per year, recent over early (not pre-registered) | 1.12 (0.81–1.54) | 0.94 (0.70–1.25) |
| **Typical-agency ratio:** the change in the typical agency | 2.01 (1.40–2.89) | 1.71 (1.28–2.27) |

**Two versions of the pooled ratio.** The protocol describes the pooled ratio as recent deaths per year over early deaths per year, pooled across agencies, and names a Poisson model with agency fixed effects to estimate it. The two coincide only when every agency's early and recent eras have the same relative length. Here early eras run from 5 to 25 years, and the Poisson gives more weight to agencies observed longer: New York, Los Angeles, Chicago, Philadelphia, and Dallas, all of which declined. The ratio of the design-weighted totals is therefore higher (1.12). Neither version excludes 1. With a common 1985–94 early era the two nearly coincide (1.20 and 1.23).

![Pooled and typical-agency ratios](../output/figures/fig2_estimates.png)

**The two answers diverge, as the protocol expected.**
- **Pooled across agencies,** fatal police shootings are about where they were before 1995: 3% lower in counts, and 17% lower per resident. Neither difference is distinguishable from no change.
- **The pooled ratio is dominated by a few very large departments.** New York, Chicago, Philadelphia, Dallas, and the LAPD kill far fewer people now than they did then. Without the four largest departments (New York, Los Angeles, Chicago, and Houston), the pooled ratio rises to 1.39 (1.02–1.88).
- **The typical agency in the universe kills about twice as many people a year now as before 1995** (1.7 times as many per resident). Many of the agencies that rose are fast-growing suburban and Sun Belt departments: Aurora (CO), Colorado Springs, Harris County, San Antonio, and the Lexington County (SC) SO.
- **Agency by agency** (exact Poisson test of the two eras' yearly counts, p < .05), 11 of the 52 agencies kill clearly fewer people now, 13 clearly more, and in 28 the change is too small to tell from chance. In rates per resident, the split is 12 fewer, 11 more, and 29 the same.

**Why the two answers differ.** Most of the largest departments had high rates before 1995 and fell. Most of the smaller ones rose. The pooled ratio weights agencies by their deaths, so it follows the large departments. The typical-agency ratio gives each agency equal say (within its stratum's weight), so it follows the many smaller ones.

![Each agency's rate before 1995 and since 2015](../output/figures/fig3_rate_scatter.png)

![Rates then and now, agency by agency](../output/figures/fig4_then_vs_now.png)

**What these estimates generalize to.** The sample stands for the 155 frame agencies with a usable newspaper archive, not for every agency that served 100,000 people. Compared with the 154 agencies without a usable archive, those agencies had higher SHR rates of police killings in 1985–94: an agency average of 0.26 vs. 0.16 per 100,000 a year (Wilcoxon p < .001). Their *Post* rates in 2015–24 are about the same (0.45 vs. 0.44, p = .82). So agencies with an archive started higher and ended about level with the rest. If the SHR's 1985–94 rates track the true ones, the agencies left out fell less (or rose more), and limiting the study to agencies with an archive tilts the estimates toward a decline.

The 11 certainty agencies with no usable archive are listed with their SHR, Fatal Encounters, and *Post* counts in [`sample_certainty_unusable.csv`](../output/tables/sample_certainty_unusable.csv): Suffolk County, Detroit, Nassau County, Phoenix, Honolulu, Jacksonville, Memphis, Las Vegas, Boston, El Paso, and Nashville.

**Robustness.** No pre-registered sensitivity run changes either estimand's direction:

| Run | Pooled (counts) | Typical agency (counts) |
|---|---|---|
| Main | 0.97 (0.69–1.35) | 2.01 (1.40–2.89) |
| Newspaper years raised to SHR's count where SHR is higher (upper bound) | 0.93 (0.67–1.27) | 1.84 (1.27–2.67) |
| Excluding paper-stated years | 0.97 (0.68–1.39) | 1.91 (1.34–2.73) |
| Excluding the four largest departments | 1.39 (1.02–1.88) | 2.10 (1.45–3.04) |
| Adding the 21 agencies rebuilt but not drawn (20 before the protocol, plus Lansing; departure 10) | 1.03 (0.76–1.39) | 1.98 (1.45–2.72) |
| Excluding the LA County Sheriff | 0.98 (0.69–1.40) | 2.03 (1.41–2.92) |

All of these runs, the rate versions, and the zero-handling and finite-population alternatives are in [`sample_estimates.csv`](../output/tables/sample_estimates.csv). Treating the certainty agencies as fixed rather than as random draws narrows the pooled interval to 0.86–1.09 (counts) and 0.74–0.92 (rates).

**One check that was not pre-registered: when the early era starts.** The protocol's early era runs from 1970, wherever an existing series reaches that far. Only a few large cities do, and they killed far more people in the early 1970s than later (Figure 5). This check was added after the results were in: cut the early era to 1985–94, the years nearly every sampled agency has. All 54 agencies still enter.
- The pooled ratio rises to 1.20 (0.91–1.59) in counts, and to 1.01 (0.79–1.31) in rates.
- The typical-agency ratio does not move: 2.01 (1.40–2.88).

So against the late 1980s and early 1990s, the pooled count is somewhat higher now, not level. The pre-registered estimate of about no change rests partly on the early 1970s in a handful of cities.

**Two more checks added after the results (not pre-registered).**

- **How many early deaths did both the newspaper and the SHR miss?** This is a two-list capture-recapture check. It covers the 271 early agency-years, in 42 agencies, that were rebuilt case by case from a newspaper and where the agency also filed SHR.
  - Every newspaper case is listed, with the deaths left out and why, in [`early_cases.csv`](../data/historical/early_cases.csv). Names are omitted.
  - Each of SHR's 293 police killings in those years was matched to a case by month and, where both give them, age and sex:
    - 197 match a counted death;
    - 35 match a death left out (off-duty officers, other agencies, suicides);
    - 61 match nothing and are taken as deaths the paper missed.
  - Chapman's estimator, agency by agency, puts the true total at about 410 (95% CI 381–440) against the papers' 299, so 37% more. Every match decision is in [`sample_capture_recapture_matches.csv`](../output/tables/sample_capture_recapture_matches.csv).
  - Raising those years accordingly gives:
    - pooled ratio 0.90 (0.65–1.23);
    - typical-agency ratio 1.77 (1.16–2.69).
  - Both lists largely depend on the department making the death public, so this is still a floor.
- **Police killings per homicide.** The denominator is the agency's SHR murder victims, in years it filed SHR, through 2020 (the FBI's switch to NIBRS in 2021 left many SHR files incomplete). It covers 47 agencies.
  - Police killed 2.10 people per 100 murders before 1995, and 2.77 in 2015–20.
  - Pooled ratio per homicide: 1.60 (1.28–1.99).
  - Typical-agency ratio per homicide: 2.15 (1.46–3.16).
  - Homicide fell steeply in the largest cities, and police killings fell less, so relative to crime even the pooled ratio is above 1.

Both are in [`sample_capture_recapture.csv`](../output/tables/sample_capture_recapture.csv), [`sample_homicide_check.csv`](../output/tables/sample_homicide_check.csv), and [`sample_estimates.csv`](../output/tables/sample_estimates.csv), and below the dashed rule in the figure.

**Checks added in December 2026 (not pre-registered).**

- **Recent era from WaPo alone.** For 2015–22, the hand-built count is used where one exists. Of the 594 recent agency-years, 252 come from the hand-built series, 288 from WaPo, and 54 from MPV. In 24 hand-built years, spread over 10 agencies, the count differs from WaPo's (924 deaths vs. 901 over the hand-built years WaPo covers). The largest gaps are Houston, NYPD, and Dallas (department records) and Cobb County (the *AJC* database). Using WaPo for every 2015–24 year gives a pooled ratio of 0.96 (0.69–1.34) and a typical-agency ratio of 2.02 (1.41–2.90). Agency detail: [`sample_recent_sources.csv`](../output/tables/sample_recent_sources.csv).
- **Multi-agency deaths.** WaPo credits a death to every agency it lists; the early rule credits only agencies whose officer fired. Of 1,417 WaPo deaths credited to the analytic sample, 71 (5.0%) list more than one agency (9.7% for sampled agencies, 3.5% for certainty agencies). Crediting each 1/*k* gives a pooled ratio of 0.95 (0.68–1.32) and a typical-agency ratio of 1.93 (1.35–2.76).
- **Missed early deaths.** The typical-agency ratio leans on agencies with few early deaths (11 of 52 had two or fewer; 38% of the design weight). A proportional shortfall barely moves it (1.51, 1.03–2.21, at 70% recall everywhere). A fixed shortfall does: adding one missed death to every agency's early era gives 1.50 (1.11–2.02), and adding two gives 1.22 (0.93–1.61). The lower bound reaches 1 at about 1.6 added deaths per agency in counts and 1.1 per resident. The capture-recapture check above adds a mean of 2.7 deaths per agency but a median of 0, and the typical-agency ratio survives it. Grid: [`sample_undercount_stress.csv`](../output/tables/sample_undercount_stress.csv).

![Every robustness run](../output/figures/figA1_robustness.png)

**How much the SHR misses (RQ3).** In the agency-years where both exist, the SHR records 94% of the deaths counted here before 1995 (2,057 of 2,196), but only 56% since 2015 (760 of 1,358). Limited to the 51 agencies with SHR filings in both eras, the figures are 94% and 57%. The SHR's undercount grew, so any comparison of eras built on the SHR alone will overstate the decline.

![The sample's year-by-year counts beside the SHR](../output/figures/fig5_trend_shr.png)

**Method.** The pooled ratio comes from a design-weighted Poisson model with agency fixed effects. The typical-agency ratio is the design-weighted mean of each agency's log rate ratio, with 0.5 added to each era's count so that agencies with a zero era still have a ratio.
- **Variance:** both are linearization estimates, stratified and clustered on agency, with intervals from *t* on the design's 45 degrees of freedom.
- **Population:** the SHR's median population served in 1985–94 and in 2015–24.
- **Per-agency results:** [`sample_agencies.csv`](../output/tables/sample_agencies.csv). Every number in this section is in [`sample_summary.csv`](../output/tables/sample_summary.csv), [`sample_estimates.csv`](../output/tables/sample_estimates.csv), [`sample_representativeness.csv`](../output/tables/sample_representativeness.csv), and [`sample_shr_undercount.csv`](../output/tables/sample_shr_undercount.csv), all written by [`scripts/09_sample_analysis.R`](../scripts/09_sample_analysis.R).

### Departures from the protocol

These are the departures from protocol v1.0, and the choices the protocol left open, made during collection and analysis:

1. **LA County Sheriff below the recall line.** Recall in a later window was 29%, under the 70% non-respondent rule. The agency was instead entered on the *Daily News*'s period total (75 deaths, January 1985 to July 1990, from its review of every deputy shooting) plus Special Counsel Bobb's 1991–94 counts. The period total enters with its 5.57 years of exposure. A run excluding the agency is reported.
2. **Recall windows.** The protocol said the window would "usually" be 2000–05. That was the window for 22 of the 42 agencies with a measured recall. For the other 20 it differed, mostly running later (as late as 2014), because 2000–05 had too few Fatal Encounters cases. Recall counts a Fatal Encounters death as found when the paper reports the event, even without naming the person.
3. **The 50-hit rule.** The coverage audit's bar was at least 50 stories a year mentioning the agency. During collection it was also applied to sources and recall windows: a paper below that bar in a given span was not used, either to fill years or to measure recall.
4. **Recall that could not be measured.** The protocol allowed a paper-stated count to stand in where Fatal Encounters had too few cases. Six agencies had no usable recall window, and each was kept on a check recorded in [`recall_checks.csv`](../data/historical/recall_checks.csv):
   - **Montgomery County and Prince George's County (MD):** the *Washington Times* falls below the 50-hit bar after 2000. The checks are agreement with SHR, a county homicide tally, and paper-stated year totals.
   - **Stark County (OH) and Amherst (NY):** no agency-specific cases to test. Stark rests on agreement with SHR. Amherst rests on the *Buffalo News* finding 11 of 11 Erie County police deaths.
   - **Worcester (MA):** no agency-specific cases to test. The *Telegram & Gazette* found 6 of 6 Fatal Encounters deaths by other Worcester County agencies.
   - **Volusia County (FL):** Fatal Encounters lists no Volusia deaths before 2006, and the *Orlando Sentinel* thins out of NewsBank after 2002. The same channels found 6 of 6 Orange County SO deaths in 2000–03.

   Recall does not apply to the eight agencies whose pre-1995 counts are department or paper-stated series.
5. **Partial years count as fractions toward the five-year rule.** A paper that enters NewsBank mid-year gives a partial year of exposure. Polk County (4.4 exposure-years) and Baltimore County (4.3) fall short for this reason.
6. **Agencies that fail the five-year rule are handled like non-respondents.** In a sampled stratum, the remaining agencies' weights are scaled up to the stratum's usable pool (South, 100–250k: 38 over 6, not 38 over 7). Baltimore County is a certainty agency, so it simply drops out.
7. **A merged agency.** Louisville PD was drawn. Its series sums the Louisville PD and the Jefferson County PD into today's Louisville Metro PD, and its 1985–94 population sums both.
8. **Analysis choices the protocol left open:**
   - the 0.5 continuity correction, applied to every agency;
   - all-zero agencies set aside;
   - no finite-population correction in the main variance;
   - paper-stated years identified from the evidence log ([`sample_paper_stated_years.csv`](../output/tables/sample_paper_stated_years.csv));
   - the Wilcoxon test for representativeness;
   - the 2012 LEAIC population for Volusia County's recent era, because Florida files no SHR.

   Alternatives to the first three are in [`sample_estimates.csv`](../output/tables/sample_estimates.csv).
9. **Added analyses:** a run excluding the LA County Sheriff, the finite-population run, two zero-handling runs, and the SHR comparison limited to the same agencies in both eras. Added after the results and not pre-registered: the 1985–94 early era, the capture-recapture run, and police killings per homicide.
10. **Lansing (MI) joins the non-drawn agencies.** After the protocol was deposited, Lansing PD's own shooting list (1970–2020, from OpenPoliceData) gave it both eras. Lansing was in the frame, but the coverage audit found no in-state paper for it, so it was outside the draw's universe and could not have been sampled. It is added to the run that adds the non-drawn agencies, which now has 21 agencies rather than the protocol's 20. It enters no other estimate.
