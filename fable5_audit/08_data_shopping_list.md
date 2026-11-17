# Data Shopping List — Childcare Cliff Design

Save everything to `CD_EMPIR/data_empir/`. **Never overwrite `cps_00012.csv.gz`.**
Report back after each task. If a source contradicts these notes, trust the source and say so.

---

## TASK 0 — Novelty check (do first, ~30 min, blocking)

Search NBER, SSRN, IZA, RePEc/EconPapers, Google Scholar (2024–2026) for papers on the
**September 2023 expiration** of ARPA childcare stabilization grants + maternal labor supply.

Queries: `"child care stabilization" expiration labor supply` · `child care funding cliff
maternal employment` · `ARPA child care grants difference-in-differences states`

Known to exist (descriptive policy work, not competing): CEA June 2024, NWLC Sept 2024,
Century Foundation 2024, JEC Dec 2024.

**STOP and report if** any working paper runs a state-stopgap DiD on CPS data.
Otherwise proceed.

---

## TASK 1 — IPUMS CPS extract  →  `cps_2015_2026.csv.gz`

https://cps.ipums.org (free account)

- Samples: **Basic Monthly**, January 2015 → most recent available. **Exclude ASEC.**
- Format: **CSV (.csv.gz)**, structure **rectangular (person)**
- Optional if file is unwieldy: restrict `AGE` 15–85. Do not restrict to 18–64.
- Also download the codebook PDF → `IPUMSdataCODEBOOK_<extract#>.pdf`
- Expect 15–20M rows, 400MB–1GB. Record the extract number.

**Variables** (copy list; add any that fail to a "not found" note):

```
YEAR MONTH SERIAL PERNUM HWTFINL WTFINL STATEFIP RELATE AGE SEX RACE HISPAN
MARST FAMSIZE NCHILD NCHLT5 ELDCH YNGCH EDUC OCC2010 IND1990 CLASSWKR
UHRSWORKT WHYUNEMP WNLOOK WKSTAT NILFACT QNILFACT EARNWEEK TELWRKHR
CPSID CPSIDP CPSIDV MISH
COVIDTELEW COVIDUNAW COVIDPAID COVIDLOOK TELWRKPAY
EMPSTAT LABFORCE AHRSWORKT UHRSWORK1 ABSENT DURUNEMP FULLPART WANTJOB
SPLOC FAMINC COUNTY METFIPS CITIZEN NATIVITY EARNWT HOURWAGE PAIDHOUR DIFFANY
```

**Plus link weights**: open https://cps.ipums.org/cps/cps_linking_documentation.shtml and add
every adjacent-month link weight listed there. `LNKFWMIS45WT` and `LNKFWMIS58WT` are confirmed;
a one-month weight may exist under another name — **read the page, do not guess a name**.

---

## TASK 2 — State stopgap funding  →  `state_stopgap.csv`

Which states replaced expired federal childcare funds with their own money (~11 states + DC).

Sources, in order:
1. https://cscce.berkeley.edu/workforce-index-2024/state-policies-to-improve-early-childhood-educator-jobs/state-policies-overview/pandemic-relief-funding/
2. https://bidenwhitehouse.archives.gov/cea/written-materials/2024/06/27/impacts-of-the-expiration-of-federal-child-care-stabilization-funding-and-the-mitigating-effects-of-state-level-stopgap-funding/
3. https://nwlc.org/wp-content/uploads/2024/09/Cliff-Notes-Pandemic-Relief-Funding-Teaches-Lessons-about-Need-for-Sustained-Child-Care-Investments.pdf
4. https://nwlc.org/resource/cc-map/
5. https://tcf.org/content/report/child-care-funding-cliff-at-one-year/
6. Official allocations: search https://www.acf.hhs.gov (Office of Child Care / CCDF). No
   verified deep link — find the current one.

Output: one row per state (51 incl. DC):
```
statefip, state_name, stopgap_any, stopgap_amount_usd, effective_date,
duration_months, source_url, source_name, notes
```
Where sources disagree, record both codings and flag in `notes`.

---

## TASK 3 — QCEW childcare employment  →  `qcew_childcare_6244.csv`

NAICS **6244** (Child Day Care Services), quarterly, **state × quarter**, 2015Q1 → present.
County level too if manageable. Include employment and average weekly wage.

- https://www.bls.gov/cew/downloadable-data-files.htm
- https://data.bls.gov/cew/apps/data_views/data_views.htm
- Layout guide (read before parsing): https://www.bls.gov/cew/about-data/data-files-guide.htm

---

## TASK 4 — Childcare prices  →  `childcare_prices_state.csv`

State × year average price, by care type and child age band where reported. Annual PDF reports —
extraction may be manual; note page/table for each figure.

- https://info.childcareaware.org/price-and-supply-2025
- https://www.childcareaware.org/price-landscape24/
- https://www.childcareaware.org/thechildcarestandstill/

---

## TASK 5 — Only if Hugues says the cliff design is blocked

School closure durations, 2020–21: https://www.covidschooldatahub.com/data-resources

---

**Priority if short on time:** Task 1 and Task 2 are load-bearing (no design without them).
Task 3 is the first stage. Task 4 is supporting. Task 5 is a fallback.

**Context links** (reading only, no extraction): Hamilton Project, JEC Dec 2024, BLS TED 2025,
IPUMS telework group `core_telwrk` — full list in the chat transcript of 2026-08-06.
