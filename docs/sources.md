# Sources for the hand-built series

[← Back to the README](../README.md)

## Background

I'm building a database of fatal officer-involved shootings at the agency-year level, going back in time as far as possible. [This article in *The Lancet*](https://t.co/zDLTHrysAv) suggests police are killing more people today than they did in the 1980s, but [I remain skeptical](https://twitter.com/jnixy/status/1635677916762886149). So I'm compiling annual counts of people shot and killed by on-duty officers for as many agencies as I can.

I started with this excellent book:

- William A. Geller & Michael S. Scott (1992). *Deadly Force: What We Know.* Police Executive Research Forum.

It contains yearly counts of fatal and nonfatal police shootings for the following agencies:

| Agency | Years included |
|---|:---:|
| Chicago | 1974–91 |
| Dallas | 1970–91 |
| Philadelphia | 1986–91 |
| NYPD | 1970–91 |
| LAPD | 1980–91 |
| Houston | 1980–91 |
| Atlanta | 1980–91 |
| St. Louis | 1984–91 |
| San Diego | 1980–91 |
| Indianapolis | 1970–91 |
| Kansas City, MO | 1972–91 |

I decided, for now at least, to focus on fatal shootings, since they're more reliably reported. From there, I gathered more recent data from the sources below. I started with the largest 100 or so agencies, but added others, regardless of size, as I came across them. For 2015–2022, most hand-built counts come from WaPo. The exceptions are agencies where I took the counts from another newspaper's database (as in Georgia, Minnesota, and Hawaii) or from the agency's own data (as for NYPD, San Francisco, Houston, and Dallas), listed below.

