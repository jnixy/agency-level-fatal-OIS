# Newspaper search protocol and AI assistance

This document records how the early-era (pre-1995) counts were rebuilt from newspapers: who did what, the instructions the AI assistant worked from, the search channels and their query templates, and the decisions that were left to the author. It complements the pre-registered protocol (Zenodo, DOI in the README) and the data files in [`data/historical/`](../data/historical/README.md).

## 1. Who did what

| Task | Done by |
|---|---|
| Frame, coverage audit, sample draw, counting rules | Author, fixed in the protocol before the draw |
| Running searches in NewsBank, reading leads, logging every candidate death with its database ID | AI assistant (Claude Code, Anthropic; Claude Opus models, 2026) |
| Flagging ambiguous cases (on/off duty, which agency fired, cause of death) | AI assistant |
| Reviewing every logged case, deciding every flagged case, approving each agency before it entered the data | Author |
| Department and published annual series (the "series" cities), and the earlier hand-built agency-year series | Author, without AI assistance |

The assistant worked in a Chrome browser session that the author had signed in to NewsBank's Access World News through institutional and public-library subscriptions. The author never shared credentials with the assistant. Each agency was built on its own git branch and entered the data only when the author approved and merged its pull request (for example, PRs #48–#83 for the sampled agencies).

## 2. The prompts

The author's prompts were short and procedural. The substantive instructions lived in written notes that the assistant read at the start of each session (section 3), so most prompts only started, resumed, or approved work. Verbatim examples from the sampled rebuilds, 22–26 November 2026:

> I'm logged into Newsbank on Chrome. Let's pick up where we left off.
>
> Go ahead and squash merge 53, then start on Baltimore PD.
>
> Both calls are good with me. You can merge 57 and start with Hillsborough.
>
> For #59, can we go ahead and put zeros for the other years going all the way back to 1980, given the 1994 State Journal sidebar? Then you can merge 59 and 60, and start with Stark County.
>
> Keep 1989, merge, do Polk County
>
> Squash merge 71, update stale lines in the README, and then move on to Volusia County

"Both calls" and "Keep 1989" are the author's rulings on cases or years the assistant had flagged. The transcripts of the sessions in which the method was first developed (5–15 November 2026, on the convenience-sample agencies) were not retained. Their lessons are carried forward in the notes below, which were written during those sessions.

## 3. Standing instructions (per-agency loop)

For each agency in the protocol-v1.0 draw, the assistant followed this checklist:

1. **Window.** Find the agency's frame row (`output/tables/sampling_frame_coverage.csv`) and the first date its local paper appears in NewsBank. The early era starts at the first full year. Check whether a second local paper was filed separately.
2. **Recall check first.** Run the agency's search channels over a later window covered by *Fatal Encounters* (usually 2000–05) and record which of the agency's non-suicide gunshot deaths in that database the channels find, by name or by a fatal shooting by that agency on that date (`data/historical/recall_checks.csv`). Below 70% is a non-respondent under the protocol. Where the paper thins after 2000, the window counts only if the paper has at least 50 agency hits a year.
3. **Channels.** Run the channels in section 4 for every early year, with each year's window extended to January 15 of the next year.
4. **Screen and read.** Screen titles and snippets, then read every plausible lead in full.
5. **Log.** Log every candidate death, counted or excluded, with its date, age and sex where given, the reason for any exclusion, and its NewsBank document IDs (`data/historical/early_cases.csv`; names are not published). Log paper-stated tallies verbatim with their document IDs (`data/historical/historical_ois_evidence.csv`).
6. **Check.** Compare each year with the SHR and with any count the paper printed (a year-end figure, a running count, a list of every police shooting). A printed figure is used when it accounts for deaths the searches did not find. Differences from the SHR are explained case by case where possible (off-duty killings, killings by other agencies in the jurisdiction).
7. **Flag.** Flag for the author, rather than decide, any case where the counting rules do not settle it.
8. **Submit.** Write the counts and evidence rows, rerun the pipeline, and open a pull request for the author's review.

