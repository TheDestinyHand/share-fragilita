/* ========================================================================== */
/* 08_modelli_ppo_per_area.sas  (ex prop_parzi.sas)                           */
/* Capitolo 4: modello a odds non proporzionali con interazioni, separato     */
/* per macroarea. OR > 1 = esito piu' favorevole.                            */
/* Serve a verificare le interazioni nel modello non proporzionale: nella     */
/* relazione (par. 4.2) non sono risultate significative, quindi le tabelle   */
/* 22-25 vengono dal modello a soli effetti principali (06, parte b).         */
/* Rispetto a 07 contiene in piu' l'interazione fumatore*istruzione_cat.      */
/* CORREZIONE: tolto (DESCENDING), che invertiva il verso.                    */
/* ========================================================================== */

%macro modello_ppo_area(area);
    %local effetti;
    %let effetti = bmi_cat fumatore stato_civile istruzione_cat sesso age_class
                   bmi_cat*sesso
                   fumatore*age_class
                   stato_civile*age_class
                   fumatore*istruzione_cat;

    title "Modello a odds non proporzionali con interazioni: &area";
    proc logistic data=mylib.share_fi_transitions order=formatted;
        format transizione_fi TransizioneOrd.;
        where put(macroarea, macro_fmt.) = "&area";

        class bmi_cat        (ref='Normale')
              fumatore       (ref='No')
              stato_civile   (ref='Coniugato o in coppia')
              istruzione_cat (ref='Alta')
              sesso          (ref='Donna')
              age_class      (ref='50-59')
              / param=ref;

        model transizione_fi = &effetti
              / unequalslopes=(&effetti);

        oddsratio bmi_cat      / at(sesso=ALL);
        oddsratio fumatore     / at(age_class=ALL);
        oddsratio fumatore     / at(istruzione_cat=ALL);
        oddsratio stato_civile / at(age_class=ALL);
        oddsratio istruzione_cat;
        oddsratio sesso;
        oddsratio age_class;
    run;
    title;

%mend modello_ppo_area;

%per_ogni_area(modello_ppo_area);
