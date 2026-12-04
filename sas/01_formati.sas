/* ========================================================================== */
/* 01_formati.sas                                                             */
/* Tutti i formati del progetto, salvati nel catalogo permanente MYLIB.       */
/* Prima erano ricopiati in ogni script: ora sono definiti una volta sola.    */
/* ========================================================================== */

proc format library=mylib;

    /* Categoria del Frailty Index */
    value fi_cat_fmt
        1 = '1. Robusto (<0.25)'
        2 = '2. Pre-fragile (0.25-0.35)'
        3 = '3. Fragile (>=0.35)'
        . = 'Mancante';

    /* Transizione di fragilita' tra due wave consecutive.                    */
    /* Le etichette numerate rendono l'ordine alfabetico uguale a quello       */
    /* ordinale. Con ORDER=FORMATTED (senza DESCENDING) PROC LOGISTIC modella  */
    /* le cumulate verso gli esiti favorevoli, come nella relazione:           */
    /*   soglia 1 = Migliorata vs Stabile+Peggiorata                          */
    /*   soglia 2 = Migliorata+Stabile vs Peggiorata                          */
    /* OR > 1 = maggiore propensione a migliorare / non peggiorare.           */
    value TransizioneOrd
       -1 = '1. Migliorata'
        0 = '2. Stabile'
        1 = '3. Peggiorata'
        . = 'Dati mancanti';

    value macro_fmt
        752, 246, 208, 233, 428, 440           = 'Europa settentrionale'
        250, 56, 442, 276, 40, 756             = 'Europa occidentale'
        203, 348, 616, 703, 100, 642           = 'Europa orientale'
        724, 620, 380, 300, 191, 470, 705, 196 = 'Europa meridionale'
        other = 'Altro';

    value sesso_fmt   0 = 'Uomo' 1 = 'Donna';
    value age_cls_fmt 1 = '50-59' 2 = '60-69' 3 = '70-79' 4 = '80+';
    value bmi_cat_fmt 1 = 'Sottopeso' 2 = 'Normale' 3 = 'Sovrappeso/Obeso';
    value istru_fmt   1 = 'Bassa' 2 = 'Media' 3 = 'Alta';
    value civ_fmt     1 = 'Coniugato o in coppia'
                      2 = 'Separato/divorziato/vedovo'
                      3 = 'Mai sposato o altro';
    value fumo_fmt    1 = 'Si' 2 = 'Ex fumatore' 3 = 'No';
run;
