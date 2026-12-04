/* ========================================================================== */
/* 02_pulizia_dataset.sas  (ex clean_dataset.sas)                             */
/* Importa easySHARE, calcola il Frailty Index per ogni wave, seleziona       */
/* l'ultima coppia di wave consecutive per individuo e costruisce la          */
/* transizione di fragilita' con le covariate.                                */
/*                                                                            */
/* Output: MYLIB.SHARE_FI_ALL_WAVES, MYLIB.SHARE_DATASET_FI_LONG,             */
/*         MYLIB.SHARE_FI_TRANSITIONS (dataset di analisi).                   */
/* ========================================================================== */

proc import datafile="&RAW_FILE"
    out=work.share_raw
    dbms=stata
    replace;
run;

data work.share_subset;
    set work.share_raw;
    keep mergeid wave country_mod female age chronic_mod adl iadl
         sphus eurod br015_ maxgrip bmi
         smoking ever_smoked
         mar_stat isced1997_r;
run;

/* Rimuove i formati Stata importati */
proc datasets library=work nolist;
    modify share_subset;
    format _numeric_;
quit;

/* Pulizia: i codici negativi di easySHARE (mancanti) diventano missing;      */
/* le variabili discrete vengono troncate a intero. AGE resta invariata       */
/* (le eta' negative escono comunque col filtro >= 50).                       */
/*                                                                            */
/* NOTA BMI: nell'originale l'esclusione di BMI e MAXGRIP dal troncamento     */
/* confrontava i nomi in maiuscolo con quelli importati in minuscolo, quindi  */
/* non scattava: il BMI veniva troncato (18.7 -> 18, cioe' Sottopeso).         */
/* Per MAXGRIP e' ininfluente (soglie intere). Con CORREGGI_BMI=0 (default,  */
/* per riprodurre la relazione) il comportamento                              */
/* resta quello originale, con CORREGGI_BMI=1 il BMI non viene troncato.      */
%if &CORREGGI_BMI = 1 %then %do; %let NON_TRONCARE = 'BMI' 'MAXGRIP'; %end;
%else %do; %let NON_TRONCARE = ''; %end;

data work.share_cleaned;
    set work.share_subset;
    array nums {*} _numeric_;
    do i = 1 to dim(nums);
        if upcase(vname(nums[i])) ne 'AGE' then do;
            if upcase(vname(nums[i])) not in (&NON_TRONCARE)
                then nums[i] = int(nums[i]);
            if nums[i] < 0 then nums[i] = .;
        end;
    end;
    drop i;
run;

/* Frailty Index = deficit presenti / deficit valutabili */
data mylib.share_fi_all_waves;
    set work.share_cleaned;
    deficit_count = 0;
    valid_vars_count = 0;

    if not missing(chronic_mod) then do; deficit_count + chronic_mod; valid_vars_count + 12; end;
    if not missing(adl)         then do; deficit_count + adl;         valid_vars_count + 6;  end;
    if not missing(iadl)        then do; deficit_count + iadl;        valid_vars_count + 5;  end;
    if not missing(sphus)  then do; valid_vars_count + 1; if sphus > 3  then deficit_count + 1; end;
    if not missing(eurod)  then do; valid_vars_count + 1; if eurod >= 4 then deficit_count + 1; end;
    if not missing(br015_) then do; valid_vars_count + 1; if br015_ = 4 then deficit_count + 1; end;
    if not missing(maxgrip) then do;
        valid_vars_count + 1;
        if (female = 1 and maxgrip < 16) or (female = 0 and maxgrip < 27)
            then deficit_count + 1;
    end;

    if valid_vars_count > 0 then frailty_index = deficit_count / valid_vars_count;
    else frailty_index = .;

    if missing(frailty_index)     then fi_category = .;
    else if frailty_index < 0.25  then fi_category = 1;   /* Robusto     */
    else if frailty_index < 0.35  then fi_category = 2;   /* Pre-fragile */
    else                               fi_category = 3;   /* Fragile     */

    format fi_category fi_cat_fmt.;
    keep mergeid wave country_mod female age frailty_index fi_category bmi
         smoking ever_smoked mar_stat isced1997_r chronic_mod;
run;

proc sort data=mylib.share_fi_all_waves out=work.share_fi_sorted;
    by mergeid wave;
run;

/* -------------------------------------------------------------------------- */
/* Ultima coppia di wave consecutive per ciascun individuo                    */
/* -------------------------------------------------------------------------- */
data work.waves_to_keep (keep=mergeid last_w1 last_w2);
    set work.share_fi_sorted;
    by mergeid wave;
    retain last_w1 last_w2;
    prev_wave = lag(wave);
    if first.mergeid then do;
        last_w1 = .; last_w2 = .; prev_wave = .;
    end;
    if wave = prev_wave + 1 then do;
        last_w1 = prev_wave;
        last_w2 = wave;
    end;
    if last.mergeid and not missing(last_w2) then output;
run;

data mylib.share_dataset_fi_long;
    if _n_ = 1 then do;
        if 0 then set work.waves_to_keep;
        declare hash h(dataset:'work.waves_to_keep');
        h.definekey('mergeid');
        h.definedata('last_w1', 'last_w2');
        h.definedone();
    end;
    set work.share_fi_sorted;
    if h.find() = 0 and wave in (last_w1, last_w2) then output;
    drop last_w1 last_w2;