**Counting rules** (from the protocol): a death counts when an on-duty officer of the agency shot and killed the person; a death in a joint shooting counts for each agency whose officer fired; off-duty officers acting on their own are excluded, including those working uniformed extra jobs; a person killed in an exchange of gunfire counts unless an official finding attributes the death to someone other than the police; custody and vehicle deaths are excluded.

**Access rules.** The subscriptions forbid systematic downloading, so searches were targeted: a few channels per agency-year, reading only leads. Requests were paced (at least 1.5–2 seconds apart), and work stopped for the day at any sign of a rate limit or block.

## 4. Search channels

Every agency got the four core channels. The wording was adapted to each paper: its words for the agency ("Cobb police", "sheriff's deputy", "Orange County police"), its headline style (some papers set titles in capitals or use "cop"), and any local review body (district attorney, grand jury, coroner's inquest). The table gives each channel's shape, not its exact wording; the per-agency notes recorded the exact wording run, and one agency's is reproduced below.

| Channel | Field | Template |
|---|---|---|
| **A. Kill phrase + agency** | Full text | (kill phrase) AND (agency wording) |
| **T/H. Headline** | Title | (police words) AND (death or shooting words), with the agency in the full text |
| **B/G. Review** | Full text | (grand jury OR district attorney OR prosecutor OR inquest OR coroner OR "deadly force") AND (justified OR "no charges" OR fatal) AND (agency wording) |
| **Tally** | Full text | (agency wording) AND ("this year" OR "since 19" OR "the first" OR "fatal shootings" OR "people shot") |
| **Agency-specific** | varies | The sheriff's or chief's name, "SWAT", the paper's subject terms, a broad agency sweep for years short of the SHR |

Example templates as run for one agency (Columbus, OH; *The Columbus Dispatch*):

- **Headline:** `(police OR policeman OR officer OR officers OR cop OR cops) AND (kill OR kills OR killed OR slay OR slain OR fatally OR fatal OR dies OR died OR shooting OR shoots OR shoot OR shot OR wounded OR gunfire OR standoff)`
- **Full text:** `("killed by police" OR "shot by police" OR "police shot" OR "officer shot" OR "officers shot" OR "killed by a police" OR "shot by a police" OR "shot by an officer" OR "shot by officers" OR "fatally shot by" OR "shot and killed by" OR "killed by an officer" OR "police shooting") AND (died OR dead OR killed OR fatal OR fatally) AND Columbus`, then a second pass adding `"fatally wounded" OR "shot to death by" OR "officer fatally" OR "officers fatally" OR "police killed"` AND `"Columbus police"`.

**Query lessons that shaped the channels:**
- Keep each query to about eight OR terms. A list of about 20 quoted phrases silently returned far fewer hits and missed a "fatally wounded" story that a short query found.
- Apostrophes inside an OR list (state's attorney) silently return zero hits.
- A channel that returns exactly the page cap has been truncated; rerun it year by year.
- The Source filter must match NewsBank's label exactly; test hit counts under both the short and the full title of each new paper.
- Headline-only searches find cases that full-text searches miss, and the reverse (stories filed only as briefs under generic headlines). That is why every agency got both.
- Incident stories often carry running tallies ("the sixth to die in 10 years", "the first fatal shooting since 19XX"); these anchor year counts.
- Check stories about officers killed in the line of duty: the assailant was often shot by police.

## 5. What the case log shows

Across the sampled agencies rebuilt case by case, the searches logged 455 candidate deaths: 299 counted and 156 excluded. The excluded cases break down as another agency's officers (54), off-duty officers (49), not police gunfire (21), suicide (15), custody (8), vehicle (5), shooter unresolved (3), and one officer killed by a fellow officer. These counts are from `data/historical/early_cases.csv` as of December 2026.
