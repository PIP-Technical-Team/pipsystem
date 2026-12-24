# Methods in the old PIP pipeline

Reviewed 2026-12-17 at `38d066e42b5b913b520c7d533d10ff63006030b6`. This is the decision table for the [old pipeline rule](../AGENTS.md#rules). It follows the old pipeline’s own calculations from survey selection through estimates for common years (lineups) and countries with missing data. The code was read only. No data or results were checked.

Each row cites the first relevant line. Other line numbers in the last column refer to the same file unless a different file is named. Owners are proposals. Named exceptions start at **drop**. On December 18, 2026, Andres marked R032–R037 **keep** for survey price adjustment. Apply the minimum in local currency before conversion. Blank marks remain open. Package methods are listed separately for later review.

| id | stage | rule (plain words) | kind | where | code | applies to | proposed owner | mark | note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R001 | load | Select the 2021 and 2017 purchasing power parity (PPP) rounds. | filter | run.R:2 | `for (proj in c("ppp2021", "ppp2017")) {` | 2021 and 2017 PPP | pipdata |  | Lines 3–5 run both, then 9–11 set 2017 last |
| R002 | load | Use 2021 PPP when the project is unset. | default | _targets.R:17 | `unset = "ppp2021"` | all | pipdata |  | 19–27 accept only 2017 or 2021 |
| R003 | load | Use the DEV auxiliary series even with the production label. | adjustment | _targets.R:39 | `branch <- "DEV"` | all | pipdata |  | 41–42, 87 and _common.R:74 |
| R004 | load | Set the last country year to 2025. | filter | _targets.R:43 | `max_year_country <- 2025` | Through 2025 | pipdata |  | _common.R:5–14 passes the limits to pipfun |
| R005 | load | Set the last aggregate year to 2026. | filter | _targets.R:44 | `max_year_aggregate <- 2026` | Through 2026 | pipdata |  | _common.R:12 |
| R006 | load | Set the last lineup year to 2026. | filter | _targets.R:45 | `max_year_lineup <- 2026` | Through 2026 | pipdata |  | _common.R:13 |
| R007 | load | Exclude the Maddison series from the auxiliary inputs. | filter | R/utils.R:631 | `aux_tb[!(auxname %chin% c("maddison"))]` | all | pipaux |  |  |
| R008 | load | Request version 00 for every auxiliary series. | default | _common.R:60 | `aux_ver <- rep("00", length(aux_tb$auxname))` | all | pipload |  | 64–75 |
| R009 | load | Limit PPP to the chosen year and its highest release version. | filter | _common.R:116 | `m_rv <- ppp_v[ppp_year == py, max(ppp_rv)]` | all | pipaux |  | 119–123 |
| R010 | load | Within that release keep only the highest adaptation version. | filter | _common.R:119 | `max(ppp_av)` | all | pipaux |  | 121–123 |
| R011 | load | Mark all retained PPP records as the default. | adjustment | _common.R:124 | `ppp_default := TRUE` | all | pipaux |  |  |
| R012 | load | Take the consumer price index (CPI) from the column for the selected PPP year. | adjustment | _common.R:129 | `cpivar <- paste0("cpi", py)` | all | pipaux |  | 131 |
| R013 | load | Keep poverty lines for that PPP year only. | filter | _common.R:135 | `dl_aux$pl <- dl_aux$pl[ppp_year == py][,` | all | pipaux |  | 136–137 |
| R014 | load | Limit country profile tables with a PPP year to the selected round. | filter | _common.R:146 | `if ("ppp_year" %in% names(x)) {` | all | pipaux |  | 147–153 |
| R015 | load | Request only files for the poverty calculator. | filter | _common.R:166 | `filter_to_pc = TRUE,` | all | pipload |  | 164–168 |
| R016 | select surveys | Use survey decision file (PFW) rows marked for inclusion to match the inventory by country, survey ID year and acronym. | filter | R/db_filter_inventory.R:40 | `inpovcal == 1` | all | pipdata |  | 37–46 retain inventory entries at this match |
| R017 | select surveys | Take the highest geographic code across the five PFW domains for the survey identifier. | adjustment | R/db_filter_inventory.R:49 | `reporting_level := apply(.SD, MARGIN = 1, max),` | all | pipdata |  | 28–34, 50 and 101–108 |
| R018 | select surveys | Create a second series for every nonempty alternative welfare code. | adjustment | R/db_filter_inventory.R:56 | `alt <- dt[oth_welfare1_type != ""]` | all | pipdata |  | 67–86 |
| R019 | select surveys | Read an initial C or I in either case as consumption or income and otherwise leave the alternative type blank. | adjustment | R/db_filter_inventory.R:70 | `welfare_type := fcase(` | all | pipdata |  | 71–74 |
| R020 | select surveys | Remove PC-GROUP files from ordinary processing. | filter | _targets.R:115 | `_[module != "PC-GROUP"]` | all | pipdata |  | 158–167 uses a separate route for grouped data |
| R021 | select surveys | Match PFW again and process only entries with inclusion equal to one. | filter | R/find_new_svy_data.R:30 | `pi2[inpovcal == 1]` | all | pipdata |  | 25–27 and R/create_cache_file.R:50–57 |
| R022 | clean | Treat INC as income and every other code as consumption. | default | R/process_svy_data_to_cache.R:71 | `wt <- fifelse(wt == "INC", "income", "consumption")` | all | pipdata |  | 70 and 110 |
| R023 | clean | Use alternative welfare only when its PFW code equals the first lowercase letter of the requested type. | adjustment | R/process_svy_data_to_cache.R:101 | `"" && !is.na(pfw$oth_welfare1_type)) {` | all | pipdata |  | 94–99 match by country, ID year and acronym, 102–106 substitute welfare |
| R024 | clean | Remove T0 and convert the grouped data type to a number before cleaning. | adjustment | R/db_clean_data.R:42 | `gd_type <- as.numeric(sub("T0", "", unique(dt$gd_type)))` | all | pipdata |  | 56–62 and 72–93 |
| R025 | clean | Clean microdata and imputed records using welfare and weight before any split by imputation. | adjustment | R/db_clean_data.R:45 | `if (dist_type == "micro") {` | all | pipdata |  | 47–52 and 118–125 |
| R026 | clean | For aggregate data keep only rural and urban records. | filter | R/db_clean_data.R:66 | `dt_rural <- dt[dt$area == "rural"]` | all | pipdata |  | 67 and 100–116 allow either alone |
| R027 | clean | Clean each available rural and urban group separately before combining them. | adjustment | R/db_clean_data.R:70 | `if (nrow(dt_rural) > 0) {` | all | pipdata |  | 72–102 |
| R028 | clean | Choose the first highest scoring geographic field for reporting. | adjustment | R/process_svy_data_to_cache.R:127 | `get_ordered_level(df, .x)` | all | pipdata |  | 126, 128–130 and 306–318 score national alone 1, rural then urban 2, other patterns 3. Also R/from_gd_2_synth.R:333–340 |
| R029 | deflate | Match PPP by country and PPP level without dropping unmatched observations. | adjustment | R/process_svy_data_to_cache.R:139 | `df <- joyn::joyn(df, ppp_table,` | all | pipdata |  | 140–146 |
| R030 | deflate | Round the survey year to two decimal places before matching CPI. | adjustment | R/process_svy_data_to_cache.R:151 | `df[, survey_year := round(survey_year, 2)]` | all | pipdata |  |  |
| R031 | deflate | Match CPI by country, rounded year, acronym and CPI level without dropping unmatched observations. | adjustment | R/process_svy_data_to_cache.R:154 | `df <- joyn::joyn(df, cpi_table,` | all | pipdata |  | 155–164 |
| R032 | deflate | Set minimum daily welfare to 0.28 in 2021 PPP. | floor | R/process_svy_data_to_cache.R:173 | `if (py == 2021) {` | 2021 PPP | pipdata | keep | 174, R/from_gd_2_synth.R:264–265, R/cmd_estimate_dist.R:146 and R/lineup_estimate.R:142 |
| R033 | deflate | Set minimum daily welfare to 0.25 in 2017 PPP. | floor | R/process_svy_data_to_cache.R:175 | `} else if (py == 2017) {` | 2017 PPP | pipdata | keep | 176, R/from_gd_2_synth.R:266–267, R/cmd_estimate_dist.R:147 and R/lineup_estimate.R:143 |
| R034 | deflate | Set minimum daily welfare to 0.22 in 2011 PPP. | floor | R/process_svy_data_to_cache.R:177 | `} else if (py == 2011) {` | 2011 PPP | pipdata | keep | 178, R/from_gd_2_synth.R:268–269, R/cmd_estimate_dist.R:148 and R/lineup_estimate.R:144. Outside the two project options |
| R035 | deflate | Use zero as the minimum for other numeric PPP years. | floor | R/process_svy_data_to_cache.R:180 | `bc <- 0` | Other PPP rounds | pipdata | keep | R/from_gd_2_synth.R:271, R/cmd_estimate_dist.R:149 and R/lineup_estimate.R:145 |
| R036 | deflate | Convert the minimum to local currency by multiplying by PPP and CPI. | adjustment | R/process_svy_data_to_cache.R:186 | `bc_lcu := get("bc")*ppp*cpi` | all | pipdata | keep | Also R/from_gd_2_synth.R:292 |
| R037 | deflate | Replace welfare at or below the local minimum before converting to PPP. | floor | R/process_svy_data_to_cache.R:188 | `][welfare <= bc_lcu,` | all | pipdata | keep | 189–200 and R/from_gd_2_synth.R:294–303 |
| R038 | deflate | Leave survey weights unchanged by the population adjustment. | adjustment | R/process_svy_data_to_cache.R:210 | `if ( FALSE)  {` | all | pipdata |  | The condition disables lines 211–217 |
| R039 | deflate | Return no cleaned survey when preparation raises an error or warning. | filter | R/process_svy_data_to_cache.R:233 | `error = function(e) {` | all | pipdata |  | 234–248 |
| R040 | grouped data | Evaluate the PFW domain fields as a sequence and pass its last result to the maximum calculation. | adjustment | R/from_gd_2_synth.R:36 | `domain_vars <- grep("domain$", names(pfw), value = TRUE)` | all | pipdata |  | 37–41 and 95–104. The ordinary route at R/db_filter_inventory.R:49 compares five fields |
| R041 | grouped data | Use only PFW rows requesting grouped data with a matching country and year in the grouped means. | filter | R/from_gd_2_synth.R:52 | `gpfw <- joyn::joyn(pfw[use_groupdata == 1], gdm,` | all | pipdata |  | 53–56 do not match on welfare type or acronym |
| R042 | grouped data | Require population for that country, area and year. | filter | R/from_gd_2_synth.R:57 | `joyn::joyn(pop,` | all | pipdata |  | 58–61 |
| R043 | grouped data | Use national CPI for domain 1 and the area CPI otherwise. | adjustment | R/from_gd_2_synth.R:64 | `fifelse(cpi_domain == 1, "national", data_level)` | all | pipdata |  |  |
| R044 | grouped data | Use national PPP for domain 1 and the area PPP otherwise. | adjustment | R/from_gd_2_synth.R:66 | `fifelse(ppp_domain == 1, "national", data_level)` | all | pipdata |  |  |
| R045 | grouped data | Require a CPI match by country, CPI level, acronym and year. | filter | R/from_gd_2_synth.R:68 | `gpfw <- joyn::joyn(gpfw, cpi,` | all | pipdata |  | 27–29 and 69–72 |
| R046 | grouped data | Require a PPP match by country and PPP level. | filter | R/from_gd_2_synth.R:73 | `joyn::joyn( ppp,` | all | pipdata |  | 74–77 |
| R047 | grouped data | Convert monthly group means to daily means by multiplying by 12 divided by 365. | adjustment | R/from_gd_2_synth.R:80 | `gpfw[, survey_mean_lcu := survey_mean_lcu * (12/365)]` | all | pipaux |  | Also R/utils.R:686 |
| R048 | grouped data | Take distinct survey and domain combinations before creating synthetic observations. | filter | R/from_gd_2_synth.R:95 | `ugpfw <- unique(gpfw[, ..uvars])` | all | pipdata |  | 85–104 |
| R049 | grouped data | Keep the largest filename in each country and survey ID year, including ties. | filter | R/from_gd_2_synth.R:116 | `_[, .SD[filename  == max(filename)],` | all | pipdata |  | 113–117 and 189–192. The data request at 184–186 specifies country and year only |
| R050 | grouped data | Restrict synthetic observations to requested countries when a list is supplied. | filter | R/from_gd_2_synth.R:165 | `if (!is.null(cts)) {` | all | pipdata |  | 166 and _targets.R:52. Unrestricted here |
| R051 | grouped data | Restrict synthetic observations to requested years when a list is supplied. | filter | R/from_gd_2_synth.R:169 | `if (!is.null(yrs)) {` | all | pipdata |  | 170 and _targets.R:52. Unrestricted here |
| R052 | grouped data | Use national for a single blank or missing area label. | default | R/from_gd_2_synth.R:218 | `if (lal == 1) {` | all | pipdata |  | 219–223 |
| R053 | grouped data | Pair each area with grouped inputs for that level only. | filter | R/from_gd_2_synth.R:232 | `dt_area   <- dt[area == i]` | all | pipdata |  | 229–233 |
| R054 | grouped data | Remove the first non-digit from the area group code and convert it to a number. | adjustment | R/from_gd_2_synth.R:235 | `gd_type   <- sub("\\D", "", gpfw_ji$gd_type)` | all | pipdata |  | 236–244 |
| R055 | grouped data | Reconstruct each area using grouped welfare, weights, the daily mean and its population. | adjustment | R/from_gd_2_synth.R:275 | `wbpip:::sd_create_synth_vector` | all | pipster |  | 276–278 |
| R056 | grouped data | Treat reconstructed observations as microdata and clear the grouped type and alternative welfare. | adjustment | R/from_gd_2_synth.R:284 | `distribution_type = "micro",` | all | pipdata |  | 285–289 |
| R057 | grouped data | Use missing welfare and weight for an area if reconstruction or conversion raises an error or warning. | default | R/from_gd_2_synth.R:307 | `error = function(e) {` | all | pipdata |  | 248–251 and 308–314 |
| R058 | grouped data | Force national reporting when the computed domain is one. | adjustment | R/from_gd_2_synth.R:341 | `if (md == 1) {` | all | pipdata |  | 338–343 |
| R059 | grouped data | Decode CON as consumption and INC as income, leaving other welfare types blank. | adjustment | R/pip_update_cache_inventory.R:69 | `wt == "CON" , "consumption" ,` | all | pipdata |  | 65–72 |
| R060 | grouped data | Keep only survey prefixes present in PFW links. | filter | R/utils.R:501 | `svy_in_pfw <- dl_aux$pfw[, link]` | all | pipdata |  | 503–512 match country, year and acronym |
| R061 | grouped data | Skip the calculation for any saved survey that raises a read error or warning. | filter | R/mapping.R:12 | `error   = function(e) NULL,` | all | pipdata |  | 13, 21–22, 259–260, 292–293 and 312–313 |
| R062 | mean | Match grouped means by survey ID and welfare type and order them by population level. | adjustment | R/utils.R:675 | `dt. <- joyn::joyn(x          = cache_inventory,` | all | pipdata |  | 676–690 |
| R063 | mean | Omit a survey mean when its calculation fails. | filter | R/db_compute_survey_mean.R:32 | `error = function(e) {` | all | pipster |  | 33–36 and R/db_create_lcu_table.R:40 |
| R064 | mean | Use the microdata method for microdata and imputations, and supplied means for group and aggregate data. | adjustment | R/db_compute_survey_mean.R:49 | `md_compute_survey_mean(dt, gd_mean)` | all | pipster |  | 50–52 and 110–131 |
| R065 | mean | Weight local welfare within each imputation and reporting level using the survey weights. | adjustment | R/db_compute_survey_mean.R:80 | `fgroup_by(imputation_id, reporting_level)` | all | pipster |  | 81–82 |
| R066 | mean | Weight each imputation mean by its total weight when forming a reporting level mean. | adjustment | R/db_compute_survey_mean.R:84 | `fgroup_by(reporting_level)` | all | pipster |  | 85–86 |
| R067 | mean | Attach distinct survey characteristics by position and repeat rows when the counts differ. | adjustment | R/db_compute_survey_mean.R:89 | `dt <- if (fnrow(udt_vars) == fnrow(dt)) {` | all | pipdata |  | 74–76 and 90–96 |
| R068 | mean | Match means to PFW by country, survey ID year and acronym, dropping PFW-only rows and stopping on unmatched means. | filter | R/db_create_lcu_table.R:55 | `dt <- joyn::joyn(dt, pfw_table,` | all | pipdata |  | 45–52 and 56–78 |
| R069 | mean | Hide the series matching the alternative welfare type in country profiles. | adjustment | R/db_create_lcu_table.R:98 | `welfare_type == "income"` | all | pipdata |  | 99–100 test a lowercase i or c and change the PFW display flag |
| R070 | mean | Show the opposite welfare type in country profiles. | adjustment | R/db_create_lcu_table.R:101 | `welfare_type == "consumption"` | all | pipdata |  | 102–103 change the PFW display flag |
| R071 | mean | Require a population series for each country and population level and remove unused series. | filter | R/db_create_lcu_table.R:115 | `dt <- joyn::joyn(dt, pop_nested,` | all | pipdata |  | 116–132 |
| R072 | mean | Use the matching year’s population with weight one for whole survey years. | adjustment | R/adjust_aux_values.R:47 | `if (svy_year %% 1 == 0) {` | all | pipaux |  | 48, 66–67, 87–90 and R/db_create_lcu_table.R:146–150 |
| R073 | mean | For fractional survey years weight the two adjacent years by one minus the fraction and the fraction in input order. | adjustment | R/adjust_aux_values.R:50 | `weight2 <- svy_year %% 1` | all | pipaux |  | 51–52, 69–71 and 87–90 |
| R074 | mean | Return a missing population on a weighted mean error. | default | R/adjust_aux_values.R:33 | `safe_weighted_mean <- purrr::possibly(function(x, w) {` | all | pipaux |  | 34–35 |
| R075 | mean | Require a separate population match by country, reporting year and population level. | filter | R/db_create_lcu_table.R:156 | `dt <- joyn::joyn(dt, pop_table,` | all | pipdata |  | 157–180 discard population-only rows |
| R076 | mean | Require CPI by country, survey year, acronym and CPI level and remove price-only rows. | filter | R/db_create_dsm_table.R:33 | `dt <- joyn::joyn(lcu_table, cpi_table,` | all | pipdata |  | 34–55 |
| R077 | mean | Use only default PPP rows and require a match by country and PPP level. | filter | R/db_create_dsm_table.R:60 | `ppp_table <- ppp_table[ppp_default == TRUE]` | all | pipdata |  | 63–93 remove price-only rows |
| R078 | mean | Convert each local survey mean with its matched PPP and CPI. | adjustment | R/db_create_dsm_table.R:98 | `dt$survey_mean_ppp <-` | all | pipster |  | 99–101 |
| R079 | mean | Split by country and comparability group before recombining, excluding rows with missing group keys. | filter | R/db_create_dsm_table.R:106 | `split(dt, list(dt$country_code, dt$survey_comparability))` | all | pipdata |  | 107–120 |
| R080 | mean | Use one reporting year or the first and last reporting years in each group as the comparable period. | adjustment | R/db_create_dsm_table.R:108 | `if (nrow(x) == 1) {` | all | pipdata |  | 109–117 |
| R081 | mean | Flag national observations for lineup use. | filter | R/pipdm_utils.R:18 | `check <- (dt$reporting_level == "national")` | all | pipdata |  | 23 and R/db_create_dsm_table.R:128 |
| R082 | mean | Also flag rural or urban observations in files with exactly two rows. | filter | R/pipdm_utils.R:19 | `dt$n_rl == 2` | all | pipdata |  | 15 and 23 |
| R083 | mean | Also flag countries with zero recorded national observations in the frequency table. | filter | R/pipdm_utils.R:20 | `dt$country_code %in% cc` | all | pipdata |  | 36–42 |
| R084 | mean | Select rural and urban rows for aggregation only when the file has exactly two rows. | filter | R/db_create_dsm_table.R:133 | `dt$n_rl == 2` | all | pipdata |  | 131–135 and 211 |
| R085 | mean | Replace reporting-year population with survey-year population. | adjustment | R/db_create_dsm_table.R:146 | `dt[, reporting_pop := survey_pop]` | all | pipdata |  |  |
| R086 | mean | Calculate the combined local mean using population weights. | adjustment | R/db_create_dsm_table.R:231 | `survey_mean_lcu      = collapse::fmean(` | all | pipster |  | 232–234 and 256 |
| R087 | mean | Calculate the combined PPP mean separately using population weights. | adjustment | R/db_create_dsm_table.R:235 | `survey_mean_ppp      = collapse::fmean(` | all | pipster |  | 236–238 and 256 |
| R088 | mean | Sum the populations of the selected areas for the national row. | adjustment | R/db_create_dsm_table.R:239 | `reporting_pop           = collapse::fsum(reporting_pop),` | all | pipster |  |  |
| R089 | mean | Clear PPP and CPI on the combined national row. | adjustment | R/db_create_dsm_table.R:240 | `ppp                     = NA,` | all | pipdata |  | 241–247 set national levels |
| R090 | mean | Exclude the combined row from further aggregation and lineup flags. | filter | R/db_create_dsm_table.R:251 | `is_used_for_line_up     = FALSE,` | all | pipdata |  | 252 |
| R091 | mean | After sorting by survey ID retain one row per country, reporting level, welfare type and survey year. | filter | R/db_create_dsm_table.R:172 | `data.table::setorder(dt, survey_id)` | all | pipdata |  | 182–187 |
| R092 | mean | Set every geographic data level to national for national reporting. | adjustment | R/db_create_dsm_table.R:191 | `(dt_vars) := lapply(.SD` | all | pipdata |  | 180 and 192–195 |
| R093 | growth | Pair GDP and private consumption by country, level and year and attach the income group by country and year. | adjustment | R/refy_mean_inc_group.R:31 | `nac <- joyn::joyn(gdp, pce,` | all | pipaux |  | 32–39 |
| R094 | growth | Fill missing income groups forward and then backward within country and level. | default | R/refy_mean_inc_group.R:40 | `fgroup_by(country_code, data_level)` | all | pipaux |  | 41–46 precede the year sort, repeated at 206–212 after sorting |
| R095 | growth | Order by year and turn changes in GDP and consumption between successive rows into growth factors. | adjustment | R/refy_mean_inc_group.R:46 | `roworderv(c("country_code", "data_level", "year"))` | all | pipster |  | 47–49 |
| R096 | growth | Apply 70 percent of growth to consumption welfare. | adjustment | R/refy_mean_inc_group.R:30 | `passthrough <- .7` | all | pipster |  | 54–56 and R/utils.R:368–369 rescale the change from one |
| R097 | growth | Apply the full growth rate to income welfare. | adjustment | R/refy_mean_inc_group.R:52 | `fmutate(inc_growth = select_cum_growth(gdp_gr, pce_gr,` | all | pipster |  | 53 and R/utils.R:359, 368–369 |
| R098 | growth | Start each cumulative growth index at one. | adjustment | R/utils.R:371 | `SelectCumGrowth(gdpg, pceg, inc_group)` | all | pipster |  | R/utils.R:1 loads src/SelectCumGrowth.cpp:14 |
| R099 | growth | When private consumption growth is missing, compound GDP growth instead. | default | R/utils.R:371 | `SelectCumGrowth(gdpg, pceg, inc_group)` | all | pipster |  | src/SelectCumGrowth.cpp:17–19 |
| R100 | growth | When GDP growth alone is missing, compound private consumption growth instead. | default | R/utils.R:371 | `SelectCumGrowth(gdpg, pceg, inc_group)` | all | pipster |  | src/SelectCumGrowth.cpp:20–21 |
| R101 | growth | When both exist, compound GDP growth for low and lower-middle income groups and private consumption growth otherwise. | adjustment | R/utils.R:371 | `SelectCumGrowth(gdpg, pceg, inc_group)` | all | pipster |  | src/SelectCumGrowth.cpp:22–26 |
| R102 | select anchors | Assign income to identifiers containing the income code and consumption to the rest. | default | R/refy_mean_inc_group.R:68 | `grepl("_INC_", cache_id)` | all | pipdata |  |  |
| R103 | select anchors | Require a matching PFW survey to obtain the reporting year. | filter | R/refy_mean_inc_group.R:70 | `joyn::joyn(rpfw,` | all | pipdata |  | 63–65 and 71–76 |
| R104 | select anchors | Keep the first welfare type per country and reporting year after sorting by country, welfare type and year. | filter | R/refy_mean_inc_group.R:77 | `roworder(country_code, welfare_type, year)` | all | pipdata |  | 82–91 |
| R105 | select anchors | Keep only means that match the selected country, welfare type and reporting year. | filter | R/refy_mean_inc_group.R:104 | `joyn::joyn(w2k,` | all | pipdata |  | 105–108 |
| R106 | select anchors | Use national accounts at national level for a single row and at reporting level otherwise. | adjustment | R/refy_mean_inc_group.R:113 | `fifelse(ndl == 1, "national", reporting_level)` | all | pipdata |  | 111–115 |
| R107 | select anchors | In countries with multiple levels discard a year’s lone nonnational row. | filter | R/refy_mean_inc_group.R:143 | `maxrlid > 1 & nry == 1 & reporting_level != "national", FALSE,` | all | pipster |  | 124–136 and 150 |
| R108 | select anchors | In those countries discard the national row in years with several rows. | filter | R/refy_mean_inc_group.R:145 | `maxrlid > 1 & nry > 1 & reporting_level == "national", FALSE,` | all | pipster |  | 150 |
| R109 | select anchors | Represent fractional survey dates with two rows and other dates with one. | adjustment | R/refy_mean_inc_group.R:159 | `fmutate(freq = fifelse(survey_year %% 1 > 0, 2, 1),` | all | pipster |  | 160–162 default a missing count to one |
| R110 | select anchors | Assign the earlier calendar year to the first row and the following year when the sequence number is two. | adjustment | R/refy_mean_inc_group.R:164 | `ftransform(year_floor   = floor(survey_year),` | all | pipster |  | 165–171 |
| R111 | select anchors | Match the accounts index by country, level and year, using the consumption index for consumption and the income index otherwise. | adjustment | R/refy_mean_inc_group.R:177 | `dynac <- joyn::joyn(sy, nac,` | all | pipster |  | 178–183 and 199–205 |
| R112 | select anchors | Weight the survey-date index by one minus the year fraction for the first row and the fraction for other rows. | adjustment | R/refy_mean_inc_group.R:184 | `ftransform(dist_weight = fifelse(yid == 1,` | all | pipster |  | 185–189 |
| R113 | select anchors | Pair every survey anchor with every configured reference year. | adjustment | R/refy_mean_inc_group.R:196 | `rynac <- tidyr::expand_grid(dynac,` | all | pipster |  | 197–203 |
| R114 | select anchors | Classify years before, after or between surveys by welfare type using the signed year gap. | adjustment | R/refy_mean_inc_group.R:232 | `ftransform(diff_year = reference_year - survey_year)` | all | pipster |  | 233–245 give exact survey years priority |
| R115 | select anchors | For a year between surveys keep the nearest survey on each side within welfare type. | filter | R/refy_mean_inc_group.R:271 | `min_diff_welfare_sign*sign == diff_year` | all | pipster |  | 260–261 |
| R116 | select anchors | Outside the survey range retain only candidates at the smallest absolute gap across welfare types. | filter | R/refy_mean_inc_group.R:273 | `min_diff*sign == diff_year` | all | pipster |  | 263–264 |
| R117 | select anchors | For an exact survey year keep observations with zero year gap. | filter | R/refy_mean_inc_group.R:275 | `lineup_case == "svy_year" & diff_year == 0, TRUE,` | all | pipster |  | 234 and 240–241 |
| R118 | select anchors | With four retained candidates discard non-consumption observations from the two-sided case. | filter | R/refy_mean_inc_group.R:286 | `ftransform(keep = fifelse(lineup_case == "mixed"` | all | pipster |  | 279–283 and 287–290 |
| R119 | select anchors | With three candidates drop a lone observation from a case other than the two-sided case. | filter | R/refy_mean_inc_group.R:293 | `ftransform(keep = fifelse(lineup_case != "mixed"` | all | pipster |  | 294–297 |
| R120 | select anchors | With two candidates drop a lone representative of a case if it measures something other than consumption. | filter | R/refy_mean_inc_group.R:300 | `ftransform(keep = fifelse(keep == TRUE` | all | pipster |  | 301–305 |
| R121 | select anchors | Require population for the country, reporting level and reference year. | filter | R/refy_mean_inc_group.R:307 | `joyn::joyn(pop,` | all | pipster |  | 308–311 |
| R122 | predict means | Require the reference index to lie strictly between two survey indices and reject a single anchor for this test. | adjustment | R/utils.R:230 | `if (length(svy)  == 1)` | all | pipster |  | 238 and R/refy_mean_inc_group.R:338–340 |
| R123 | predict means | Treat an inconclusive index or direction test as false. | default | R/utils.R:255 | `fifelse(!isTRUE(x), FALSE, TRUE)` | all | pipster |  | R/refy_mean_inc_group.R:339–344 |
| R124 | predict means | Interpolate linearly in the accounts index only for a two-sided pair passing both the range and direction tests. | adjustment | R/refy_mean_inc_group.R:347 | `fmutate(ref_mean =` | all | pipster |  | 348–354 and R/utils.R:289–290 |
| R125 | predict means | Otherwise fill a missing prediction with the survey mean times the reference index divided by the survey index. | default | R/refy_mean_inc_group.R:359 | `ftransform(ref_mean = fifelse(is.na(ref_mean),` | all | pipster |  | 360–361 |
| R126 | predict means | Give one anchor weight one, or each of two anchors one minus its share of the total absolute year gap. | adjustment | R/utils.R:397 | `if (ls == 1)` | all | pipster |  | 398–402 and R/refy_mean_inc_group.R:363–369 |
| R127 | predict means | Classify two-sided cases as interpolation, exact matches as survey and remaining cases as extrapolation. | adjustment | R/refy_mean_inc_group.R:371 | `lineup_case == "mixed"` | all | pipster |  | 372–373 and 413 mark both nonsurvey cases as interpolated |
| R128 | predict means | Use reference-year population in place of survey population and average it with the distance weights. | adjustment | R/refy_mean_inc_group.R:400 | `out <- joyn::joyn(` | all | pipster |  | 402–416 |
| R129 | distribution | Calculate Lorenz curves only for microdata, including synthetic records labelled as microdata. | filter | R/db_compute_lorenz.R:13 | `if (dist_type == "micro") {` | all | pipster |  | 14–21 use local welfare and weights |
| R130 | distribution | Omit failed Lorenz curves. | filter | R/db_compute_lorenz.R:26 | `error = function(e) {` | all | pipster |  | 27–29 and R/mapping.R:264 |
| R131 | distribution | Return no distribution statistics for a failed calculation. | filter | R/db_compute_dist_stats.R:30 | `error = function(e) {` | all | pipster |  | 31–33 |
| R132 | distribution | Take the PPP means for the current survey file and identify them by reporting level. | adjustment | R/db_compute_dist_stats.R:54 | `mean  <- mean_table[cache_id == ci,` | all | pipster |  | 55–58 |
| R133 | distribution | Visit each population level but select observations by matching reporting level. | filter | R/db_compute_dist_stats.R:65 | `data.table::setorder(dt, pop_data_level, welfare_ppp)` | all | pipster |  | 66–78 and 204 |
| R134 | distribution | For GROUP use cumulative welfare, weights and the level mean for grouped statistics. | adjustment | R/db_compute_dist_stats.R:206 | `if (source == "GROUP") {` | all | pipster |  | 208 and 140–147 |
| R135 | distribution | For other sources with one imputation use PPP welfare, weights and the level mean. | adjustment | R/db_compute_dist_stats.R:212 | `is_imputed <- length(unique(df$imputation_id)) > 1` | all | pipster |  | 220 and 126–130 |
| R136 | distribution | For multiple imputations calculate statistics separately without supplying a level mean. | adjustment | R/db_compute_dist_stats.R:158 | `dl <- split(dt, f = list(dt$imputation_id))` | all | pipster |  | 161, 124–130 and 214–216 |
| R137 | distribution | Average each statistic across imputations without further weights. | adjustment | R/db_compute_dist_stats.R:169 | `for (x in stats_names) {` | all | pipster |  | 170 and 184–188 |
| R138 | distribution | Add pooled national statistics only for multiple population levels outside domain D1. | filter | R/db_compute_dist_stats.R:80 | `if (data_level != "D1" && length(pop_level) > 1) {` | all | pipster |  | 81–114 |
| R139 | distribution | For pooled GROUP data reconstruct each area using its PPP mean and population in the survey ID year. | adjustment | R/db_compute_dist_stats.R:82 | `if (source == "GROUP") {` | all | pipster |  | 85–94 and 239–255 |
| R140 | distribution | Pool other sources directly and calculate national statistics by imputation count without a supplied national mean. | adjustment | R/db_compute_dist_stats.R:98 | `wf <- data.table::copy(dt)` | all | pipster |  | 101–114 |
| R141 | distribution | Only nonempty quantile vectors supply numbered deciles. | filter | R/db_create_dist_table.R:56 | `if (length(.x) > 0) {` | all | pipster |  | 57–58 and 76–82 |
| R142 | distribution | Use the first result to select the remaining statistics for all surveys. | filter | R/db_create_dist_table.R:88 | `dsnames <- names(dl[[1]][[1]])` | all | pipdata |  | 89–100 |
| R143 | distribution | Require matching deciles and statistics by file and reporting level. | filter | R/db_create_dist_table.R:124 | `df <- joyn::joyn(qt, ds,` | all | pipdata |  | 125–140 |
| R144 | distribution | Keep matches with survey means and stop if statistics have no corresponding mean. | filter | R/db_create_dist_table.R:168 | `dt <- joyn::joyn(df, dsm_table,` | all | pipdata |  | 169–179, 194–215 |
| R145 | distribution | Convert the PPP median to local currency by multiplying by PPP and CPI. | adjustment | R/db_create_dist_table.R:223 | `survey_median_lcu := survey_median_ppp*ppp*cpi,` | all | pipster |  |  |
| R146 | reference estimates | Keep the reference reporting year when attaching survey statistics by survey and population level. | adjustment | R/db_create_ref_estimation_table.R:17 | `dist_table$reporting_year <- NULL` | all | pipdata |  | 18–28 |
| R147 | reference estimates | Clear both medians, inequality measures and ten deciles for interpolated rows. | adjustment | R/db_create_ref_estimation_table.R:31 | `dist_cols <- c(` | all | pipdata |  | 32–38 and 105–110 |
| R148 | reference estimates | Remove observations with missing predicted PPP means. | filter | R/db_create_ref_estimation_table.R:49 | `dt <- dt[!is.na(predicted_mean_ppp), ]` | all | pipdata |  |  |
| R149 | reference estimates | Remove reference observations with missing PPP factors. | filter | R/db_create_ref_estimation_table.R:61 | `dt <- dt[!is.na(ppp), ]` | all | pipdata |  |  |
| R150 | survey estimates | Use the reporting year from the survey means when pairing means and statistics. | adjustment | R/db_create_svy_estimation_table.R:16 | `dist_table$reporting_year <- NULL` | all | pipdata |  | 17–23 |
| R151 | survey estimates | Attach GDP by country, reporting year and GDP level, retaining unmatched surveys. | adjustment | R/db_create_svy_estimation_table.R:27 | `dt <- data.table::merge.data.table(` | all | pipdata |  | 28–32 |
| R152 | survey estimates | Attach private consumption by country, reporting year and consumption level, retaining unmatched surveys. | adjustment | R/db_create_svy_estimation_table.R:36 | `dt <- data.table::merge.data.table(` | all | pipdata |  | 37–41 |
| R153 | survey estimates | Remove survey estimates with missing PPP means. | filter | R/db_create_svy_estimation_table.R:54 | `dt <- dt[!is.na(survey_mean_ppp), ]` | all | pipdata |  |  |
| R154 | survey estimates | Remove survey estimates with missing PPP factors. | filter | R/db_create_svy_estimation_table.R:67 | `dt <- dt[!is.na(ppp), ]` | all | pipdata |  | Includes combined rows created at R/db_create_dsm_table.R:240 |
| R155 | coverage | Within each country, reporting year, level, welfare type and region take the first and last listed survey dates as candidates. | adjustment | R/db_create_coverage_table.R:48 | `.(survey_year = toString(survey_year)),` | all | pipster |  | 49–67 use the last only when there are several |
| R156 | coverage | Use national population for coverage outside the designated list. | filter | R/db_create_coverage_table.R:73 | `(pop_data_level == "national"` | all | pipster |  | 74 and 78–81 |
| R157 | coverage | Use nonnational populations instead of national totals for Argentina and China. | exception | _targets.R:304 | `urban_rural_countries = c("ARG", "CHN"),` | ARG, CHN | pipster | drop | R/db_create_coverage_table.R:72–81. This argument replaces the longer default at line 28 |
| R158 | coverage | Keep only population years in the reference series. | filter | R/db_create_coverage_table.R:84 | `pop_table <- pop_table[year %in% ref_years, ]` | all | pipster |  |  |
| R159 | coverage | Take the region and Africa grouping from the country list for population records. | adjustment | R/db_create_coverage_table.R:93 | `cl_table[, c('country_code', 'region_code', 'africa_split_code')],` | all | pipaux |  | 90–96. Region remains a matching key at 125 |
| R160 | coverage | Match historical income group to country and data year. | adjustment | R/db_create_coverage_table.R:99 | `pop_table <- joyn::joyn(` | all | pipaux |  | 100–106 |
| R161 | coverage | Fill missing historical income groups forward then backward within country. | default | R/db_create_coverage_table.R:110 | `incgroup_historical := na_locf(incgroup_historical),` | all | pipaux |  | 111–112 |
| R162 | coverage | Include survey and population records by country, reporting year, reporting level and region even without a survey match. | adjustment | R/db_create_coverage_table.R:122 | `dt <- joyn::joyn(` | all | pipster |  | 123–129 |
| R163 | coverage | Remove rows with missing population. | filter | R/db_create_coverage_table.R:134 | `dt <- dt[!is.na(pop), ]` | all | pipster |  |  |
| R164 | coverage | Choose the latest available survey on or before the reporting year. | adjustment | R/db_create_coverage_table.R:246 | `survey_year_before <- data.table::fcase(` | all | pipster |  | 247–254 |
| R165 | coverage | Choose the earliest available survey on or after the reporting year. | adjustment | R/db_create_coverage_table.R:256 | `survey_year_after <- data.table::fcase(` | all | pipster |  | 257–264 |
| R166 | coverage | Count only surveys at most three years from the reporting date. | filter | R/db_create_coverage_table.R:137 | `year_threshold <- 3` | all | pipster |  | 158, 164 and 287–289 |
| R167 | coverage | Within three years of 2019.5 require both dates on the same side of the break, counting a survey at the break on the earlier side. | filter | R/db_create_coverage_table.R:138 | `year_break <- 2019.5` | 2016.5 to 2022.5 | pipster |  | 277–289. The rule applies across countries |
| R168 | coverage | Treat missing validity results as no coverage. | default | R/db_create_coverage_table.R:291 | `valid_survey[is.na(valid_survey)] <- FALSE` | all | pipster |  |  |
| R169 | coverage | Count a country and area as covered when either candidate qualifies. | adjustment | R/db_create_coverage_table.R:155 | `coverage := is_coverage_survey_valid(` | all | pipster |  | 156–167 |
| R170 | coverage | Weight each region’s coverage by population within year. | adjustment | R/db_create_coverage_table.R:174 | `fsummarise(coverage = fmean(coverage, pop))` | all | pipster |  | 172–175 |
| R171 | coverage | Weight world coverage by population across all regions by year. | adjustment | R/db_create_coverage_table.R:180 | `fsummarise(coverage = fmean(coverage, pop))` | all | pipster |  | 178–182 |
| R172 | coverage | Exclude the OHI region from the separate TOT series. | filter | R/db_create_coverage_table.R:186 | `fsubset(region_code != "OHI")` | all | pipster |  | 185–190 |
| R173 | coverage | Calculate TOT with a population-weighted mean of the remaining coverage indicators. | adjustment | R/db_create_coverage_table.R:188 | `fsummarise(coverage = stats::weighted.mean(coverage, pop))` | all | pipster |  |  |
| R174 | coverage | Limit combined income-group coverage to low and lower-middle income observations. | filter | R/db_create_coverage_table.R:194 | `c("Low income", "Lower middle income")` | all | pipster |  | 193–199 |
| R175 | coverage | Weight combined income-group coverage by population by year. | adjustment | R/db_create_coverage_table.R:196 | `fsummarise(coverage = fmean(coverage, pop))` | all | pipster |  |  |
| R176 | coverage | Return no Africa subgroup rows without a split code and exclude uncoded observations otherwise. | filter | R/db_create_coverage_table.R:201 | `if (dt[!is.na(africa_split_code), .N] == 0L) {` | all | pipster |  | 202–209 |
| R177 | coverage | Weight coverage within each Africa subgroup and year by population. | adjustment | R/db_create_coverage_table.R:210 | `fgroup_by(reporting_year, africa_split_code)` | all | pipster |  | 211–214 |
| R178 | coverage | Multiply regional and income-group coverage by 100 and round to two decimal places. | adjustment | R/db_create_coverage_table.R:226 | `round(out$region$coverage * 100, digits)` | all | pipster |  | 227 and _targets.R:305 |
| R179 | withhold results | Match world coverage to combined low and lower-middle income coverage by reporting year. | filter | R/db_create_censoring_table.R:22 | `wld <- data.table::merge.data.table(` | all | pipster |  | 23–25 |
| R180 | withhold results | Set world coverage to zero for the withholding test if combined income-group coverage is below 50 percent. | adjustment | R/db_create_censoring_table.R:28 | `fifelse(coverage_incgrp < coverage_threshold, 0, coverage)` | all | pipster |  | 34 and _targets.R:316 |
| R181 | withhold results | Add all statistics for region-years below 50 percent coverage to the existing withholding list. | filter | R/db_create_censoring_table.R:37 | `dt <- re[coverage < coverage_threshold]` | all | pipster |  | 56–65 and _targets.R:316 |
| R182 | population | Drop population rows without a region after matching by country. | filter | R/db_create_reg_pop_table.R:33 | `dt <- dt[!is.na(region_code_to_use)]` | all | pipaux |  | 20–29 |
| R183 | population | Sum nonmissing population by region, year and population level. | adjustment | R/db_create_reg_pop_table.R:36 | `dt <- dt[, .(pop = sum(pop, na.rm = TRUE)),` | all | pipaux |  | 37–38 |
| R184 | population | Keep only reference years in regional totals. | filter | R/db_create_reg_pop_table.R:41 | `dt <- dt[year %in% pip_years]` | all | pipaux |  | _targets.R:327 |
| R185 | population | Keep only national population contributions for the regional table. | filter | R/db_create_reg_pop_table.R:44 | `dt <- dt[pop_data_level == "national"]` | all | pipaux |  |  |
| R186 | auxiliary outputs | Assign each CPI observation to the integer year below or equal to its survey date. | adjustment | R/db_clean_aux.R:20 | `dt$year <- floor(dt$survey_year)` | all | pipaux |  |  |
| R187 | auxiliary outputs | Keep one CPI observation per country, CPI level and integer year. | filter | R/db_clean_aux.R:23 | `c("country_code", "cpi_data_level", "year")` | all | pipaux |  |  |
| R188 | auxiliary outputs | Keep only PPP entries designated as the default for their year. | filter | R/db_clean_aux.R:27 | `dt <- dt[ppp_default_by_year == TRUE]` | all | pipaux |  |  |
| R189 | auxiliary outputs | Restrict the five published series to configured PIP years. | filter | R/db_clean_aux.R:34 | `dt <- dt[dt$year %in% pip_years, ]` | all | pipaux |  | _targets.R:343–356 |
| R190 | auxiliary outputs | Leave absent country, level and year cells missing in the published series. | default | R/db_clean_aux.R:37 | `dt <- dcast(data =  dt,` | all | pipaux |  | 38–40 |
| R191 | survey output | Divide weights by the number of distinct imputations if there is more than one. | adjustment | R/save_survey_data.R:33 | `if (n_ids > 1) {` | all | pipdata |  | 31–34 |
| R192 | survey output | Recognize only rural and urban area labels, turning other labels into missing values. | adjustment | R/save_survey_data.R:48 | `area := factor(area, levels = c("rural", "urban"))` | all | pipdata |  |  |
| R193 | survey output | Sum weights for each distinct welfare and area pair after dropping the other survey fields. | adjustment | R/save_survey_data.R:51 | `byvars <- names(dt)[names(dt) != "weight"]` | all | pipster |  | 42–43, 54–56 and _targets.R:376 |
| R194 | missing countries | Take missing-country coefficients from the main version of the auxiliary series. | adjustment | _targets.R:48 | `cmd_coeff_branch <- "main"` | all | pipdata |  | 742 and R/cmd_estimate_dist.R:286–306 |
| R195 | missing countries | Use 10,000 points for each missing-country distribution. | adjustment | _targets.R:49 | `cmd_n_quantiles <- 10000L` | all | pipster |  | 772 overrides R/cmd_estimate_dist.R:317 |
| R196 | missing countries | Place each probability halfway through its equal interval. | adjustment | R/cmd_estimate_dist.R:318 | `quantiles <- seq(1, n, 1) / n - 5 / (n * 10)` | all | pipster |  |  |
| R197 | missing countries | Convert each probability to the logarithm of its odds. | adjustment | R/cmd_estimate_dist.R:319 | `log(quantiles / (1 - quantiles))` | all | pipster |  |  |
| R198 | missing countries | Select the coefficient set for the active PPP round. | adjustment | _targets.R:791 | `CF <- cmd_coeff[[paste0("ppp", py)]]` | all | pipdata |  | 793–800 |
| R199 | missing countries | Estimate each country from its own missing-data rows. | filter | R/cmd_estimate_dist.R:46 | `md_cn <- md[country_code == cn]` | all | pipster |  | 42–50 |
| R200 | missing countries | Skip the rest of a country’s processing on error and continue with the next country. | filter | R/cmd_estimate_dist.R:63 | `error = function(e) {` | all | pipster |  | 64–77 |
| R201 | missing countries | Divide the reported population equally across all probability points. | adjustment | R/cmd_estimate_dist.R:183 | `weight <- md$reporting_pop[i] / length(qs)` | all | pipster |  |  |
| R202 | missing countries | Require one coefficient row for the country and year, skipping absent matches and raising an error on duplicates. | filter | R/cmd_estimate_dist.R:124 | `cf <- CF[code == country_code & year == reporting_year]` | all | pipster |  | 126–136 and 187–190 |
| R203 | missing countries | Use the second coefficient pair when the first intercept is missing. | default | R/cmd_estimate_dist.R:138 | `welfare <- if (is.na(cf$t1_comp1)) {` | all | pipster |  | 139–142 |
| R204 | missing countries | Exponentiate the chosen intercept plus its slope times the log odds to estimate welfare. | adjustment | R/cmd_estimate_dist.R:139 | `exp(cf$t2_comp1 + cf$t2_qf * qs)` | all | pipster |  | 140–141 |
| R205 | missing countries | Raise welfare at or below the PPP minimum to that minimum. | floor | R/cmd_estimate_dist.R:152 | `welfare[welfare <= bc] <- bc` | all | pipster |  | 145–150 |
| R206 | missing countries | Assign missing-country distributions to the national level. | adjustment | R/cmd_estimate_dist.R:197 | `reporting_level = "national"` | all | pipster |  |  |
| R207 | missing countries | Compute missing-country statistics before rescaling the weights to the population table. | adjustment | R/cmd_estimate_dist.R:236 | `dist <- get_dist_stats(dt)` | all | pipster |  | 50–58, 200–205 and 237–242 |
| R208 | missing countries | Total weights by country, year and reporting level. | adjustment | R/cmd_scale_weights.R:43 | `weights_summary <- dt_weights[,` | all | pipster |  | 44–46 |
| R209 | missing countries | Divide the matching population by total weight to obtain a scaling factor. | adjustment | R/cmd_scale_weights.R:53 | `wt_check <- joyn::joyn(` | all | pipster |  | 54–62 |
| R210 | missing countries | Select only factors that differ from one after rounding to five decimal places. | filter | R/cmd_scale_weights.R:66 | `!round(scaling_factor, 5L) == 1,` | all | pipster |  | 65–71 |
| R211 | missing countries | Leave weights unchanged where there is no selected factor. | default | R/cmd_scale_weights.R:85 | `if (!length(sf)) {` | all | pipster |  | 80–86 |
| R212 | missing countries | Multiply each weight by the first matching unrounded scaling factor. | adjustment | R/cmd_scale_weights.R:88 | `x[, weight := weight * sf[[1L]]]` | all | pipster |  |  |
| R213 | missing countries | Attach welfare type to missing-country statistics by country and year. | adjustment | _targets.R:809 | `joyn::left_join(` | all | pipdata |  | 810–819 |
| R214 | lineup | Clear survey comparability, comparable period, survey means and medians in the consolidated reference table. | adjustment | R/lineup_utils.R:291 | `df_refy$survey_comparability <- NA` | all | pipdata |  | 292–296 and _targets.R:843 |
| R215 | lineup | Clear an entire remaining field if any country, year, welfare type and level has several distinct nonmissing values for it. | adjustment | R/lineup_utils.R:298 | `nu_counts <- df_refy[,` | all | pipdata |  | 283–289 and 299–310 |
| R216 | lineup | Remove duplicate reference rows after clearing inconsistent fields. | filter | R/lineup_utils.R:312 | `funique()` | all | pipdata |  |  |
| R217 | lineup | Classify interpolation as aligned only when the index is between its survey values and moves in the same direction as welfare. | adjustment | R/lineup_estimate.R:260 | `lineup_approach = fcase(` | all | pipster |  | 261–267 |
| R218 | lineup | For extrapolation or divergent interpolation divide the reference index by the survey index. | adjustment | R/lineup_estimate.R:270 | `c("extrapolation", "interpolation_diverge")` | all | pipster |  | 271 |
| R219 | lineup | For aligned interpolation divide the predicted PPP mean by the survey mean. | adjustment | R/lineup_estimate.R:272 | `= "interpolation_same"                          ,` | all | pipster |  | 273 |
| R220 | lineup | Use a welfare multiplier of one in other cases. | default | R/lineup_estimate.R:274 | `default = 1` | all | pipster |  |  |
| R221 | lineup | Keep distinct country-years through the maximum lineup year. | filter | R/lineup_utils.R:56 | `fsubset(reporting_year <= max(lineup_years))` | all | pipdata |  | 57–64 and _targets.R:857–860 |
| R222 | lineup | Select the current country and reporting year before loading survey records. | filter | R/lineup_estimate.R:48 | `country_code == cntry_code & reporting_year == ref_year` | all | pipdata |  | 80–97 |
| R223 | lineup | Match records by country, survey year, reporting level and welfare type, retaining unmatched reference rows. | adjustment | R/lineup_estimate.R:100 | `df <- joyn::joyn(` | all | pipdata |  | 101–109 |
| R224 | lineup | Scale weights within survey year and reporting level to the reference population times the survey’s distance weight. | adjustment | R/lineup_estimate.R:110 | `fgroup_by(survey_year, reporting_level)` | all | pipster |  | 111–116 |
| R225 | lineup | Multiply PPP welfare by the chosen reference-year factor. | adjustment | R/lineup_estimate.R:117 | `fmutate(welfare = welfare_ppp * mult_factor)` | all | pipster |  |  |
| R226 | lineup | Rescale Argentina’s combined weights to the first national population for the reference year. | exception | R/lineup_estimate.R:39 | `rescale_countries = "ARG"` | ARG | pipster | drop | 120–138 stop if that population row is absent |
| R227 | lineup | Apply the PPP minimum again after adjusting welfare to the reference year. | floor | R/lineup_estimate.R:147 | `df[welfare <= bc, welfare := bc]` | all | pipster |  | 141–146 |
| R228 | lineup | Calculate statistics before replacing the lineup with a fixed number of quantiles. | adjustment | R/lineup_estimate.R:152 | `dist_stats <- get_dist_stats(df = df)` | all | pipster |  | 153–158 and R/lineup_write.R:237–247 |
| R229 | lineup | Find minimum and maximum welfare by reporting level. | adjustment | R/lineup_estimate.R:309 | `min_v <- as.list(fmin(df$welfare, g = df$reporting_level))` | all | pipster |  | 310 |
| R230 | lineup | Calculate mean welfare by reporting level using population weights. | adjustment | R/lineup_estimate.R:311 | `fmean(df$welfare, w = df$weight` | all | pipster |  |  |
| R231 | lineup | Calculate median welfare by reporting level using population weights. | adjustment | R/lineup_estimate.R:312 | `median_v <- as.list(fmedian(` | all | pipster |  | 313–316 |
| R232 | lineup | Calculate inequality separately for each reporting level using its welfare and weights. | adjustment | R/lineup_estimate.R:318 | `gini_v <- sapply(levels, \(x) {` | all | pipster |  | 319–343 also pass the mean for log deviation and the Gini, mean and median for polarization |
| R233 | lineup | Calculate each reporting level’s decile shares separately. | adjustment | R/lineup_estimate.R:346 | `deciles <- lapply(levels, \(x) {` | all | pipster |  | 347–356 |
| R234 | lineup | Represent each reporting level by 20,000 quantiles. | adjustment | R/lineup_write.R:224 | `nobs = 2e4` | all | pipster |  | 246 and R/lineup_estimate.R:218–229 |
| R235 | lineup | Evaluate weighted welfare quantiles at the midpoint of each probability interval. | adjustment | R/lineup_estimate.R:223 | `probs <- seq(1, nobs, 1) / nobs - 5 / (nobs * 10)` | all | pipster |  | 225–228 |
| R236 | lineup | Assign every quantile the level’s total weight divided by the number of points. | adjustment | R/lineup_estimate.R:229 | `weight = xpop / nobs` | all | pipster |  | 227 |
| R237 | cumulative totals | Add one zero-welfare, zero-weight starting row per reporting level and sort by welfare. | adjustment | R/cmd_estimate_dist.R:335 | `funique(qq$reporting_level)` | all | pipster |  | 336–339. Used for missing countries and at R/lineup_write.R:247 |
| R238 | cumulative totals | Accumulate population weights separately within each reporting level. | adjustment | R/cmd_estimate_dist.R:342 | `cw = weight,` | all | pipster |  | 348–353 |
| R239 | cumulative totals | Accumulate weight times welfare within each reporting level. | adjustment | R/cmd_estimate_dist.R:343 | `cwy = weight * welfare,` | all | pipster |  | 348–353 |
| R240 | cumulative totals | Accumulate weight times squared welfare within each reporting level. | adjustment | R/cmd_estimate_dist.R:344 | `cwy2 = weight * welfare * welfare,` | all | pipster |  | 348–353 |
| R241 | cumulative totals | Use at least 0.0000000001 for welfare inside the logarithm only. | floor | R/cmd_estimate_dist.R:345 | `cwylog = log(pmax(welfare, 1e-10)) * weight` | all | pipster |  |  |
| R242 | cumulative totals | Accumulate weight times log welfare within each reporting level. | adjustment | R/cmd_estimate_dist.R:345 | `cwylog = log(pmax(welfare, 1e-10)) * weight` | all | pipster |  | 348–353 |
| R243 | lineup output | Keep distinct combinations of country, reporting year, welfare type and reporting level for the welfare lookup. | filter | _targets.R:898 | `wt_lookup <- df_refy_mult[,` | all | pipdata |  | 899–901 |
| R244 | lineup output | Attach the welfare type to lineup statistics by country, reporting year and reporting level. | adjustment | _targets.R:903 | `joyn::left_join(` | all | pipdata |  | 904–909 |
| R245 | lineup output | Append missing-country statistics to survey-based lineup statistics and fill absent columns with missing values. | adjustment | _targets.R:916 | `rowbind(` | all | pipdata |  | 917–922 |

## Gaps

- The [December 18 check](m3-welfare-floor.md) covers R032–R033 and R036–R037 in two rounds. R034–R035 have examples only. Effects for other rules are UNKNOWN until checked against saved outputs.
- The actual fields copied over the synthetic survey fields at `R/from_gd_2_synth.R:317`–322 are UNKNOWN. This could replace values from the PFW match at lines 279–290. The display changes at `R/db_create_lcu_table.R:98`–103 use another PFW field.
- A function definition does not establish use. For example, the grouped mean helper at `R/db_create_gd_svy_mean_table.R:44` names CHN, IDN and IND but has no active caller in the reviewed files. The live grouped route starts at `_targets.R:160`. The coverage default at `R/db_create_coverage_table.R:28` is replaced by the shorter list at `_targets.R:304`.
- The exact effects of package defaults are UNKNOWN. The growth calculation called at `R/utils.R:371` is part of the old pipeline itself. Its own source lines are in the table.

## Calls to check later

These calls can affect selection, matching or calculation. The references identify uses in the old pipeline. They do not establish the methods inside packages.

| Package | Function | Example call | What to check |
| --- | --- | --- | --- |
| pipfun | `pip_create_globals` | `_common.R:5` | Year ranges |
| pipload | `pip_load_aux` | `_common.R:68` | Auxiliary versions |
| pipload | `pip_find_data` | `_common.R:164` | Survey selection |
| pipload | `pip_load_data` | `R/process_svy_data_to_cache.R:37` | Survey and welfare fields |
| pipload | `pip_load_cache` | `R/lineup_estimate.R:95` | Distribution version |
| wbpip | `md_clean_data` | `R/db_clean_data.R:47` | Microdata and imputed records |
| wbpip | `gd_clean_data` | `R/db_clean_data.R:56` | Grouped records |
| wbpip | `sd_create_synth_vector` | `R/from_gd_2_synth.R:275` | Reconstruction and weights |
| wbpip | `deflate_welfare_mean` | `R/process_svy_data_to_cache.R:195` | Welfare conversion |
| wbpip | `is_same_direction` | `R/refy_mean_inc_group.R:343` | Direction test |
| wbpip | `md_compute_lorenz` | `R/db_compute_lorenz.R:14` | Lorenz shares |
| wbpip | `md_compute_dist_stats` | `R/db_compute_dist_stats.R:126` | Microdata statistics |
| wbpip | `gd_compute_dist_stats` | `R/db_compute_dist_stats.R:140` | Grouped statistics |
| wbpip | `md_compute_gini` | `R/lineup_estimate.R:319` | Gini coefficient |
| wbpip | `md_compute_mld` | `R/lineup_estimate.R:327` | Mean log deviation |
| wbpip | `md_compute_polarization` | `R/lineup_estimate.R:336` | Polarization |
| wbpip | `md_compute_quantiles_share` | `R/lineup_estimate.R:347` | Decile shares |
| joyn | `joyn` | `R/db_create_svy_estimation_table.R:20` | Unmatched rows and shared columns |
| joyn | `left_join` | `_targets.R:809` | Multiple matches |
| data.table | `merge.data.table` | `R/db_create_svy_estimation_table.R:27` | Matching with missing keys |
| data.table | `dcast` | `R/db_clean_aux.R:37` | Duplicate cells in published series |
| data.table | `uniqueN` | `R/save_survey_data.R:32` | Count of imputations |
| collapse | `fmean` | `R/db_create_dsm_table.R:231` | Weights and missing values |
| collapse | `fsum` | `R/db_create_dsm_table.R:239` | Missing populations |
| collapse | `fmedian` | `R/lineup_estimate.R:312` | Weighted median |
| collapse | `fquantile` | `R/lineup_estimate.R:228` | Weighted quantiles |
| collapse | `fmin` | `R/lineup_estimate.R:309` | Minimum with missing values |
| collapse | `fmax` | `R/lineup_estimate.R:310` | Maximum with missing values |
| collapse | `fnunique` | `R/db_compute_dist_stats.R:101` | Imputation count |
| collapse | `funique` | `R/db_create_dsm_table.R:182` | Selection among duplicates |
| collapse | `ftransform` | `R/from_gd_2_synth.R:321` | Shared synthetic fields |
| collapse | `G` | `R/refy_mean_inc_group.R:48` | Growth from consecutive observations |
| collapse | `na_locf` | `R/refy_mean_inc_group.R:43` | Forward fill |
| collapse | `na_focb` | `R/refy_mean_inc_group.R:44` | Backward fill |
| collapse | `seqid` | `R/refy_mean_inc_group.R:169` | Position of each survey date |
| collapse | `groupid` | `R/refy_mean_inc_group.R:129` | Reporting level groups |
| collapse | `fcumsum` | `R/cmd_estimate_dist.R:352` | Running totals |
| stats | `weighted.mean` | `R/adjust_aux_values.R:34` | Population interpolation |
| purrr | `possibly` | `R/adjust_aux_values.R:33` | Missing result on error |
| tidyr | `unnest` | `R/db_create_dist_table.R:76` | Empty sets of quantiles |
| tidyr | `pivot_wider` | `R/db_create_dist_table.R:78` | Repeated quantile keys |
| tidyr | `expand_grid` | `R/refy_mean_inc_group.R:196` | Survey and reference year pairs |
| wbpip | `prod_fg_compute_pip_stats` | `R/db_compute_lineup_headcount.R:126` | Only in unused lineup helpers |
| wbpip | `compute_predicted_mean` | `R/db_compute_predicted_means.R:40` | Only in the unused prediction route |
| wbpip | `compute_spl` | `R/db_compute_spl.R:31` | Only in the unused poverty line helper |
| wbpip | `md_compute_bins` | `R/replicate_households.R:85` | Only in the unused replication helper |
