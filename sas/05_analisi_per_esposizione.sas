/* ========================================================================== */
/* 05_analisi_per_esposizione.sas  (ex cap3_2.sas)                            */
/* Capitolo 3: per ciascuna esposizione (BMI, fumo, stato civile)             */
/*   .1 OR grezzo                                                             */
/*   .2 OR aggiustato per sesso / eta' / macroarea / istruzione               */
/*   .3 OR stratificato per sesso / eta' / macroarea / istruzione             */
/*   .4 test di interazione con sesso / eta' / macroarea / istruzione         */
/* Stessi 39 modelli della versione originale, scritti con macro invece che   */
/* ripetuti a mano.                                                           */
/* ========================================================================== */

/* Relazione: par. 3.1, tabelle 5-16 e p-value delle interazioni.            */
/* CORREZIONE: l'originale combinava '1. Migliorata' con (DESCENDING), che    */
/* inverte il verso rispetto alla relazione (OR 1/x). Ora OR > 1 = esito      */
/* piu' favorevole, come nelle tabelle.                                       */
%macro ordinale(data=mylib.share_fi_transitions, class=, model=, by=);
    proc logistic data=&data order=formatted;
        format transizione_fi TransizioneOrd.;
        class &class / param=ref;
        model transizione_fi = &model;
        %if %length(&by) %then %do; by &by; %end;
    run;
%mend ordinale;

/* Applica una macro alle quattro variabili di aggiustamento/stratificazione:  */
/* (lettera, variabile, categoria di riferimento, etichetta)                  */
%macro per_ogni_terza(azione);
    %&azione(a, sesso,          Donna,                 Sesso);
    %&azione(b, age_class,      50-59,                 Età);
    %&azione(c, macroarea,      Europa settentrionale, Macroarea);
    %&azione(d, istruzione_cat, Alta,                  Istruzione);
%mend per_ogni_terza;

/* .2 OR aggiustato */
%macro aggiustato(lett, terza, tref, tlab);
    title2 "&NUM..2&lett.. &NOME: OR aggiustato per &tlab (Ordinale)";
    %ordinale(class=&ESPO (ref="&EREF") &terza (ref="&tref"), model=&ESPO &terza);
%mend aggiustato;

/* .3 OR stratificato.                                                        */
/* CORREZIONE: lo strato e' ordinato sull'etichetta formattata. Prima si      */
/* ordinava sul codice numerico: per la macroarea i codici paese di una stessa */
/* area non sono contigui, quindi i BY group non corrispondevano alle aree.    */
%macro stratificato(lett, terza, tref, tlab);
    data work._strati;
        set mylib.share_fi_transitions;
        length strato $40;
        strato = vvalue(&terza);
        label strato = "&tlab";
    run;
    proc sort data=work._strati; by strato; run;

    title2 "&NUM..3&lett.. &NOME: OR stratificato per &tlab (Ordinale)";
    %ordinale(data=work._strati, class=&ESPO (ref="&EREF"), model=&ESPO, by=strato);
%mend stratificato;

/* .4 test di interazione */
%macro interazione(lett, terza, tref, tlab);
    title2 "&NUM..4&lett.. &NOME: test di interazione (&NOME*&tlab)";
    %ordinale(class=&ESPO (ref="&EREF") &terza (ref="&tref"), model=&ESPO|&terza);
%mend interazione;

%macro analisi_esposizione(num, espo, eref, nome);
    /* NUM, ESPO, EREF e NOME sono visibili anche nelle macro chiamate qui dentro */
    title "&NUM.. Analisi %upcase(&NOME) (Ordinale)";

    title2 "&NUM..1. &NOME: OR grezzo (Ordinale)";
    %ordinale(class=&ESPO (ref="&EREF"), model=&ESPO);

    %per_ogni_terza(aggiustato);
    %per_ogni_terza(stratificato);
    %per_ogni_terza(interazione);

    title;
%mend analisi_esposizione;

%analisi_esposizione(1, bmi_cat,      Normale,               BMI);
%analisi_esposizione(2, fumatore,     No,                    Fumatore);
%analisi_esposizione(3, stato_civile, Coniugato o in coppia, Stato civile);

proc datasets library=work nolist;
    delete _strati;
quit;
