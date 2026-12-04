# Transizioni di fragilità negli over 50 in Europa (easySHARE)

Analisi in SAS delle transizioni dello stato di fragilità tra due wave consecutive dell'indagine SHARE, con modelli logistici ordinali per le quattro macroaree europee.

## Domanda e metodo

1. **Frailty Index (FI)** per ogni individuo e wave, come rapporto tra deficit presenti e deficit valutabili: malattie croniche, ADL, IADL, salute percepita, sintomi depressivi (EURO-D), attività fisica, forza della presa.
2. **Categorie**: robusto (FI < 0,25), pre-fragile (0,25–0,35), fragile (≥ 0,35).
3. **Transizione**: per ciascun individuo si prende l'ultima coppia di wave consecutive e si classifica il cambiamento in *migliorata*, *stabile* o *peggiorata*.
4. **Covariate**: sesso, classe d'età, BMI, fumo, stato civile, istruzione (ISCED), macroarea (Nord, Sud, Ovest, Est).
5. **Modelli**: logistica ordinale cumulativa, prima a odds proporzionali e poi a odds non proporzionali, sul campione intero e separatamente per macroarea. Tutti i modelli sono orientati verso gli esiti **favorevoli**: un OR > 1 indica una maggiore propensione a migliorare o a non peggiorare. Nei modelli non proporzionali la soglia 1 è *Migliorata vs Stabile + Peggiorata* e la soglia 2 è *Migliorata + Stabile vs Peggiorata*.

La relazione completa è *Determinanti della transizione di fragilità in Europa: un confronto tra macroaree* (Università di Padova, a.a. 2024/2025).

## Corrispondenza con la relazione

| Script | Relazione |
|---|---|
| `02_pulizia_dataset.sas` | cap. 2; campione finale (84.792 individui) |
| `03_descrittive.sas` | tabelle 1 e 2 |
| `04_modelli_globali.sas` | tabelle 3 e 4 |
| `05_analisi_per_esposizione.sas` | par. 3.1, tabelle 5–16 e test di interazione |
| `06_test_proporzionalita.sas` | par. 4.2, tabelle 21–25 |
| `07_modelli_po_per_area.sas` | par. 4.1, tabelle 17–20 e appendice 1.1 |
| `08_modelli_ppo_per_area.sas` | par. 4.2, verifica delle interazioni (non significative) |

## Struttura

```
main.sas                               esegue tutto, nell'ordine
sas/
  00_setup.sas                         percorsi, libreria, opzioni comuni
  01_formati.sas                       tutti i formati (catalogo permanente)
  02_pulizia_dataset.sas               import, Frailty Index, transizioni
  03_descrittive.sas                   cap. 3: frequenze e chi-quadrato
  04_modelli_globali.sas               cap. 3: modelli su tutto il campione
  05_analisi_per_esposizione.sas       cap. 3: OR grezzi, aggiustati, stratificati, interazioni
  06_test_proporzionalita.sas          cap. 4: verifica odds proporzionali per area
  07_modelli_po_per_area.sas           cap. 4: odds proporzionali con interazioni, per area
  08_modelli_ppo_per_area.sas          cap. 4: odds non proporzionali con interazioni, per area
dati/                                  dati SHARE (non versionati)
output/                                risultati (non versionati)
archivio/                              prima versione dell'analisi, non più usata
```

## Come eseguirlo

1. Scaricare **easySHARE release 9.0.0** in formato Stata dal [SHARE Research Data Center](https://share-eric.eu/data/data-access) e copiarlo in `dati/easySHARE_rel9-0-0.dta`.
2. Caricare la cartella del progetto su SAS (ad esempio SAS OnDemand for Academics).
3. In `main.sas` impostare `PROJ_DIR` sul percorso della cartella ed eseguire `main.sas`.

In `sas/00_setup.sas` la macrovariabile `CORREGGI_BMI` vale `0` e riproduce esattamente la relazione. Con `1` il BMI non viene troncato a intero e i BMI mancanti non vengono classificati come *Sottopeso*: il campione e le stime cambiano leggermente.

Per rilanciare un solo script, eseguire prima `00_setup.sas` e `01_formati.sas` (oppure `main.sas` una volta): i formati restano salvati nella libreria `mylib`.

## Dati

I microdati SHARE non possono essere ridistribuiti: questo repository contiene solo il codice. Chi usa i dati deve registrarsi presso SHARE-ERIC e citarli secondo le [indicazioni ufficiali](https://share-eric.eu/data/data-access).
