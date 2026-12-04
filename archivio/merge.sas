libname data "/home/u64182823/SMEP a.a. 2024-2025/progetto2";

* Ordino i dataset per la chiave di merge;
proc sort data=data.share_analisi_finale; by mergeid; run;
proc sort data=data.dataset_analisi_finale; by mergeid; run;

data data.share_finale;
  merge data.share_analisi_finale(in=a rename=(frailty_index=chronic_a))
        data.dataset_analisi_finale(in=b   rename=(frailty_index=chronic_b));
  by mergeid;
  if a and b;

  /* Calcolo della differenza */
  chronic_diff = chronic_b - chronic_a;

  /* Ricodifica della variazione */
  length variazione_salute $25;
  if chronic_diff < 0 then variazione_salute = "Salute migliorata";
  else if chronic_diff = 0 then variazione_salute = "Salute inalterata";
  else if chronic_diff > 0 then variazione_salute = "Salute peggiorata";

run;


data data.share_finale;
    set data.share_finale;
  keep mergeid female age_class bmi_cat variazione_salute
       fumatore stato_civile
        istruzione_cat macroarea;
run;