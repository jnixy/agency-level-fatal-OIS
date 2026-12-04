# The full panel: long-run trend, source comparison, coverage, and caveats

[← Back to the README](../README.md)

> **Superseded headline.** The trend and then-vs-now numbers in the first section come from the agencies rebuilt *before* the pre-registered protocol (a convenience sample chosen for having a usable newspaper archive). The protocol's random sample replaces them; see [results.md](results.md). This page is kept because the source comparisons, coverage table, and caveats describe the full panel.

## What these data can show

Are police killing more people now than in decades past? National data can't answer that, because they only start in 2000 (Fatal Encounters), 2013 (MPV), or 2015 (WaPo). But many agencies can be followed back further, and comparing each agency only to itself avoids mistaking changes in *which* agencies are observed for changes in killings.

![Within-agency trend in fatal police shootings](../output/figures/trend_index.png)

**How the trend is estimated.** The solid line comes from a Poisson model with agency fixed effects, fit to all 435 hand-built agencies in the index. It compares each agency with itself, so agencies entering or leaving the data don't move the line. Most hand-built counts for 2015 onward were taken from WaPo in the first place (see [Background](sources.md#background)), so WaPo fills 2015–24 wherever an agency has no hand-built count; the hand-built series end in 2022. MPV on-duty counts fill 2025 for series that reach 2024. Two hand-built series are left out because they mix in nonfatal shootings, Las Vegas and Cincinnati; WaPo stands in for both from 2015.

