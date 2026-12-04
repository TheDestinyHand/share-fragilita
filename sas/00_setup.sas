/* ========================================================================== */
/* 00_setup.sas                                                               */
/* Percorsi, libreria e opzioni comuni a tutti gli script.                    */
/*                                                                            */
/* PROJ_DIR va definita prima di includere questo file (lo fa main.sas).      */
/* Per lanciare un singolo script a mano: eseguire una volta main.sas fino a  */
/* 01_formati.sas, oppure definire PROJ_DIR e includere 00 e 01.              */
/* ========================================================================== */

%if not %symexist(PROJ_DIR) %then %do;
    %put ERROR: Definire la macrovariabile PROJ_DIR (vedi main.sas).;
    %abort cancel;
%end;

/* File easySHARE originale (formato Stata), da scaricare da SHARE-ERIC.      */
/* Non va pubblicato: vedi README.                                            */
%let RAW_FILE = &PROJ_DIR/dati/easySHARE_rel9-0-0.dta;

/* Libreria permanente: dataset prodotti e catalogo dei formati.              */
libname mylib "&PROJ_DIR/dati";

/* I formati vengono cercati prima nel catalogo permanente.                   */
options fmtsearch=(mylib work);

/* Correzione del BMI (vedi 02_pulizia_dataset.sas).                          */
/*   0 = come nella relazione: riproduce esattamente i risultati pubblicati   */
/*   1 = BMI non troncato e BMI mancante escluso (cambia N e le stime)        */
%let CORREGGI_BMI = 0;

/* Aree analizzate (etichette del formato macro_fmt).                         */
%let AREE = Europa settentrionale|Europa meridionale|Europa occidentale|Europa orientale;

/* Esegue una macro per ciascuna area: %per_ogni_area(nome_macro)            */
%macro per_ogni_area(azione);
    %local i;
    %do i = 1 %to %sysfunc(countw(&AREE, |));
        %&azione(%scan(&AREE, &i, |));
    %end;
%mend per_ogni_area;
