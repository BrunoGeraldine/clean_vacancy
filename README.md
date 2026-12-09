# clean_vacancy

Miglioramento misurabile e reversibile della qualità dei dati di annunci di lavoro.

## Obiettivo
Individuare i record problematici di `jobs.jsonl` (50.000 annunci) e proporre
correzioni solo quando esiste evidenza sufficiente. Il resto va in revisione manuale.

## Approccio
Soluzione ibrida: regole deterministiche, un modello semplice dove le regole non bastano
e una soglia di confidenza sotto la quale non si corregge.

## Principi
- Il file originale non viene mai modificato; le correzioni sono in un file separato.
- Ogni correzione registra regola, valore precedente, valore nuovo e confidenza.
- Strumenti gratuiti; prima librerie standard e consolidate, poi il resto.
- Ogni scelta tecnica è motivata nel registro delle decisioni.

## Stack
Python su Kaggle Notebooks. Librerie: [pandas o polars], scikit-learn, [rapidfuzz].
GPU non necessaria nella fase iniziale.

## Esecuzione
1. Caricare `jobs.jsonl` come Dataset privato su Kaggle.
2. Aprire il notebook `clean_vacancy` e collegare il Dataset.
3. Eseguire le celle in ordine.

## Risultati
[Da completare: problemi trovati, percentuali, precisione e copertura delle correzioni.]

## Limiti
[Da completare: campione di valutazione, errori residui, incertezza.]

## Miglioramento continuo
[Da completare: punto di integrazione nella pipeline, monitoraggio, segnalazione errori,
feedback, controllo delle modifiche, aggiornamento di regole e modelli, rollback.]

## Prossimi passi
[Da completare]
