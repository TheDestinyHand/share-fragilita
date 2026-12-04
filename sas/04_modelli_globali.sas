/* ========================================================================== */
/* 04_modelli_globali.sas  (ex cap3_1.sas)                                    */
/* Capitolo 3: modello logistico ordinale su tutto il campione, con la        */
/* macroarea come covariata.                                                  */
/*   Modello 1: odds proporzionali                                            */
/*   Modello 2: odds non proporzionali (UNEQUALSLOPES)                        */
/*                                                                            */
/* Relazione: tabelle 3 e 4.                                                  */
/* Verso della risposta: OR > 1 = esito piu' favorevole (vedi 01_formati).    */
/* L'originale otteneva lo stesso verso con un formato invertito              */
/* ('1. Peggiorata'...) piu' (DESCENDING): ora tutti gli script usano lo      */
/* stesso formato e nessun DESCENDING.                                        */
/* ========================================================================== */

%macro modello_globale(titolo, opzioni);
    title "&titolo";
    proc logistic data=mylib.share_fi_transitions order=formatted;
        format transizione_fi TransizioneOrd.;
        class sesso          (ref='Donna')
              age_class      (ref='50-59')
              fumatore       (ref='No')
              stato_civile   (ref='Coniugato o in coppia')
              istruzione_cat (ref='Alta')
              macroarea      (ref='Europa settentrionale')
              bmi_cat        (ref='Normale')
              / param=ref;
        model transizione_fi =
              sesso age_class fumatore stato_civile
              istruzione_cat macroarea bmi_cat
              &opzioni;
    run;
    title;
%mend modello_globale;

%modello_globale(Modello 1: logistica ordinale a odds proporzionali, );
%modello_globale(Modello 2: logistica ordinale a odds non proporzionali, / unequalslopes);
