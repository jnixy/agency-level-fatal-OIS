# News

Updates to the data and analysis, newest first.

## December 2026

- **Two agencies added and three gaps filled from [OpenPoliceData](https://github.com/openpolicedata/openpolicedata) tables.** New: Lansing PD (MI), 1970–2022, and Sparks PD (NV), 2000–2022. Filled: Stockton 2010–14, Colorado Springs 2010–14, and Greensboro 2001–14. Each source was checked against WaPo for the years where the two overlap (see [`docs/sources.md`](docs/sources.md)). None of these agencies' early or recent era changes in the protocol sample, and Lansing was in the sampling frame but was not drawn.
- **Clarified the pooled ratio, and added the ratio of total deaths per year beside it.** The pre-registered pooled ratio is a fixed-effects Poisson (0.97, 95% CI 0.69–1.35). Because early eras run from 5 to 25 years, it weights agencies observed longer more heavily, so it is not the same as the ratio of total deaths per year, which is 1.12 (0.81–1.54). Neither excludes 1. See [`docs/results.md`](docs/results.md).
- **New checks, not pre-registered:** a recent era from WaPo alone, fractional crediting of multi-agency WaPo deaths, and a stress test for missed early deaths. The typical-agency ratio survives the first two (2.02 and 1.93) but its interval would include 1 if the newspapers had missed as few as one or two early deaths per agency (1.6 in deaths per year, 1.1 per resident; lower if the two agencies with no deaths in either era also missed some). Tipping points under three error models are in `output/tables/sample_tipping_points.csv`.
- **The protocol-v1.0 draw is now frozen** in `data/protocol/sample_draw_v1.0.csv`, and `08c_draw_sample.R` reads it. Pipeline runs record package versions in `output/session_info.txt`.

## November 2026

- **The long-run comparison is being redone on a pre-specified random sample.** The headline below rests on agencies that were chosen because they had a usable newspaper archive, and it drifted as agencies were added. A protocol deposited before further collection fixes the design:
  - a frame of 309 police departments and sheriff's offices that served at least 100,000 people in 1985–94;
  - an outcome-blind audit of each agency's newspaper archive;
  - a stratified draw (seed 20261115) of 28 certainty and 28 sampled agencies;
  - the counting rules and analysis plan.

  Protocol: [doi.org/10.5281/zenodo.24248721](https://doi.org/10.5281/zenodo.24248721). Code and draw: tag [`protocol-v1.0`](https://github.com/jnixy/agency-level-fatal-OIS/tree/protocol-v1.0); scripts `08_sampling_frame.R`, `08b_coverage_audit.R`, `08c_draw_sample.R`. **Collection is complete, and the results are [below](docs/results.md).** The data and code as of that analysis are archived on Zenodo as v1.0: [doi.org/10.5281/zenodo.24593865](https://doi.org/10.5281/zenodo.24593865).
- **Sixty-five agencies' pre-2000 gaps are filled from local newspapers** (see [Newspaper reconstructions](docs/sources.md#newspaper-reconstructions)), plus a period total for the LA County Sheriff (1985–Jul 1990).

## Earlier

- **Early November 2026.** Three national sources now sit beside the hand-built counts: Fatal Encounters, Mapping Police Violence, and the FBI's Supplementary Homicide Reports (SHR, from [Jacob Kaplan's concatenated files](https://doi.org/10.3886/E100699V16)). The WaPo merge was rebuilt from checksummed local copies. In the agency key, five wrong ORI codes were corrected and four missing ones filled in. How each source was linked, and every fix, is documented in [`data/README.md`](data/README.md#how-the-national-sources-were-merged).
- **11.20.2025.** Ash Bruha found fatal OIS data for **Seattle PD**, 1980 through mid-2001, in [an SPD report](https://s3-us-west-2.amazonaws.com/docs.puppycidedb.com/seattlepd/UseofForce2000.PDF). She also found data for **Denver PD**, 1996–2006, in an [independent monitor's report](https://s3-us-west-2.amazonaws.com/docs.puppycidedb.com/denverpd/OIM/Annual+Reports/2006_Annual+Report.pdf).
- **1.4.2025.** First WaPo merge (see this [blog post](https://jnix.netlify.app/post/post27-historical-ois-update/)). It now lives in `scripts/02_wapo.R`.
