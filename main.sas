/* ========================================================================== */
/* main.sas                                                                   */
/* Esegue l'intera pipeline di analisi, nell'ordine.                          */
/*                                                                            */
/* L'unica riga da modificare e' PROJ_DIR: la cartella in cui si trova        */
/* questo file (su SAS OnDemand, ad es. /home/<utente>/share-fragilita).      */
/* ========================================================================== */

%let PROJ_DIR = /home/<utente>/share-fragilita;

%include "&PROJ_DIR/sas/00_setup.sas";
%include "&PROJ_DIR/sas/01_formati.sas";
%include "&PROJ_DIR/sas/02_pulizia_dataset.sas";
%include "&PROJ_DIR/sas/03_descrittive.sas";
%include "&PROJ_DIR/sas/04_modelli_globali.sas";
%include "&PROJ_DIR/sas/05_analisi_per_esposizione.sas";
%include "&PROJ_DIR/sas/06_test_proporzionalita.sas";
%include "&PROJ_DIR/sas/07_modelli_po_per_area.sas";
%include "&PROJ_DIR/sas/08_modelli_ppo_per_area.sas";