run;

/* -------------------------------------------------------------------------- */
/* Transizione e covariate (una riga per individuo)                           */
/* Le covariate sono prese dalla seconda wave; se mancanti, dalla prima.      */
/* -------------------------------------------------------------------------- */
data mylib.share_fi_transitions;
    set mylib.share_dataset_fi_long;
    by mergeid;

    retain fi_cat_w1 country_w1 female_w1 age_w1 bmi_w1
           smoking_w1 ever_smoked_w1 mar_stat_w1 isced1997_r_w1;

    if first.mergeid then do;
        fi_cat_w1      = fi_category;
        country_w1     = country_mod;
        female_w1      = female;
        age_w1         = age;
        bmi_w1         = bmi;
        smoking_w1     = smoking;
        ever_smoked_w1 = ever_smoked;
        mar_stat_w1    = mar_stat;
        isced1997_r_w1 = isced1997_r;
    end;

    if last.mergeid then do;
        final_country     = coalesce(country_mod, country_w1);
        final_female      = coalesce(female,      female_w1);
        final_age         = coalesce(age,         age_w1);
        final_bmi         = coalesce(bmi,         bmi_w1);
        final_smoking     = coalesce(smoking,     smoking_w1);
        final_ever_smoked = coalesce(ever_smoked, ever_smoked_w1);
        final_mar_stat    = coalesce(mar_stat,    mar_stat_w1);
        final_isced       = coalesce(isced1997_r, isced1997_r_w1);
        fi_cat_w2 = fi_category;

        if final_age >= 50 then do;

            sesso = final_female;                                  /* 0/1 */

            if      final_age < 60 then age_class = 1;
            else if final_age < 70 then age_class = 2;
            else if final_age < 80 then age_class = 3;
            else                        age_class = 4;

            /* NOTA BMI: nell'originale (e nella relazione) un BMI mancante   */
            /* finisce in 'Sottopeso', perche' in SAS il missing e' minore di */
            /* qualsiasi numero. Con CORREGGI_BMI=1 il caso viene escluso.    */
            if &CORREGGI_BMI = 1 and missing(final_bmi) then bmi_cat = .;
            else if final_bmi < 18.5  then bmi_cat = 1;            /* Sottopeso */
            else if final_bmi < 25    then bmi_cat = 2;            /* Normale */
            else                           bmi_cat = 3;            /* Sovrappeso/Obeso */

            if      final_isced in (0, 1, 2) then istruzione_cat = 1;   /* Bassa */
            else if final_isced in (3, 4)    then istruzione_cat = 2;   /* Media */
            else if final_isced in (5, 6)    then istruzione_cat = 3;   /* Alta  */

            if      final_mar_stat in (1, 2)    then stato_civile = 1;  /* Coniugato/coppia */
            else if final_mar_stat in (3, 5, 6) then stato_civile = 2;  /* Separato/div/ved */
            else if final_mar_stat in (0, 4)    then stato_civile = 3;  /* Mai sposato/altro */

            if final_smoking = 1                                  then fumatore = 1; /* Si */
            else if final_ever_smoked = 1 and final_smoking = 5   then fumatore = 2; /* Ex */
            else if final_ever_smoked = 5 and final_smoking = 5   then fumatore = 3; /* No */
            else fumatore = .;

            macroarea = final_country;

            if missing(fi_cat_w1) or missing(fi_cat_w2) then transizione_fi = .;
            else if fi_cat_w1 = fi_cat_w2 then transizione_fi =  0;    /* Stabile    */
            else if fi_cat_w1 > fi_cat_w2 then transizione_fi = -1;    /* Migliorata */
            else                               transizione_fi =  1;    /* Peggiorata */

            /* Solo casi completi e paesi delle quattro macroaree */
            if put(macroarea, macro_fmt.) ne 'Altro'
               and cmiss(mergeid, transizione_fi, fi_cat_w1, fi_cat_w2,
                         sesso, age_class, bmi_cat, istruzione_cat,
                         stato_civile, fumatore, macroarea) = 0
               then output;
        end;
    end;

    format fi_cat_w1 fi_cat_w2 fi_cat_fmt.
           sesso          sesso_fmt.
           age_class      age_cls_fmt.
           bmi_cat        bmi_cat_fmt.
           istruzione_cat istru_fmt.
           stato_civile   civ_fmt.
           fumatore       fumo_fmt.
           macroarea      macro_fmt.
           transizione_fi TransizioneOrd.;

    keep mergeid transizione_fi
         sesso age_class bmi_cat istruzione_cat
         stato_civile fumatore macroarea;
run;

title "Frequenza delle transizioni di fragilità";
proc freq data=mylib.share_fi_transitions;
    tables transizione_fi / missing;
run;

title "Distribuzione delle variabili demografiche";
proc freq data=mylib.share_fi_transitions;
    tables sesso age_class bmi_cat istruzione_cat
           stato_civile fumatore macroarea / missing;
run;
title;

proc datasets library=work nolist;
    delete share_raw share_subset share_cleaned share_fi_sorted waves_to_keep;
quit;
