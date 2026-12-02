# News

Updates to the data and analysis, newest first.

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
