/* ========================================================================== */
/* 07_modelli_po_per_area.sas  (ex cap4.sas)                                  */
/* Capitolo 4: modello a odds proporzionali con interazioni, separato per     */
/* macroarea. Relazione: par. 4.1, tabelle 17-20 e appendice 1.1.            */
/* OR > 1 = esito piu' favorevole.                                            */
/* CORREZIONE: tolto (DESCENDING), che invertiva il verso rispetto alla       */
/* relazione.                                                                 */
/* ========================================================================== */

%macro modello_po_area(area);

    title "Modello a odds proporzionali con interazioni: &area";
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

        model transizione_fi =
              bmi_cat fumatore stato_civile istruzione_cat sesso age_class
              bmi_cat*sesso
              fumatore*age_class
              stato_civile*age_class;

        oddsratio bmi_cat      / at(sesso=ALL);
        oddsratio fumatore     / at(age_class=ALL);
        oddsratio stato_civile / at(age_class=ALL);
        oddsratio istruzione_cat;
        oddsratio sesso;
        oddsratio age_class;
    run;
    title;

%mend modello_po_area;

%per_ogni_area(modello_po_area);