**How far back it reaches.** Before 2000, the solid line rests on only 4–75 departments, mostly large cities. It describes big cities, not the country. The [coverage figure](#coverage-figure) below shows exactly which agency-years each source covers.

**What it shows.** The headline compares one fixed set of agencies: the 72 with at least five years of data both before 1995 and since 2015, shown as the dashed line. In those agencies, fatal police shootings since 2015 run 20% below their 1970–1994 level (ratio 0.80, 95% CI 0.58–1.09). Two more agencies, the Stark County (OH) Sheriff's Office and the Amherst (NY) Police Department, have enough years in both eras but no deaths in either, so they add no information to the ratio and are set aside.

![Then vs. now in 72 long-running agencies](../output/figures/then_vs_now.png)

**Then vs. now.** In the same 72 agencies, 13 kill clearly fewer people a year now than before 1995, 25 kill clearly more, and in 34 the change is too small to tell from chance (exact Poisson test of the two eras' yearly rates, p < .05). The drops are largest in New York, Chicago, and Los Angeles; the biggest increases are in San Antonio, Harris County, and Austin. These are raw counts, not rates per resident: some of these cities grew, while others, like St. Louis and Philadelphia, shrank.

**What the newspaper years do to the headline.** Sixty-one of the 72 agencies include years taken from newspapers, and 56 of them qualify only because of those years.
- Dropping every newspaper year leaves 16 agencies and a ratio of 0.50 (95% CI 0.34–0.73). The 11 agencies with no newspaper years give 0.49 (0.27–0.90).
- The 59 agencies rebuilt from newspapers come out at 1.30 (0.98–1.72) on their own. Chicago and Los Angeles are set aside here, because their newspaper years are department counts the papers printed and their size swamps the pool. So the rebuilt agencies, many of them fast-growing Sun Belt departments, lean toward killing more people now than before 1995, though the interval includes no change.

The reconstructions are floors, because a search can miss deaths but can't invent them. As an upper bound, raising each newspaper year to SHR's count wherever SHR is higher (an overcorrection, since SHR also counts off-duty killings) moves the headline only to 0.77 (0.57–1.04), and the 59 rebuilt agencies to 1.19 (0.91–1.55). Every run is in [`era_ratio_sensitivity.csv`](../output/tables/era_ratio_sensitivity.csv).

<a name="coverage-figure"></a>

![Agencies with data before 2000](../output/figures/coverage_tiles.png)

**Reach.** The 82 agencies above carry the long-run record back before 2000. Each year shows the first source that covers it: newspaper reconstruction (orange), other hand-built sources (dark blue), WaPo or MPV where there is no hand-built count (light blue), and Fatal Encounters alone (grey; FE is not used in the trend figures). Blank years are true gaps. Overall, the hand-built agencies were involved in at least 34% of everyone shot and killed by police in WaPo's data, 2015–2024 ("at least" because deaths are matched through each WaPo agency's primary ORI, so some matches are missed).

Numbers in this section come from [`trend_summary.csv`](../output/tables/trend_summary.csv), [`trend_index.csv`](../output/tables/trend_index.csv), [`then_vs_now.csv`](../output/tables/then_vs_now.csv), [`era_ratio_sensitivity.csv`](../output/tables/era_ratio_sensitivity.csv), and [`coverage_share.csv`](../output/tables/coverage_share.csv), all written by [`scripts/07_figures_trends.R`](../scripts/07_figures_trends.R).

## How the sources compare

Where they overlap, the sources mostly agree. Each row compares a national source with the hand-built counts, over the agency-years both cover. The windows end in 2022 because that is where the hand-built series end, not where the national sources do (MPV runs to the present):

| Compared with the hand-built counts | Years both cover | Agency-years | Its total deaths | Same count, in years either recorded a death |
|---|---|---:|---|---:|
| *Washington Post*, against hand-built counts not taken from WaPo | 2015–2022 | 1,688 | 4.2% fewer | 74% |
| Fatal Encounters | 2000–2021 | 5,595 | 1.3% fewer | 69% |
| Mapping Police Violence (on-duty) | 2013–2022 | 3,357 | 2.2% fewer | 71% |
| FBI SHR | 1976–2022 | 3,769 | 26.3% fewer | 33% |

Most agency-years have no deaths in either source, which makes any two sources look alike. The last column drops those years, so it's the tougher test. Most hand-built counts for 2015–22 were copied from WaPo, so the WaPo row uses only the agency-years whose counts came from another documented source: the Georgia, Minnesota, and Hawaii newspaper databases and the NYPD, San Francisco, Houston, Dallas, and Springfield (MO) department data ([`nix_nonwapo_sources.csv`](../data/crosswalks/nix_nonwapo_sources.csv)). Against all hand-built counts, which are mostly WaPo's own, WaPo matches in 87% of years with a death.
- **FE runs about 9% above WaPo** in the hand-built agencies, 2015–2021.
- **MPV's gap drifts:** 8–10% below the hand-built counts in 2013–15, and 3–9% above in 2020–22 ([`mpv_drift.csv`](../output/tables/mpv_drift.csv)). That's why the trend figures prefer WaPo where it exists.
- Agencies that WaPo lists under several ORIs (mostly state police) are left out.

Correlations and every pairing of the national sources are in [`source_agreement.csv`](../output/tables/source_agreement.csv). The agencies where the sources disagree most are listed in [`source_disagreements.csv`](../output/tables/source_disagreements.csv).

**SHR runs low, and lower after 2000.** In the agency-years both cover, SHR has about 9% fewer deaths than the hand-built counts in each decade from the 1970s through the 1990s. It has 29% fewer in the 2000s, 30% in the 2010s, and 45% in 2020–22 ([`shr_benchmark.csv`](../output/tables/shr_benchmark.csv)). That isn't a fixed set of agencies, though: it grows from a few dozen big cities to 350+ after 2000. Against WaPo, FE, and MPV, SHR is 42–57% low.

Some agencies report other homicides to SHR but not their own officers' killings, which produces false zeros. New York's SHR reports list no police killings in 2007–14 (84 by the hand-built count), and Chicago's list none from 2016 on (38 in 2016–22). SHR also files a death under the reporting agency, which is sometimes the investigating agency rather than the one whose officer fired. Treat `n_shr` as a lower bound, and don't read its zeros as zero.

Against the newspaper reconstructions, SHR runs a little high, as you'd expect: it also counts off-duty killings, and a newspaper search can miss a death. In the agency-years both cover, the reconstructions count 816 deaths and SHR 817, with identical counts in 358 of 582.

![The four largest departments, five sources](../output/figures/four_largest.png)

The four largest local departments show how the series line up, and SHR's false zeros for New York and Chicago.

## Coverage

| Decade | Agencies with hand-built data | WaPo | FE | MPV | SHR |
|---|---:|---:|---:|---:|---:|
| 1969 | 1 (Chicago) | — | — | — | — |
| 1970s | 4–15 | — | — | — | 1,761–1,930 (1976+) |
| 1980s | 14–57 | — | — | — | 1,695–1,960 |
| 1990s | 40–78 | — | — | — | 1,459–1,819 |
| 2000s | 114–172 | — | 2,967 | — | 1,524–1,722 |
| 2010s | 361–369 | 3,649 (2015+) | 2,967 | 4,623 (2013+) | 1,585–1,841 |
| 2020s | 225–368 (through 2022) | 3,649 (through 2024) | 2,967 (through 2021) | 4,623 (through 2025) | 1,864–2,099 (through 2024) |

The WaPo, FE, and MPV columns count agencies with an ORI. WaPo and MPV are national censuses, so an agency gets a zero from each where that source recorded no deaths. There is one exception: agencies known only from MPV get NA for WaPo rather than zero, because WaPo having no agency with that code can reflect a coding difference. The FE column counts linked agencies only. The SHR column counts panel agencies that filed any SHR record that year.

## Caveats

1. **Any mistakes are mine.** I did my best to make sure the data permit apples-to-apples comparisons. Each number *should* represent a person fatally shot by an on-duty officer. A few exceptions are known:
   - **Cincinnati before 2015 and all of LVMPD** count fatal and nonfatal shootings together (animal shootings excluded). That's why Cincinnati is the big outlier in [`output/figures/source_agreement.png`](../output/figures/source_agreement.png).
   - **LA County Sheriff, Jan 1985 – Jul 1990,** is a period total, not yearly counts: 75 people killed in on-duty deputy shootings, from a *Daily News* study of every such shooting in that span (Oct. 7, 1990). It enters only the then-vs-now comparison, weighted by its 5.57 years of exposure, and is not used in the year-by-year index. See `data/historical/period_totals.csv`.
   - **Athens-Clarke 2019:** the hand-built count (5) equals WaPo's police department and sheriff's office combined. The AJC data may combine the two agencies.
2. **Blank is not zero** in the hand-built series. A blank means I have no data for that agency-year.
3. **How the national sources are counted:**
   - **WaPo and MPV zeros are mostly real.** Both are national censuses, so an agency with no record in a year gets 0. The exception is an agency one source files under a different ORI than the other. The MPV alias and code mappings fix the cases that can be detected, and agencies known only from MPV get NA for WaPo.
   - **FE zeros are real only for linked agencies.** For an agency linked to FE, 0 means no FE deaths that year. An agency never linked to FE is left NA, because a missed name match is not a zero.
   - **Pre-2013 FE is less reliable.** It was assembled after the fact from news reports, so treat the early years with more caution than WaPo.
   - **FE's "Deadly force" code is not purely on-duty police shootings.** About 5% of the deaths it keeps have descriptions mentioning a self-inflicted, accidental, or off-duty shooting. Examples include murder-suicides by off-duty officers and a training accident. Some of these are legitimate police shootings (an off-duty officer stopping a robbery), so they are flagged in `n_fe_flagged`, not dropped. Subtract `n_fe_flagged` for a conservative count. Flagged deaths explain roughly half of FE's excess over WaPo.
4. **Multi-agency incidents.** In WaPo, FE, and MPV, a death involving several agencies counts once for each agency listed. `n_fe_multi` and `n_mpv_multi` report how many of an agency's deaths were shared. Don't sum the national columns across agencies and call it a national total.
5. **Agencies WaPo lists under several ORIs** (mostly state police and highway patrols) are each assigned one primary ORI and flagged `wapo_multi_ori`. WaPo also splits Georgia State Patrol into two records; both are assigned to GAGSP00 (see `scripts/02_wapo.R`).
6. **Off-duty killings.** The hand-built series counts on-duty shootings. MPV includes off-duty killings in `n_mpv` and counts them in `n_mpv_offduty`; subtract them to match the hand-built definition. WaPo excludes fatal shootings by off-duty officers ([WaPo README](https://github.com/washingtonpost/data-police-shootings)), so it already matches the hand-built definition.
7. **MPV coverage has grown over time** (see [How the sources compare](#how-the-sources-compare)), so trends built only from MPV may overstate recent increases.
8. **SHR undercounts, by different amounts in different decades, and its zeros can be false** (see [How the sources compare](#how-the-sources-compare)). Its 2021 count is also depressed by the FBI's move to NIBRS.
