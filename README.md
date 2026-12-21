# agency-level-fatal-OIS

Annual counts of people shot and killed by on-duty police, by agency, going back as far as the records allow. The hand-built series cover 440 agencies, starting in 1969 for Chicago. They sit beside four national sources: [*The Washington Post*'s Fatal Force](https://github.com/washingtonpost/data-police-shootings) (2015–2024), [Fatal Encounters](https://fatalencounters.org/) (2000–2021), [Mapping Police Violence](https://mappingpoliceviolence.org/) (2013–present), and the FBI's Supplementary Homicide Reports (SHR, 1976–2024). Every series is keyed to the agency's FBI ORI code.

## Do police kill more people now than before 1995?

A pre-registered study (paper in preparation) answers this for the same agencies in both eras. The [protocol](https://doi.org/10.5281/zenodo.24248721) was deposited before most of the data were collected. It defined a stratified random sample of agencies that served at least 100,000 people in 1985–94 and have a searchable local newspaper archive. Each agency's deaths before 1995 were rebuilt from newspapers and department records, then compared with its own deaths in 2015–2025. Fifty-four of the 56 drawn agencies enter the comparison, and the 52 that killed anyone in either era form the analytic sample.

- **Counted by deaths, there is no clear change.** The pre-registered pooled ratio (a fixed-effects Poisson) is 0.97 (95% CI 0.69–1.35); the ratio of total deaths per year, recent over early, is 1.12 (0.81–1.54). The two differ because the Poisson gives more weight to agencies observed longer. New York, Chicago, and Los Angeles kill far fewer people than they did, and they dominate the total.
- **Counted by agencies, the typical agency kills about twice as many people a year now:** a ratio of 2.01 (1.40–2.89). This holds across every pre-registered sensitivity check, though its interval would include 1 if the newspapers missed as few as one or two early deaths in every agency.
- **The SHR's coverage collapsed.** It recorded 94% of the deaths counted here before 1995, but only 56% since 2015. A trend built on the SHR alone overstates the decline.

![Pooled and typical-agency ratios](output/figures/fig2_estimates.png)

Full results, robustness checks, and every departure from the protocol are in [`docs/results.md`](docs/results.md).

## Get the data

- [`output/agency_year_panel.csv`](output/agency_year_panel.csv): the merged panel, one row per agency-year (4,624 agencies, 1969–2025). Variables are documented in [`CODEBOOK.md`](CODEBOOK.md).
- [`agency-level-fatal-ois.csv`](agency-level-fatal-ois.csv): the original hand-built file, wide, with one column per agency.
- [`output/tables/sample_agencies.csv`](output/tables/sample_agencies.csv): the 56 sampled agencies, with each era's deaths, years, and population.
- [`data/historical/`](data/historical/): every newspaper-rebuilt death and exclusion, with its source.

Read the caveats in [`docs/full_panel.md`](docs/full_panel.md#caveats) before you use the panel. In particular, blank is not zero in the hand-built series, and the SHR's zeros are often false.

## Reproduce

You need R (≥ 4.3) and the packages `tidyverse`, `here`, `janitor`, `digest`, `scales`, `fixest`, `patchwork`, `survey`, `sf`, `usmap`, and `ggrepel`. Four inputs are linked rather than redistributed: Fatal Encounters, the MPV snapshot, Kaplan's SHR files, and the ICPSR agency crosswalk. [`data/README.md`](data/README.md) says where to get each. Then, from the project root:

```sh
python tools/fetch_mpv/fetch_mpv.py   # optional: a newer MPV snapshot
Rscript scripts/00_run_all.R
```

Each run records the R and package versions it used in [`output/session_info.txt`](output/session_info.txt). The published outputs were produced with the versions listed there.

| Scripts | What they do |
|---|---|
| `01`–`05` | Build the panel from the hand-built file, WaPo, FE, MPV, and SHR |
| `06`–`07` | Source-comparison, trend, and coverage figures for the full panel |
| `08`, `08b`, `08c` | Sampling frame, coverage audit, and sample draw (seed 20261115) |
| `09`–`10` | The pre-registered analysis and its figures |

## What's where

| Path | Contents |
|---|---|
| `scripts/` | The R pipeline |
| `data/` | Raw inputs (where redistributable), crosswalks, and the newspaper reconstructions |
| `output/` | The panel, tables, and figures |
| `tools/` | MPV fetcher and the historical-source search tools |
| [`docs/`](docs/) | [Results](docs/results.md), the [full panel](docs/full_panel.md) (source comparison, coverage, caveats), [sources](docs/sources.md), and the [newspaper search protocol](docs/search_protocol.md) (query templates and AI-assistance instructions) |
| [`NEWS.md`](NEWS.md) | Dated updates |

## Citation

Nix, J. (2026). *agency-level-fatal-OIS: Agency-year counts of people shot and killed by police, with the protocol v1.0 sample (v1.0)* [Data set]. Zenodo. https://doi.org/10.5281/zenodo.24593865. The concept DOI for all versions is [10.5281/zenodo.24593864](https://doi.org/10.5281/zenodo.24593864); see [`CITATION.cff`](CITATION.cff). Please also cite *The Washington Post*, Fatal Encounters, Mapping Police Violence, and (for `n_shr`) [Kaplan's SHR files](https://doi.org/10.3886/E100699V16) if you use their series.

## License

Code (`scripts/`, `tools/`) is under the [MIT License](LICENSE). Data (`data/`, `output/`, and `agency-level-fatal-ois.csv`) are under [CC BY-NC-SA 4.0](LICENSE-DATA), because the panel adapts *The Washington Post*'s data, which carries that license.

## Contributing

Found an error, or a source I've missed? Open an issue. Thanks to [Ash Bruha](https://www.viprlab.org/author/ash-bruha/) of the [VIPR Lab](https://www.viprlab.org/) for the Seattle and Denver series.
