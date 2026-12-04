/* ========================================================================== */
/* 03_descrittive.sas  (ex cap3.sas)                                          */
/* Capitolo 3: distribuzione della transizione e tabelle incrociate con       */
/* test chi-quadrato.                                                         */
/* ========================================================================== */

%let COVARIATE = sesso age_class fumatore stato_civile istruzione_cat macroarea bmi_cat;

title "Distribuzione della transizione di fragilità";
proc freq data=mylib.share_fi_transitions;
    tables transizione_fi;
run;

title "Distribuzione delle covariate (colonna 'Totale')";
proc freq data=mylib.share_fi_transitions;
    tables &COVARIATE;
run;

title "Covariate per transizione (colonne 'Salute...' e p-value)";
proc freq data=mylib.share_fi_transitions;
    tables (&COVARIATE) * transizione_fi / nocol nopercent chisq;
run;
title;
