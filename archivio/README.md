# Archivio: prima versione dell'analisi

Questi due script appartengono a una versione precedente dell'analisi e **non fanno parte della pipeline attuale**. Sono conservati senza modifiche come riferimento.

- `merge.sas` unisce due dataset (`share_analisi_finale`, `dataset_analisi_finale`) che nessuno degli script attuali produce, e definisce l'esito come variazione del frailty index (`variazione_salute`, variabile carattere).
- `capitolo3_dist.sas` usa la vecchia libreria (`progetto` invece di `progetto2`) e il dataset `share_finale`.

Problemi noti, non corretti perché lo script è superato:

- nel primo `PROC LOGISTIC ... DESCENDING` la risposta carattere viene ordinata alfabeticamente (peggiorata, migliorata, inalterata), quindi il modello non è ordinale nel senso voluto;
- l'opzione `/ PL` non esegue lo score test sulle odds proporzionali (che PROC LOGISTIC stampa già di default).
