# atassess/atassessParamIO.c — bug review

Generated 2026-11-19 from `atlantis/to-do-fixt-list.md`. **17 findings** (severity H: 6; confidence H and severity H: 2; on the priority list: 2).

Each finding's **Code at issue** is located by searching the current code for the code quoted in the review, not by line number. Use the **Search for** text with your editor's Find, because line numbers will keep changing as fixes go in. → marks the matching line. If only a close match or a name could be found, the block says so. ⚠ means the quoted code is no longer in the file: it may have been changed or already fixed. **Lines at review** are the October numbers. Line numbers in the description text are approximate.

Conf/Sev: confidence it's a bug / severity if it is (H = wrong results or crash, M = wrong in some configs, L = cosmetic, log, leak or latent). ✔ = the reviewer re-checked it by hand. ⭐ = on the high-priority list.

## Summary

| ID | Found at | Conf/Sev | Category | Short description | Decision | Done |
|---|---|---|---|---|---|---|
| [API-01](#api-01) ✔ ⭐ | 647, 632 | H/H | wrong variable | `speciesParamStructArray[sp]` is the parameter-descriptor table `[tot_prms]`, indexed here by species. `Multis… | C | [x] |
| [API-02](#api-02) | 614 | M/H | NULL deref | `RBCspeciesParam` is only allocated when `useRBCTiers`; it's used when `useMultispAssess` is set, so it crashe… | B (already fixed) | [x] |
| [API-02b](#api-02b) | 589 | H/L | no NULL check | `xmlReadFileDestFolder` result is not checked, so a missing file segfaults. | B (already fixed) | [x] |
| [API-03](#api-03) | 1502 | M/H | unchecked bounds | Stock loop bound is `NumRegions` from XML, never checked against `K_num_stocks_per_sp`. `CvLA0`/`CvLAmax` are … | C | [x] |
| [API-03b](#api-03b) | 741 | H/L | cosmetic | `\n` embedded in the error-path string. | C | [x] |
| [API-04](#api-04) ✔ ⭐ | 893 | H/H | wrong variable | `FunctGroupArray[sp].speciesParams[sp] == TRUE`: species index used as a parameter id. Can also write to an un… | E (indexing fixed) | [x] |
| [API-04b](#api-04b) | 897 | H/L | dead check | `scale_index = b; if (scale_index != -1)` is always true. | A | [x] |
| [API-05](#api-05) | 923 | H/L | copy-paste | Opens `assessprmIfname` but the error message prints `forceIfname`. Line 916 duplicates line 918. | B (already fixed) | [x] |
| [API-06](#api-06) | 966 | M/M | wrong check type | `Num_Sexes` is read with `binary_check`, so 2 sexes is impossible and 0 is allowed. | B (already fixed) | [x] |
| [API-06b](#api-06b) | 1083 | H/L | copy-paste | Error says 'Tier6/TriggerPoints' but the value is read from 'Tier_Assessment'. | B (already fixed) | [x] |
| [API-06c](#api-06c) | 1011 | L/L | uninitialised | `CloseKinEst` is a per-species malloc but only `[0]` is filled. Seeds at 1007-1009 come from consecutive `cloc… | B | [x] |
| [API-07](#api-07) | 601 | L/H | bounds | 4 `detrit_import` rows are written but `K_num_detritus*2` are allocated, so it overruns if there is only 1 det… | D → proposal | [ ] |
| [API-08](#api-08) | 1489 | M/H | unchecked bounds | Arrays sized `K_num_fisheries` are filled with XML `NumFisheries`; `Mzero`/`MeanLenAge`/`Fecund` are sized `Ov… | D → proposal | [ ] |
| [API-09](#api-09) | 1165 | M/L | leak | `RAssessRscriptName` is re-allocated and the first allocation leaks. | D → proposal | [ ] |
| [API-10](#api-10) | 1150 | L/M | truncation | `min_TACchange = (int)...` would truncate a proportion to 0. | B (already fixed) | [x] |
| [API-11](#api-11) | 1485 | L/M | possibly inverted condition | `MeanLenAge` is read when `!flagLAdirect`, which looks opposite to the SigmaLenAge pattern. | C | [x] |
| [API-12](#api-12) | 496 | M/L | float == TRUE | `assess_flag == TRUE` here; elsewhere the test is `> 0`. | C (changed to > 0 anyway) | [x] |

---

## API-01

**wrong variable** · Conf H / Sev H ✔ re-checked ⭐ priority  
**Found at (current code):** `atassessParamIO.c` 647, `atassessParamIO.c` 632
**Lines at review (Oct 2026):** 647-652

**Why it's thought to be a bug**

`speciesParamStructArray[sp]` is the parameter-descriptor table `[tot_prms]`, indexed here by species. `MultispAssessType_id` is an RBC parameter (read on line 1052 into `RBCspeciesParam`), but is read from `FunctGroupArray[sp].speciesParams`. So `PGMSY_on` gets set wrongly.

**Code at issue** — `atassessParamIO.c` line 647  
Search for: `speciesParamStructArray[sp]`

```c
  645:         
  646:         for(sp=0; sp<bm->K_num_tot_sp; sp++){
  647→             // Nov 2026: was testing speciesParamStructArray[sp] (indexed by species not parameter) and reading
  648:             // MultispAssessType from the biological speciesParams array rather than RBCspeciesParam
  649:             if (FunctGroupArray[sp].isImpacted == TRUE) {
```

**Code at issue** — `atassessParamIO.c` line 632  
Search for: `FunctGroupArray[sp].speciesParams`

```c
  630:         /* Just for testing purposes
  631:         for(sp=0; sp<bm->K_num_tot_sp; sp++){
  632→             if(FunctGroupArray[sp].speciesParams[assess_flag_id] > 0)
  633:                 GenData(bm, sp, 0);
  634:         }
```

**Suggested fix (from review):** use `isImpacted == TRUE` and `RBCspeciesParam[sp][MultispAssessType_id]`

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [ ] B. Agree it's a bug — but fix it differently (describe below)
- [Yes] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> 

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision C (not a bug); no change in this batch. The code already uses `isImpacted == TRUE` and `RBCspeciesParam[sp][MultispAssessType_id]` (changed in an earlier pass); your working-copy edit removed the old Nov 2026 comment above it. Search for: `RBCspeciesParam[sp][MultispAssessType_id] > 0`.

---

## API-02

**NULL deref** · Conf M / Sev H  
**Found at (current code):** `atassessParamIO.c` 614
**Lines at review (Oct 2026):** 639-660 (alloc 614-617)

**Why it's thought to be a bug**

`RBCspeciesParam` is only allocated when `useRBCTiers`; it's used when `useMultispAssess` is set, so it crashes if RBC tiers are off.

**Code at issue** — `atassessParamIO.c` line 614 (located by name only; check this is the right place)  
Search for: `if(bm->useRBCTiers){`

```c
  612:     readRAssessFlagXML(bm, filename, inputDoc->children);
  613: 
  614→ 	if(bm->useRBCTiers){
  615:         /* Preallocate the arrays and load parameters */
  616:         bm->RBCestimation.RBCspeciesArray = (RBCarrays *) malloc(sizeof(RBCarrays) * (unsigned long int)bm->K_num_tot_sp);
```

**Suggested fix (from review):** require useRBCTiers, or nest the block

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [Yes] B. Agree it's a bug — but fix it differently (describe below)
- [ ] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> Already fixed

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision B — already fixed in your working copy (batch 004). The `useMultispAssess` block in `readModelAssessmentParameters` is now nested inside `if(bm->useRBCTiers){`, so `RBCspeciesParam` is always allocated before it is read. Search for: `bm->RBCestimation.earliestYr = MAXINT;`.
- Knock-on: with RBC tiers off, `useMultispAssess` no longer sets `PGMSY_on`, `earliestYr` or `ReviewYr` here. That matches the fact that `readTierAssessmentManagementXML` (which reads the PGMSY links and R script names) also only runs under RBC tiers.

---

## API-02b

**no NULL check** · Conf H / Sev L  
**Found at (current code):** `atassessParamIO.c` 589
**Lines at review (Oct 2026):** 589

**Why it's thought to be a bug**

`xmlReadFileDestFolder` result is not checked, so a missing file segfaults.

**Code at issue** — `atassessParamIO.c` line 589 (the line the review pointed to, found by its text)  
Search for: `inputDoc = xmlReadFileDestFolder(bm->destFolder, filename, NULL, 0);`

```c
  587:     int sp;
  588: 	xmlDocPtr inputDoc;
  589→ 	inputDoc = xmlReadFileDestFolder(bm->destFolder, filename, NULL, 0);
  590: 
  591: 	printf("Assessment parameter file loading\n");
```

**Suggested fix (from review):** `if (!inputDoc) quit(...)`

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [Yes] B. Agree it's a bug — but fix it differently (describe below)
- [ ] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> Already fixed

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision B — already fixed in your working copy (batch 004): `quit` if the assessment XML can't be opened. Search for: `if(!inputDoc) {`.

---

## API-03

**unchecked bounds** · Conf M / Sev H  
**Found at (current code):** `atassessParamIO.c` 1502
**Lines at review (Oct 2026):** 722-815

**Why it's thought to be a bug**

Stock loop bound is `NumRegions` from XML, never checked against `K_num_stocks_per_sp`. `CvLA0`/`CvLAmax` are allocated with `K_num_reg` but filled by the stock loop.

**Code at issue** — `atassessParamIO.c` line 1502 (located by name only; check this is the right place)  
Search for: `attributeGroup = getParentNode(bm, fileName, groupingNode, "CvLA0", errorString, sizeof(er`

```c
 1500:     
 1501:     // by sex and stock
 1502→ 	attributeGroup = getParentNode(bm, fileName, groupingNode, "CvLA0", errorString, sizeof(errorString));
 1503:     for (guild = 0; guild < bm->K_num_tot_sp; guild++) {
 1504:         if (FunctGroupArray[guild].speciesParams[assess_flag_id] > 0)
```

**Suggested fix (from review):** check bound; allocate with `K_num_stocks_per_sp`

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [ ] B. Agree it's a bug — but fix it differently (describe below)
- [Yes] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> 

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision C (not a bug); no change. Related bound checks are proposed under [API-08](#api-08).

---

## API-03b

**cosmetic** · Conf H / Sev L  
**Found at (current code):** `atassessParamIO.c` 741
**Lines at review (Oct 2026):** 741, 799

**Why it's thought to be a bug**

`\n` embedded in the error-path string.

**Code at issue** — `atassessParamIO.c` line 741 (the review quoted no code: this is the line it pointed to, found by its text; check)  
Search for: `for (ns = 0; ns < bm->K_num_sexes; ns++) {`

```c
  739:             quit("%s/%s species attribute group not found.\n", errorString, FunctGroupArray[guild].groupCode);
  740:             
  741→         for (ns = 0; ns < bm->K_num_sexes; ns++) {
  742:             snprintf(str, sizeof(str), "%s", sexStrings[ns]);
  743:             snprintf(eString, sizeof(eString), "%s/%s/%s\n", errorString, FunctGroupArray[guild].groupCode, str);
```

**Suggested fix (from review):** drop `\n`

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [ ] B. Agree it's a bug — but fix it differently (describe below)
- [Yes] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> 

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision C; no change.

---

## API-04

**wrong variable** · Conf H / Sev H ✔ re-checked ⭐ priority  
**Found at (current code):** `atassessParamIO.c` 893
**Lines at review (Oct 2026):** 891

**Why it's thought to be a bug**

`FunctGroupArray[sp].speciesParams[sp] == TRUE`: species index used as a parameter id. Can also write to an unallocated `TAC_mult`.

**Code at issue** — `atassessParamIO.c` line 893  
Search for: `FunctGroupArray[sp].speciesParams[sp] == TRUE`

```c
  891: 		/* Set up the indexing on the names in the forcing file */
  892: 		for (sp = 0; sp < bm->K_num_tot_sp; sp++) {
  893→ 			if ((FunctGroupArray[sp].speciesParams[flag_id] == TRUE) && ((FunctGroupArray[sp].isImpacted == TRUE) || (FunctGroupArray[sp].speciesParams[sp] == TRUE))) {
  894: 				snprintf(str, sizeof(str), "%s", FunctGroupArray[sp].groupCode);
  895: 				for (b = 0; b < bm->tsTACmult->nv; b++) {
```

**Suggested fix (from review):** `speciesParams[assess_flag_id] > 0` (or `isFished`)

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [ ] B. Agree it's a bug — but fix it differently (describe below)
- [ ] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [Yes] E. Real but defer (low priority / later)

**Your comments:**

> indexing fixed by not sure ghe TACmult value is actually ever used anywhere

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision E (defer). The indexing was already fixed in your working copy: the condition now tests `isFished == TRUE` instead of `speciesParams[sp]`. Search for: `(FunctGroupArray[sp].isFished == TRUE))) {` in `Fill_TACmult`.
- On your question: `RBCspeciesArray[sp].TAC_mult` is allocated and freed in `atAssessTierSetup.c` and filled here, but nothing in the tree reads it. `atManageAnnual.c` uses `bm->TAC_multiyr`, which is a different variable. So `Fill_TACmult` currently has no effect on results. Left deferred.

---

## API-04b

**dead check** · Conf H / Sev L  
**Found at (current code):** `atassessParamIO.c` 897
**Lines at review (Oct 2026):** 895-896

**Why it's thought to be a bug**

`scale_index = b; if (scale_index != -1)` is always true.

**Code at issue** — `atassessParamIO.c` line 897  
Search for: `scale_index = b;`

```c
  895: 				for (b = 0; b < bm->tsTACmult->nv; b++) {
  896: 					if (strcmp(str, bm->tsTACmult->varname[b]) == 0){
  897→ 						scale_index = b;
  898: 						if(scale_index != -1){
  899: 							for(titer = 0; titer < bm->RBCestimation.RBCspeciesParam[sp][Nyears_id]; titer++){
```

**Suggested fix (from review):** tidy

**Your response** (tick one; add detail in comments)
- [Yes] A. Agree it's a bug — apply the suggested fix
- [ ] B. Agree it's a bug — but fix it differently (describe below)
- [ ] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> 

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision A — done. Removed the always-true `if(scale_index != -1)` wrapper in `Fill_TACmult` and un-indented the loop it held. No behaviour change. Search for: `(API-04b)`.

---

## API-05

**copy-paste** · Conf H / Sev L  
**Found at (current code):** `atassessParamIO.c` 923
**Lines at review (Oct 2026):** 921-922

**Why it's thought to be a bug**

Opens `assessprmIfname` but the error message prints `forceIfname`. Line 916 duplicates line 918.

**Code at issue** — `atassessParamIO.c` line 923 (located by name only; check this is the right place)  
Search for: `if ((fp = fopen(bm->assessprmIfname, "r")) == NULL)`

```c
  921: 
  922: 	/* Open the file */
  923→ 	if ((fp = fopen(bm->assessprmIfname, "r")) == NULL)
  924: 		quit("get_TAC_mult: Can't open %s\n", bm->forceIfname);
  925: 
```

**Suggested fix (from review):** print the right name

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [Yes] B. Agree it's a bug — but fix it differently (describe below)
- [ ] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> It is already fixed

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision B — already fixed in your working copy (batch 004): the error now prints `bm->assessprmIfname`. Search for: `get_TAC_mult: Can't open %s\n", bm->assessprmIfname`.

---

## API-06

**wrong check type** · Conf M / Sev M  
**Found at (current code):** `atassessParamIO.c` 966
**Lines at review (Oct 2026):** 964

**Why it's thought to be a bug**

`Num_Sexes` is read with `binary_check`, so 2 sexes is impossible and 0 is allowed.

**Code at issue** — `atassessParamIO.c` line 966 (located by name only; check this is the right place)  
Search for: `bm->K_num_sexes = (int)Util_XML_Read_Value(fileName, ATLANTIS_ATTRIBUTE, bm->ecotest, 1, g`

```c
  964:     
  965:     bm->assess_share_params = (int)Util_XML_Read_Value(fileName, ATLANTIS_ATTRIBUTE, bm->ecotest, 1, groupingNode, binary_check, "assess_share_params");
  966→ 	bm->K_num_sexes = (int)Util_XML_Read_Value(fileName, ATLANTIS_ATTRIBUTE, bm->ecotest, 1, groupingNode, binary_check, "Num_Sexes");
  967:     bm->RBCestimation.HistYrMin = (int)Util_XML_Read_Value(fileName, ATLANTIS_ATTRIBUTE, bm->ecotest, 1, groupingNode, integer_check, "HistYrMin");
  968: 	bm->RBCestimation.HistYrMax = (int)Util_XML_Read_Value(fileName, ATLANTIS_ATTRIBUTE, bm->ecotest, 1, groupingNode, integer_check, "HistYrMax");
```

**Suggested fix (from review):** `integer_check`, 1–2

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [Yes] B. Agree it's a bug — but fix it differently (describe below)
- [ ] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> Already fixed

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision B — already fixed in your working copy (batch 004): `Num_Sexes` is read with `integer_check`. Search for: `integer_check, "Num_Sexes"`.
- Follow-up for you to decide: `integer_check` does not limit the value to 1–2. `sexStrings[]` has only 2 entries (`"F", "M"`), so `Num_Sexes` > 2 would read past it in `readStockAgeAssessTierXMLData` etc. A one-line `if ((bm->K_num_sexes < 1) || (bm->K_num_sexes > 2)) quit(...)` after the read would close this. Not changed.

---

## API-06b

**copy-paste** · Conf H / Sev L  
**Found at (current code):** `atassessParamIO.c` 1083
**Lines at review (Oct 2026):** 1082

**Why it's thought to be a bug**

Error says 'Tier6/TriggerPoints' but the value is read from 'Tier_Assessment'.

**Code at issue** — `atassessParamIO.c` line 1083 (located by name only; check this is the right place)  
Search for: `if(Util_XML_Read_Array_Double(ATLANTIS_ATTRIBUTE, fileName, "Tier_Assessment", groupingNod`

```c
 1081:     
 1082:     bm->RBCestimation.NumTriggers = (int) (Util_XML_Read_Value(fileName, ATLANTIS_ATTRIBUTE, bm->ecotest, 1, groupingNode, integer_check, "NumTriggers"));
 1083→     if(Util_XML_Read_Array_Double(ATLANTIS_ATTRIBUTE, fileName, "Tier_Assessment", groupingNode, no_checking, "TriggerPoints", &TrigPts, bm->RBCestimation.NumTriggers) == FALSE){
 1084: 		quit("Error: Unable to read parameter 'Tier6/TriggerPoints' from input file %s\n", fileName);
 1085: 	}
```

**Suggested fix (from review):** fix message

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [X] B. Agree it's a bug — but fix it differently (describe below)
- [ ] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> Already fixed

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision B — already fixed in your working copy (batch 004): message now says `Tier_Assessment/TriggerPoints`. Search for: `'Tier_Assessment/TriggerPoints'`.

---

## API-06c

**uninitialised** · Conf L / Sev L  
**Found at (current code):** `atassessParamIO.c` 1011
**Lines at review (Oct 2026):** 1086-1099 (alloc 619)

**Why it's thought to be a bug**

`CloseKinEst` is a per-species malloc but only `[0]` is filled. Seeds at 1007-1009 come from consecutive `clock()` calls, so they are likely identical.

**Code at issue** — `atassessParamIO.c` line 1011  
Search for: `clock()`

```c
 1009: 	if (!bm->RBCestimation.Iseedx) bm->RBCestimation.Iseedx = (int)clock();
 1010: 	if (!bm->RBCestimation.Iseedy) bm->RBCestimation.Iseedy = (int)clock();
 1011→ 	if (!bm->RBCestimation.Iseedz) bm->RBCestimation.Iseedz = (int)clock();
 1012:     
 1013:     /* SS related flags */
```

**Suggested fix (from review):** calloc / separate struct

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [X] B. Agree it's a bug — but fix it differently (describe below)
- [ ] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> Find some other way of setting the seeds so not likely to be identical

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision B — done (seeds only, per your comment). If a seed is 0 in the XML, it is now built from `time(NULL)` mixed with `clock()`, then scrambled with a different multiplier for each of x, y and z. This makes the three seeds differ from each other and from run to run. Each seed is kept in 1..161803397, because `ran3` needs |seed| < MSEED (161803398), so a raw `time()` value would be too large. The seeds actually used are written to the log file so a run can be repeated by putting them in the XML. Seeds supplied in the XML are used unchanged. Search for: `(API-06c)`.
- Note: `ran3` (sjwlib/drandom.c) keeps one shared static state. It only re-seeds on its first call or when given a negative seed, so after the first call `Iseedx` and `Iseedz` do not drive independent streams. The fix ensures runs without fixed seeds vary, but don't rely on x/y/z being separate streams.
- The other half of the review note (`CloseKinEst` is a `malloc` per species but only `[0]` is filled through `bm->CloseKinEst->`) was not changed. Nothing seems to read past `[0]`, so it is latent only.

---

## API-07

**bounds** · Conf L / Sev H  
**Found at (current code):** `atassessParamIO.c` 601
**Lines at review (Oct 2026):** 438-441, 53 (alloc 601)

**Why it's thought to be a bug**

4 `detrit_import` rows are written but `K_num_detritus*2` are allocated, so it overruns if there is only 1 detritus group.

**Code at issue** — `atassessParamIO.c` line 601  
Search for: `K_num_detritus * 2`

```c
  599: 	printf("Create assessment detritus flow vectors\n");
  600: 
  601→ 	detrit_import = (double **) alloc2d(bm->nfzones, bm->K_num_detritus * 2);
  602: 	DiscardFate = (double **) alloc2d(2, bm->K_num_detritus);
  603: 
```

**Suggested fix (from review):** allocate `max(4, 2*K_num_detritus)`

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [ ] B. Agree it's a bug — but fix it differently (describe below)
- [ ] C. Not a bug / intended behaviour — leave as is
- [Yes] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> Not sure it a bug but doubled K_num_detritus in teh allocate anyway

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision D — investigated; no code change beyond your working-copy edit (`DiscardFate` now allocated `K_num_detritus * 2`, which is harmless over-allocation).
- **No overrun.** `alloc2d(nfzones, K_num_detritus * 2)` gives `detrit_import[2*K_num_detritus][nfzones]`. `readDetritusXML` writes rows 0–3 (`input_DLwc`, `input_DRwc`, `input_DLsed`, `input_DRsed`). Atlantis always has at least DL and DR, so `K_num_detritus` ≥ 2 and there are ≥ 4 rows. The original `DiscardFate` size (`[K_num_detritus][2]`) was already correct for `DiscardFate[index][WC/SED]`.
- **Separate latent issue found.** `atnetwork.c` reads `detrit_import[(stage * 2) + detIndex][z]`, where `detIndex` is the group's position among detritus groups in Groups.csv order (atUtilGroupIO.c). The read side stores rows as 0 = DLwc, 1 = DRwc, 2 = DLsed, 3 = DRsed, i.e. `stage*2 + (0 for DL, 1 for DR)`. These only agree if DL is the first detritus group and DR the second. If e.g. DC (carrion) comes first in Groups.csv, DL gets the DR value and DR reads row 2/4 (sediment DL or an unfilled zero row).
- **Proposed fix** (needs your call): in `atnetwork.c`, index by detritus type, not `detIndex`, e.g. `detrit_import[(stage * 2) + ((FunctGroupArray[sp].groupType == REF_DET) ? 1 : 0)][z]`. Optionally keep `detrit_import` at a fixed 4 rows. `DiscardFate[detIndex]` is fine as is (filled in `detIndex` order).

---

## API-08

**unchecked bounds** · Conf M / Sev H  
**Found at (current code):** `atassessParamIO.c` 1489
**Lines at review (Oct 2026):** 1182-1311, 1476, 1483, 1541

**Why it's thought to be a bug**

Arrays sized `K_num_fisheries` are filled with XML `NumFisheries`; `Mzero`/`MeanLenAge`/`Fecund` are sized `OverallMaxAge` but filled to `MaxAge`. The guard in `Tier_Assessment_Setup` runs after this read.

**Code at issue** — `atassessParamIO.c` line 1489 (the line the review pointed to, found by its text)  
Search for: `readStockAgeAssessTierXMLData(bm, fileName, attributeGroup, guild, bm->RBCestimation.RBCsp`

```c
 1487:          if (FunctGroupArray[guild].speciesParams[assess_flag_id] > 0)
 1488:              if (!bm->RBCestimation.RBCspeciesParam[guild][flagLAdirect_id])
 1489→                  readStockAgeAssessTierXMLData(bm, fileName, attributeGroup, guild, bm->RBCestimation.RBCspeciesArray[guild].MeanLenAge, no_checking, errorString, (int)bm->RBCestimation.RBCspeciesParam[guild][MaxAge_id]);
 1490:     }
 1491:     
```

**Suggested fix (from review):** check bounds before reading

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [ ] B. Agree it's a bug — but fix it differently (describe below)
- [ ] C. Not a bug / intended behaviour — leave as is
- [Yes] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> 

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision D — investigated; no code change.
- **Confirmed.** `Tier_Assessment_Allocate` (atAssessTierSetup.c) sizes the per-fleet vectors (`DiscCV`, `CatchCV`, `EffortCV`, `CPUEcv`, `PGMSY_q`, `Start_SelInflect`, … ) by `K_num_fisheries`, and the age arrays (`Mzero`, `MeanLenAge`, `SigmaLenAge`, `Fecund`) by `OverallMaxAge`. `readTierAssessmentManagementXML` then fills them to `NumFisheries_id` and `MaxAge_id` lengths.
- The only `MaxAge > OverallMaxAge` guard is in `Tier_Assessment_Setup` (search `is > RBCestimation.OverallMaxAge`), which runs after the read. So an over-long `MaxAge` writes out of bounds before the guard fires. `Tier_Assessment_Allocate` can also raise `MaxAge_id` to `numCohorts * ageClassSize`, which makes this more likely.
- There is no check at all that `NumFisheries` ≤ `K_num_fisheries`.
- **Proposed fix:** in `Tier_Assessment_Allocate`, straight after the `MaxAge_id` raise (search `numCohorts * ageClassSize > bm->RBCestimation.RBCspeciesParam[groupIndex][MaxAge_id]`), add for each assessed species:
  - `if (MaxAge_id > OverallMaxAge) quit(...)` (same message as the existing guard, which can then stay or go);
  - `if (NumFisheries_id > K_num_fisheries) quit(...)`;
  - optionally `if (NumRegions_id > K_num_stocks_per_sp) quit(...)`, which also closes the [API-03](#api-03) bound cheaply.
  These run before `readTierAssessmentManagementXML`, so they stop the overrun at the source. Awaiting your decision.

---

## API-09

**leak** · Conf M / Sev L  
**Found at (current code):** `atassessParamIO.c` 1165
**Lines at review (Oct 2026):** 1158-1163 (and 565)

**Why it's thought to be a bug**

`RAssessRscriptName` is re-allocated and the first allocation leaks.

**Code at issue** — `atassessParamIO.c` line 1165 (located by name only; check this is the right place)  
Search for: `bm->RAssessRscriptName = c_alloc2d(BMSLEN, bm->NumRAssessScriptNames);`

```c
 1163:         
 1164:         bm->NumRAssessScriptNames = (int)Util_XML_Read_Value(fileName, ATLANTIS_ATTRIBUTE,  bm->ecotest, 1, groupingNode, integer_check, "NumRAssessScriptNames");
 1165→         bm->RAssessRscriptName = c_alloc2d(BMSLEN, bm->NumRAssessScriptNames);
 1166:         for (nf = 0; nf < bm->NumRAssessScriptNames; nf ++) {
 1167:             snprintf(nameString, sizeof(nameString), "RAssessRscriptName%d", nf);
```

**Suggested fix (from review):** free first / read once

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [ ] B. Agree it's a bug — but fix it differently (describe below)
- [ ] C. Not a bug / intended behaviour — leave as is
- [Yes] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> How does it leak?

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision D — investigated; no code change.
- **How it leaks.** `bm->RAssessRscriptName` is allocated in two places: `readRAssessFlagXML` (when `UsingRAssess`) and `readTierAssessmentManagementXML` (when `useRBCTiers` and `useMultispAssess`). Both run during `readModelAssessmentParameters`, R-assess first. If both flags are on, the second `c_alloc2d` overwrites the pointer and the first block (`NumRAssessScriptNames × BMSLEN` chars) is lost. The array is also never freed at shutdown (no `c_free2d(bm->RAssessRscriptName)` anywhere).
- **Impact.** A small one-off leak at start-up. No wrong results, unless the two XML groups list different script names, in which case the Tier_Assessment list silently wins.
- **Proposed fix:** before the second allocation, `if (bm->RAssessRscriptName) c_free2d(bm->RAssessRscriptName);` (and the same guard before the first, for symmetry). Then add `c_free2d` + set to NULL in the assessment free routine. Optionally warn if both groups define names. Awaiting your decision.

---

## API-10

**truncation** · Conf L / Sev M  
**Found at (current code):** `atassessParamIO.c` 1150
**Lines at review (Oct 2026):** 1148

**Why it's thought to be a bug**

`min_TACchange = (int)...` would truncate a proportion to 0.

**Code at issue** — `atassessParamIO.c` line 1150 (located by name only; check this is the right place)  
Search for: `bm->RBCestimation.min_TACchange = Util_XML_Read_Value(fileName, ATLANTIS_ATTRIBUTE, bm->ec`

```c
 1148: 	get_TAC_mult(bm,"TAC_mult", &bm->tsTACmult, bm->t_units, warn);
 1149: 
 1150→ 	bm->RBCestimation.min_TACchange = Util_XML_Read_Value(fileName, ATLANTIS_ATTRIBUTE, bm->ecotest, 1, groupingNode, no_checking, "RBC_TACchange_min");   // Nov 2026: was cast to int so fractions became 0
 1151: 
 1152:     bm->RBCestimation.MULTISPestNspecies = (int)Util_XML_Read_Value(fileName, ATLANTIS_ATTRIBUTE, bm->ecotest, 1, groupingNode, integer_check, "MULTISPestNspecies");
```

**Suggested fix (from review):** check field type

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [X] B. Agree it's a bug — but fix it differently (describe below)
- [ ] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> Already fixed

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision B — already fixed in your working copy (batch 004): `min_TACchange` is no longer cast to `int`. Search for: `"RBC_TACchange_min"`.
- Your edit also removed the Nov 2026 comment from `myTACbuffer` on the same pattern; the fix itself (no `int` cast) is still in place.

---

## API-11

**possibly inverted condition** · Conf L / Sev M  
**Found at (current code):** `atassessParamIO.c` 1485
**Lines at review (Oct 2026):** 1482

**Why it's thought to be a bug**

`MeanLenAge` is read when `!flagLAdirect`, which looks opposite to the SigmaLenAge pattern.

**Code at issue** — `atassessParamIO.c` line 1485 (located by name only; check this is the right place)  
Search for: `attributeGroup = getParentNode(bm, fileName, groupingNode, "MeanLenAge", errorString, size`

```c
 1483:     }
 1484:     
 1485→ 	attributeGroup = getParentNode(bm, fileName, groupingNode, "MeanLenAge", errorString, sizeof(errorString));
 1486:     for (guild = 0; guild < bm->K_num_tot_sp; guild++) {
 1487:          if (FunctGroupArray[guild].speciesParams[assess_flag_id] > 0)
```

**Suggested fix (from review):** confirm meaning

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [ ] B. Agree it's a bug — but fix it differently (describe below)
- [Yes] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> 

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision C; no change.

---

## API-12

**float == TRUE** · Conf M / Sev L  
**Found at (current code):** `atassessParamIO.c` 496
**Lines at review (Oct 2026):** 496

**Why it's thought to be a bug**

`assess_flag == TRUE` here; elsewhere the test is `> 0`.

**Code at issue** — `atassessParamIO.c` line 496 (the line the review pointed to, found by its text)  
Search for: `if (FunctGroupArray[sp].speciesParams[assess_flag_id] == TRUE)`

```c
  494: 			case BIOMASS:
  495: 				/* So far only doing estimates for vertebrate species */
  496→ 				if (FunctGroupArray[sp].speciesParams[assess_flag_id] == TRUE)
  497: 					warn("%s originally set to being assessed in assess (sampling) prm, but no biomass pool groups may be assessed as yet\n",
  498: 							FunctGroupArray[sp].groupCode);
```

**Suggested fix (from review):** `> 0`

**Your response** (tick one; add detail in comments)
- [ ] A. Agree it's a bug — apply the suggested fix
- [ ] B. Agree it's a bug — but fix it differently (describe below)
- [Yes] C. Not a bug / intended behaviour — leave as is
- [ ] D. Unsure — Claude to investigate further and report back
- [ ] E. Real but defer (low priority / later)

**Your comments:**

> Changed to >0 anyway as doesn't make functional difference

**Outcome** _(Claude fills this in after the fix: date, change made, commit batch)_:

**Outcome:** 2026-11-20. Decision C, but changed to `> 0` anyway in your working copy (batch 004), for consistency; no functional difference. Search for: `if (FunctGroupArray[sp].speciesParams[assess_flag_id] > 0) {` in `readAssessmentParamsXML`.

---
