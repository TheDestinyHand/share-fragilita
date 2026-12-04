/* ========================================================================== */
/* 06_test_proporzionalita.sas  (ex controllo_prop.sas + cap4.1.sas)          */
/* Capitolo 4: verifica dell'assunzione di odds proporzionali in ogni         */
/* macroarea, sul modello senza interazioni.                                  */
/*   a) modello a odds proporzionali: PROC LOGISTIC stampa lo score test      */
/*      dell'assunzione ("Score Test for the Proportional Odds Assumption")   */
/*   b) modello con UNEQUALSLOPES: pendenze diverse per ogni cumulata.        */
/*      E' il modello finale del par. 4.2 (tabelle 21-25): solo effetti       */
/*      principali, perche' le interazioni non sono risultate significative   */
/*      (verifica in 08).                                                     */
/*                                                                            */
/* CORREZIONI rispetto agli originali:                                        */
/* - controllo_prop.sas non fissava l'ordine della risposta: con il formato   */
/*   salvato le categorie finivano in ordine alfabetico (Migliorata,          */
/*   Peggiorata, Stabile), quindi il modello non era ordinale nel senso       */
/*   voluto. Ora ORDER=FORMATTED come negli altri script.                     */
/* - cap4.1.sas non poteva girare: formato carattere su variabile numerica,   */
/*   WHERE sul testo della macroarea (che e' numerica), REF='1' su una        */
/*   variabile formattata, opzione /PL non valida. Le categorie di            */
/*   riferimento sono state allineate a quelle di tutti gli altri modelli.    */
/* ========================================================================== */

%macro test_po_area(area);
    %local covariate;
    %let covariate = bmi_cat fumatore stato_civile istruzione_cat sesso age_class;

    title "Test dell'assunzione di odds proporzionali: &area";

    title2 "a) Modello a odds proporzionali (vedi score test)";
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
        model transizione_fi = &covariate;
    run;

    title2 "b) Modello con pendenze disuguali (UNEQUALSLOPES)";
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
        model transizione_fi = &covariate / unequalslopes;
    run;
    title;
%mend test_po_area;

%per_ogni_area(test_po_area);
