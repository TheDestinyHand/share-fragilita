libname data "/home/u64182823/SMEP a.a. 2024-2025/progetto";

/* === Distribuzione variazione salute === */
proc freq data=data.share_finale;
  tables variazione_salute / nocum nopercent;
  title "Distribuzione della variazione della salute";
run;

/* === Distribuzioni incrociate con altre variabili e test chi-quadrato === */

/* Macro per fare proc freq su più variabili rispetto a variazione_salute */
%macro distribuzioni(varlist);
  %local i var;
  %let i = 1;
  %let var = %scan(&varlist, &i);

  %do %while(&var ne);
    title "Distribuzione di &var in relazione alla variazione della salute";
    proc freq data=data.share_finale;
      tables variazione_salute*&var / chisq norow nocol nopercent;
    run;

    %let i = %eval(&i + 1);
    %let var = %scan(&varlist, &i);
  %end;
%mend;

/* Lista variabili da analizzare per distribuzione rispetto a variazione_salute */
%distribuzioni(
  fumatore 
   
  stato_civile 
   
  istruzione_cat 
   
  macroarea 
  age_class 
  bmi_cat 
  female
);


/*======================================================================
  MODELLO 1: ODDS PROPORZIONALI (LOGIT CUMULATIVO)
======================================================================*/

TITLE "Stime Odds Ratio - Modello a Odds Proporzionali";

PROC LOGISTIC DATA=data.share_finale DESCENDING;

	/* La 'CLASS' statement definisce le variabili categoriali.
	   SAS creerà automaticamente le variabili dummy.
	   'PARAM=REF' imposta la codifica con una categoria di riferimento (l'ultima per default). */
	CLASS fumatore stato_civile istruzione_cat macroarea age_class bmi_cat female / PARAM=REF;

	/* La 'MODEL' statement definisce il modello.
	   'variazione_salute' è la variabile di risposta ordinale.
	   A destra ci sono i predittori (fattori di esposizione).
	   L'opzione 'PL' (Parallel Lines) esegue il "Score Test" per l'assunzione di odds proporzionali. */
	MODEL variazione_salute = fumatore stato_civile istruzione_cat macroarea age_class bmi_cat female / PL;
RUN;

DATA data.share_finale_corretto;
  SET data.share_finale;
  IF variazione_salute = 'Salute peggiorata' THEN variazione_salute_num = 1;
  ELSE IF variazione_salute = 'Salute inalterata' THEN variazione_salute_num = 2;
  ELSE IF variazione_salute = 'Salute migliorata' THEN variazione_salute_num = 3;
RUN;

PROC LOGISTIC DATA=data.share_finale_corretto;
	CLASS fumatore stato_civile istruzione_cat macroarea age_class bmi_cat female / PARAM=REF;
	
    /* Usa la nuova variabile numerica e l'opzione UNEQUALSLOPES */
	MODEL variazione_salute_num = fumatore stato_civile istruzione_cat macroarea age_class bmi_cat female / UNEQUALSLOPES;
RUN;