| Source | Years included | Coverage |
|---|:---:|---|
| [Washington Post](https://github.com/washingtonpost/data-police-shootings) | 2015–2024 | Nationwide (source of most hand-built counts for 2015–22; see [How the trend is estimated](full_panel.md#what-these-data-can-show)) |
| [Fatal Encounters](https://fatalencounters.org/) | 2000–2021 | Nationwide (separate column; not used to fill gaps) |
| [Mapping Police Violence](https://mappingpoliceviolence.org/) | 2013–present | Nationwide (separate column; fills 2025 in the trend figures) |
| [Tampa Bay Times](https://projects.tampabay.com/projects/2017/investigations/florida-police-shootings/database/) | 2009–2014 | Florida |
| [Honolulu Civil Beat](https://cbmultimedia.pythonanywhere.com/) | 2010–2022 | Hawaii |
| [Salt Lake Tribune](http://local.sltrib.com/charts/shootings/policeshootings.html) | 2005–2014 | Utah |
| [Maine Attorney General's Office](https://www.pressherald.com/interactive/maine-police-deadly-force-lethal-database/) | 1990–2012 | Maine |
| [Atlanta Journal-Constitution](https://investigations.ajc.com/overtheline/database/) | 2010–2020 | Georgia |
| [Star Tribune](https://www.startribune.com/every-police-involved-death-in-minnesota-since-2000/502088871/) | 2000–2022 | Minnesota |
| [Vice News](https://news.vice.com/en_us/article/a3jjpa/nonfatal-police-shootings-data) | 2010–2016 | 50 largest local police departments |
| *The Texas Tribune's* ["Unholstered" data](https://apps.texastribune.org/unholstered/) | 2010–2015 | 36 largest cities in Texas |
| [Binder, Scharf, & Galvin (1983)](https://nij.ojp.gov/library/publications/use-deadly-force-police-officers-final-report) | 1976–1979 | Detroit, Honolulu, Newark, Oakland, San Diego, San Jose, St. Louis |
| *Washington Post* [story from 1998](https://www.washingtonpost.com/wp-srv/local/longterm/dcpolice/deadlyforce/police1page1.htm) | 1989–1997 | DC Metro PD |
| [NYPD](https://www.nyc.gov/site/nypd/stats/reports-analysis/use-of-force.page) | 1971–2022 | NYPD |
| [San Francisco PD](https://www.sanfranciscopolice.org/sites/default/files/2022-02/SFPDOISInvestigationsSheet20220215.pdf) | 2000–2022 | San Francisco PD |
| [Houston PD](https://www.houstontx.gov/police/ois/) | 2005–2022 | Houston PD |
| [Springfield (MO) PD](https://www.springfieldmo.gov/3755/Officer-Involved-Shootings) | 2008–2022 | Springfield (MO) PD |
| [Austin open data portal](https://data.austintexas.gov/Public-Safety/Officer-Involved-Shooting-2000-2014/63p6-iegi) | 2008–2014 (2000–07 replaced by the Statesman reconstruction) | Austin PD |
| [Dallas open data portal](https://www.dallasopendata.com/Public-Safety/Dallas-Police-Officer-Involved-Shootings/4gmt-jyx2) | 2003–2022 | Dallas PD |
| Local newspapers via NewsBank: see [Newspaper reconstructions](#newspaper-reconstructions) below | 1980–2009 | Omaha, Lincoln, Oklahoma City, Columbus, Denver, Tulsa, San Antonio, Sacramento PD, Sacramento Co. SD, Portland (OR), Austin, Harris Co. SO, Charlotte, Fresno, San Jose, Dallas, San Diego, Kansas City (MO), Chicago, LAPD (1993–94), Milwaukee, San Francisco, Colorado Springs, Orlando, Anchorage, Baltimore (1995–96), Newark, Miami-Dade, Orange Co. SO (FL), Jefferson Parish SO, San Diego Co. SD, Broward SO, Cobb Co. PD, Anaheim, Fairfax Co. PD, Montgomery Co. PD (MD), Prince George's Co. PD, Baltimore Co. PD, King Co. (WA), New Orleans PD, Cleveland, Hillsborough Co. SO, Madison, Dayton, Stark Co. SO, St. Paul, St. Louis Co. PD, Worcester, Providence, Amherst (NY), Buffalo, Polk Co. SO (FL), Baton Rouge, Richmond (VA), Cumberland Co. SO (NC), Volusia Co. SO (FL), East Baton Rouge Parish SO, Lexington Co. SO (SC), Virginia Beach PD, Louisville (city + county PD), Aurora (CO), Clackamas Co. SO (OR), Torrance (CA), Alameda Co. SO (CA), Snohomish Co. SO (WA), LASD (1985–Jul 1990 period total) |
| Jacksonville Sheriff's Office, [*Police Involved Shootings*](https://web.archive.org/web/20150717050006/http://www.jaxsheriff.org/departments/sheriffs-office/docs/sheriff-john-rutherford/police-involved-shootings-final.aspx) (Jan. 2009; archived copy) | 2007–2008 | Jacksonville SO |
| [Cincinnati open data portal](https://data.cincinnati-oh.gov/Safety/PDI-Police-Data-Initiative-Officer-Involved-Shooti/r6q4-muts) | 1996–2019 | Cincinnati PD |
| [Vermont open data portal](https://data.vermont.gov/Public-Safety/Vermont-State-Police-Officer-Involved-Shootings-19/du86-kfnp) | 1977–2022 | Vermont State Police |
| [COPS Office report on LVMPD](https://cops.usdoj.gov/RIC/Publications/cops-p273-pub.pdf) | 1990–2011 | Las Vegas Metro PD |
| [ACLU report](https://www.aclusocal.org/sites/default/files/aclu_socal_report_on_apd_use_of_force_nov_2017.pdf) (Nov. 2017) | 2003–2016 | Anaheim PD |
| [Mike White](https://cvpcs.asu.edu/sites/default/files/content/projects/ER%20-%20external%20DF.pdf) | 1970–1992 | Philadelphia PD |
| [David Klinger](https://journals.sagepub.com/doi/10.1177/1088767911430861) | 1996–2008 | LAPD, LASD |
| LASD Special Counsel Merrick J. Bobb, semiannual reports [5th](https://clearinghouse-umich-production.s3.amazonaws.com/media/doc/5168.pdf) (1996), [10th](https://clearinghouse-umich-production.s3.amazonaws.com/media/doc/5173.pdf) (1999), and [30th](https://clearinghouse-umich-production.s3.amazonaws.com/media/doc/42738.pdf) (2011): people killed in hit shootings. For 1996–2008 the hand-built series keeps Klinger's counts; Bobb's run about 5% higher (155 vs. 147), by at most 2 a year | 1991–1995, 2009 | LASD |
| [LASD person-level shooting data](https://services.arcgis.com/RmCCgQtiZLDCtblq/arcgis/rest/services/Person_Details_Suspect_Involved_Shootings/FeatureServer/0) (LA County open data): people recorded as deceased | 2010–2014 | LASD |
| [Report on police shootings in Alaska](https://scholarworks.alaska.edu/handle/11122/11933) | 2010–2020 | Anchorage PD |
| [SPD use-of-force report](https://s3-us-west-2.amazonaws.com/docs.puppycidedb.com/seattlepd/UseofForce2000.PDF) | 1980–2001 | Seattle PD |
| [Denver independent monitor](https://s3-us-west-2.amazonaws.com/docs.puppycidedb.com/denverpd/OIM/Annual+Reports/2006_Annual+Report.pdf) | 1996–2006 | Denver PD |
| Rojek, Nix, Wolfe, et al. (2019), [*Analysis of 2018 Use of Deadly Force by the Phoenix Police Department*](https://jnix.netlify.app/files/pdfs/report_pf_phx_ois.pdf), National Police Foundation | 2009–2018 | Phoenix PD |
| [Phoenix open data portal](https://www.phoenixopendata.com/dataset/ois) | 2017–2022 | Phoenix PD |
| [OpenPoliceData](https://github.com/openpolicedata/openpolicedata) copy of Lansing PD's officer-involved shooting list ([CSV](https://github.com/openpolicedata/opd-datasets/blob/main/data/Michigan_Lansing_OFFICER-INVOLVED_SHOOTINGS.csv)): incidents marked fatal. Years with no listed shooting are entered as 0. The list matches WaPo for 2015–20 | 1970–2014 | Lansing PD (MI) |
| Sparks PD [officer-involved shooting list, 2000–2024](https://www.sparksnv.gov/Documents/Police%20Home/Community%20Services/Reports%20and%20Crime%20Stats/Officer%20Involved%20Shootings/2000-2024-SPD-OIS-Incidents%20(3).xlsx), read with OpenPoliceData: people listed as fatal. Years with no listed shooting are entered as 0 | 2000–2014 | Sparks PD (NV) |
| [Stockton PD shooting records](https://cdn.muckrock.com/foia_files/2022/02/15/Sinyangwe_Samuel_-_20220115_-_CPRA_Information.xlsx) (CPRA release on MuckRock, via OpenPoliceData): people listed as fatal. Matches WaPo for every year 2015–21. 2014 adds the hostage Misty Holt-Singh, killed by police gunfire in the July 16 Bank of the West shootout, which the release lists as two deaths ([ABC7](https://abc7.com/post/police-killed-stockton-bank-robbery-hostage-in-shootout/253454/)) | 2010–2014 | Stockton PD (CA) |
| [Colorado Springs open data portal](https://policedata.coloradosprings.gov/) (via OpenPoliceData): people killed, suicides excluded. Matches WaPo in 6 of 8 years 2015–22 and is 1 higher in the other 2 | 2010–2014 | Colorado Springs PD |
| [Greensboro PD officer-involved deadly force list, 2000–2020](https://cdn.muckrock.com/foia_files/2021/07/14/CopyofOfficerInvolvedDeadlyForce20002020II.xlsx) (public-records release on MuckRock, via OpenPoliceData): rows marked fatal. Years with no listed incident are entered as 0. Matches WaPo for every year 2015–20 | 2001–2014 | Greensboro PD (NC) |

### Newspaper reconstructions

For sixty-five agencies, years missing from the hand-built series come from local newspapers (plus one period total, for the LA County Sheriff), searched through NewsBank's Access World News. A death counts when the paper reports that an on-duty officer of that agency shot and killed someone. Off-duty officers acting on their own are left out, and a shooting involving several agencies counts for each agency whose officer fired (full rules in the README linked below). Most years were rebuilt case by case and are best read as floors. Chicago's and Los Angeles's are department counts the papers printed.

The method, a note on every agency, and the checks against each paper's own counts are in [`data/historical/README.md`](../data/historical/README.md). Every case and every exclusion is logged with its source in [`historical_ois_evidence.csv`](../data/historical/historical_ois_evidence.csv).

| Agency | Paper | Years | Deaths | SHR |
|---|---|:---:|---:|---:|
| Omaha PD | *Omaha World-Herald* | 1981–2009 | 25 | 9 |
| Lincoln PD | *Omaha World-Herald* | 1991–2009 | 4 | 3 |
| Oklahoma City PD | *The Daily Oklahoman* | 1982–1994 | 27 | 36 |
| Columbus (OH) PD | *The Columbus Dispatch* | 1986–1999 | 23 | 21 |
| Denver PD | *The Denver Post*; *Rocky Mountain News* | 1990–1995 | 19 | 20 |
| Tulsa PD | *Tulsa World* | 1989–1999 | 17 | 18 |
| San Antonio PD | *San Antonio Express-News* | 1990–1999 | 20 | — |
| Sacramento PD | *The Sacramento Bee* | 1985–1999 | 18 | 21 |
| Sacramento County SD | *The Sacramento Bee* | 1985–1999 | 28 | 43 |
| Portland PD (OR) | *The Oregonian* | 1988–1999 | 26 | 26 |
| Austin PD | *Austin American-Statesman* | 1989–2007 | 19 | 18 |
| Harris County SO (TX) | *Houston Chronicle* | 1986–1999 | 10 | 17 |
| Charlotte PD / CMPD | *The Charlotte Observer* | 1985–2004 | 24 | 25 |
| Fresno PD | *The Fresno Bee* | 1987–1999 | 24 | 22 |
| San Jose PD | *San Jose Mercury News* | 1986–1999 | 29 | 31 |
| Dallas PD | *The Dallas Morning News* | 1992–2002 | 21 | 38 |
| San Diego PD | *San Diego Union*; *San Diego Union-Tribune* | 1992–1999 | 44 | 51 |
| Kansas City (MO) PD | *The Kansas City Star* | 1992–1999 | 18 | 10 |
| Chicago PD | *Chicago Sun-Times* | 1992, 1998–1999 | 41 | 50 |
| LAPD | *Daily News of Los Angeles* | 1993–1994 | 34 | 39 |
| Milwaukee PD | *The Milwaukee Journal*; *Milwaukee Sentinel*; *Milwaukee Journal Sentinel* | 1990–1999 | 25 | 27 |
| San Francisco PD | *San Francisco Chronicle* | 1985–1999 | 35 | 40 |
| Colorado Springs PD | *The Gazette* (Colorado Springs) | 1988–1999 | 4 | 2 |
| Orlando PD | *Orlando Sentinel* | 1986–1999 | 6 | 1 |
| Anchorage PD | *Anchorage Daily News* | 1986–1999 | 4 | 5 |
| Baltimore PD | *The Sun* (Baltimore; department counts the paper printed for 1992–96) | 1990–1996 | 55 | 57 |
| Newark PD (NJ) | *The Star-Ledger* | 1990–1999 | 18 | 24 |
| Miami-Dade PD (Metro-Dade PD before 1997) | *The Miami Herald* | 1985–1999 | 33 | 5 |
| Orange Co. SO (FL) | *Orlando Sentinel* | 1986–1999 | 11 | 2 |
| Jefferson Parish SO (LA) | *Times-Picayune* | 1989–1999 | 13 | 8 |
| San Diego Co. SD | *San Diego Union* / *Union-Tribune* | 1984–1999 | 28 | 19 |
| Broward SO (FL) | *Sun-Sentinel* (checked against *The Miami Herald*) | 1986–1999 | 14 | 4 |
| Cobb Co. PD (GA) | *The Atlanta Journal-Constitution* | 1985–1999 | 15 | 2 |
| Anaheim PD (CA) | *Orange County Register* | 1980–1999 | 16 | 13 |
| Fairfax County PD (VA) | *The Washington Times* | 1990–1994 | 3 | 3 |
| Montgomery County PD (MD) | *The Washington Times* | 1990–1994 | 6 | 5 |
| Prince George's County PD (MD) | *The Washington Times* (paper-stated totals 1992–93) | 1990–1994 | 22 | 28 |
| Baltimore County PD (MD) | *The Sun* (Baltimore) | Sep 1990 – 1994 | 6 | 6 |
| King County (WA) | *The Seattle Times* | 1985–1994 | 5 | 3 |
| New Orleans PD | *The Times-Picayune* | 1989–1994 | 18 | 15 (1991 not filed) |
| Cleveland PD | *The Plain Dealer* | 1990–1994 | 13 | 15 |
| Hillsborough County SO (FL) | *St. Petersburg Times*; *The Tampa Tribune* | 1987–1994 | 8 | 1 (1988–91 not filed) |
| Madison PD (WI) | *Wisconsin State Journal*; *The Capital Times* (1980–88 from a 1994 list) | 1980–1994 | 2 | 2 |
| Dayton PD (OH) | *Dayton Daily News* | 1990–1994 | 4 | 1 |
| Stark County SO (OH) | *Akron Beacon Journal* | 1990–1994 | 0 | 0 |
| St. Paul PD (MN) | *St. Paul Pioneer Press* | 1989–1994 | 2 | 2 |
| St. Louis County PD (MO) | *St. Louis Post-Dispatch* | 1988–1994 | 2 | 2 |
| Worcester PD (MA) | *Worcester Telegram & Gazette* | 1990–1994 | 0 | 0 |
| Providence PD (RI) | *Providence Journal* | 1985–1994 | 4 | 3 |
| Amherst Town PD (NY) | *The Buffalo News* | 1989–1994 | 0 | 0 |
| Buffalo PD (NY) | *The Buffalo News* | 1989–1994 | 4 | 3 |
| Polk County SO (FL) | *The Tampa Tribune* | Aug 1990 – 1994 | 3 | 0 |
| Baton Rouge PD (LA) | *The Advocate* (Baton Rouge) | 1986–1994 | 2 | 4 |
| Richmond PD (VA) | *Richmond Times-Dispatch* | 1986–1994 | 7 | 7 |
| Cumberland County SO (NC) | *The Fayetteville Observer* | 1988–1994 | 4 | 1 |
| Volusia County SO (FL) | *The Orlando Sentinel* | 1986–1994 | 3 | 1 (1986–87, 1992–94) |
| East Baton Rouge Parish SO (LA) | *The Advocate* and the *State-Times* | 1986–1994 | 1 | 0 |
| Lexington County SO (SC) | *The State* (Columbia) | 1988–1994 | 0 | 0 |
| Virginia Beach PD (VA) | *The Virginian-Pilot* (Norfolk) | 1990–1994 | 1 | 1 |
| Louisville (KY): city PD + Jefferson County PD | *Lexington Herald-Leader* | 1983–1994 | 9 | 7 (city PD only) |
| Aurora PD (CO) | *Rocky Mountain News*; *The Denver Post* | 1990–1994 | 1 | 0 |
| Clackamas County SO (OR) | *The Oregonian* (Portland) | 1988–1994 | 3 | 5 |
| Torrance PD (CA) | *Daily Breeze* (Torrance) | 1985–1994 | 10 | 6 |
| Alameda County SO (CA) | *San Francisco Chronicle*; *San Jose Mercury News* | 1985–1994 | 1 | 0 |
| Snohomish County SO (WA) | *The Seattle Times*; *Seattle Post-Intelligencer* | 1985–1994 | 3 | 1 |
| LA County Sheriff (period total) | *Daily News of Los Angeles* (Oct. 7, 1990 study) | Jan 1985 – Jul 1990 | 75 | 42 (1985–90) |
