# clean_vacancy

Un *quality gate* per gli annunci di lavoro: **prima della consegna** segnala gli annunci la cui classificazione (`taxonomy_name`) non è coerente con il testo. Segnala, non corregge.

Notebook: [`clean_vacancy.ipynb`](clean_vacancy.ipynb) (un solo file, in italiano, con i risultati salvati).

## Problema e perché
Un annuncio con la classe sbagliata finisce nelle ricerche, nei filtri e nelle statistiche di mercato sbagliati, e nessuna regola formale lo vede: serve capire il testo. Ho scelto la classificazione perché è un errore **semantico**, **misurabile** con una revisione a campione, e perché il modello segnala e una persona decide.

## Approccio
1. **EDA e linea di base** con funzioni built-in di pandas: Completeness, Uniqueness, Validity.
2. **Modello:** TF-IDF (titolo e testo) + regressione logistica (`SGDClassifier`), con previsioni **fuori campione** a 5 fold raggruppati per titolo e azienda, così un annuncio non è mai valutato da un modello che ne ha visto una copia.
3. **Segnalazione:** predizione diversa dall'etichetta con confidenza ≥ 0,70.
4. **Valutazione:** revisione manuale di 30 segnalati (precisione con intervallo di Wilson) e confronto con SVM e MLP.

## Come eseguirlo
- **Kaggle:** creo un Dataset privato con `jobs.jsonl`, apro il notebook, **Add Input** → il Dataset, **Run All** (alcuni minuti, su CPU).
- **In locale:** `pip install -r requirements.txt`, poi `CV_DATI=./data CV_OUTPUT=./output jupyter nbconvert --to notebook --execute clean_vacancy.ipynb`.
- Ogni sezione salva un `.parquet` in `checkpoint/` e si può ripartire da qualsiasi sezione (tabella nella sezione 1 del notebook).
- La sezione 0 (giudice LLM) è opzionale: richiede GPU e Internet, altrimenti il notebook continua senza.

## Risultati (50.000 annunci)
| | |
|---|---|
| Linea di base | Completeness 82,2% · Uniqueness 99,76% · Validity 99,69% |
| Modello | 224 classi su 1.417 (≥ 30 esempi), 43.398 annunci usati; accordo con l'etichetta 72,4% (modello banale 6,0%), F1 macro 0,684 |
| Segnalati | **612** (1,41%) con confidenza ≥ 0,70 |
| Revisione di 30 segnalati | **1 errore reale, 26 ambigui, 3 falsi allarmi** |
| Precisione (IC 95%) | errori reali 3,3% (0,6%-16,7%); reali o ambigui 90% (74%-97%) |
| Stima degli errori reali nei 612 | circa 20 (da 4 a 102) |
| Confronto modelli (accordo / F1 macro) | regressione logistica 0,733 / 0,683 · SVM 0,726 / 0,695 · MLP 0,727 / 0,672 (884 s) |

**Conclusione:** il problema principale non sono gli annunci sbagliati ma una **tassonomia con livelli di dettaglio misti** (aree generiche come `sales` accanto a ruoli specifici come `salesAssistant`). Nessun modello migliora in modo chiaro: tengo la regressione logistica (più veloce, con probabilità). Alzare la soglia non migliora la precisione; la frequenza della coppia di classi sì (4 casi non ambigui con coppia rara, contro mediana 35,5 degli ambigui).

## Limiti
- Nessuna verità di riferimento: l'accordo con l'etichetta **non** è accuratezza e la precisione è una stima su **30 casi**, con intervallo ampio.
- La revisione ha un solo revisore ed è stata assistita da un modello linguistico; i casi non ambigui sono solo 4, quindi le diagnosi sono indizi.
- 1.193 classi con meno di 30 esempi sono escluse (13,2% degli annunci non valutati).
- Non misuro gli errori che il modello non segnala, né quelli sistematici che riproduce.
- Un giudice LLM locale (Qwen2.5-3B) è stato provato e scartato (kappa 0,03 e 0,04 con la revisione).

## Miglioramento continuo
Integrazione dopo classificazione e arricchimento, prima della consegna, per lotto · monitoraggio di indicatori di qualità e quota di segnalati per lotto · coda di revisione ordinata per confidenza, con le decisioni dei revisori che alimentano il set di valutazione · codice, soglie e parametri in Git, correzioni in file separati · promozione di un nuovo modello solo se la precisione su un set fisso non peggiora · rollback ripristinando modello e soglie precedenti (l'originale non cambia). Dettaglio nella sezione 10 del notebook.

## Prossimi passi
1. Coda a due livelli: coppia di classi **frequente** → rivedere la tassonomia, **rara** → rivedere l'annuncio.
2. Unire o gerarchizzare le coppie più frequenti (`sales`, `salesAssistant`, `commercialSalesRepresentative`).
3. Revisione di almeno 100 annunci con due revisori, per misurare davvero l'effetto.
4. Embeddings multilingue (italiano, spagnolo, inglese) o classificazione gerarchica; XGBoost solo come secondo livello su metadati e probabilità.

## Dati
`jobs.jsonl` **non è nel repository**. Le uscite del notebook contengono estratti di annunci: tengo il repository privato finché non è confermato che si possono pubblicare.