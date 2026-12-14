# clean_vacancy

Un *quality gate* per gli annunci di lavoro: individua, **prima della consegna**, gli annunci la cui classificazione (`taxonomy_name`) non è coerente con il testo, e misura il risultato con numeri.

## Problema scelto e perché

Vocations raccoglie, estrae, classifica, arricchisce, deduplica e consegna le offerte. Il file `jobs.jsonl` (50.000 annunci) è l'**uscita** di questi passaggi, e la classificazione è il punto più sensibile del prodotto (la categoria guida ricerca, filtri e analisi).

Perché la classificazione:
1. È un errore **semantico**: le regole formali non lo vedono, serve un modello.
2. È **misurabile**: si rivede a mano un campione degli annunci segnalati e si calcola la precisione con intervallo di confidenza.
3. Rispetta il principio "correggere solo con evidenza": il modello **segnala**, una persona decide.

## Cosa fa il notebook

Un solo notebook, `clean_vacancy.ipynb`, in cui si usano soprattutto funzioni built-in di pandas (`head`, `info`, `describe`, `nunique`, `value_counts`, `groupby`).

| Sezione | Contenuto |
|---|---|
| 1-2 | Setup, parametri, lettura con `pd.read_json(lines=True)`, impronta SHA-256 dell'originale |
| 3 | EDA di base e **linea di base** con quattro indicatori: Completeness, Uniqueness, Validity (Accuracy dal modello) |
| 4 | Scelta del problema: coda lunga della tassonomia e titoli identici con etichette diverse |
| 5-6 | Preparazione e modello: TF-IDF + regressione logistica, validazione a gruppi senza trapelare informazioni |
| 7 | Segnalazione: predizione diversa dall'etichetta con confidenza ≥ soglia |
| 8 | **Valutazione**: revisione manuale di un campione, precisione con intervallo di confidenza |
| 9 | Esportazione (`flag_classificazione.csv`) e verifica dell'originale invariato |
| 10 | Miglioramento continuo: integrazione, monitoraggio, feedback, versionamento, rollback |
| 11 | Riepilogo automatico, limiti, prossimi passi |

## Stack e motivazioni

| Scelta | Motivo |
|---|---|
| Kaggle Notebooks | PC locale limitato; calcolo cloud gratuito. Funziona anche in locale. |
| Python + pandas | Strumenti gratuiti; 50.000 record stanno in memoria; funzioni built-in facili da spiegare. |
| TF-IDF + regressione logistica (`SGDClassifier`, `log_loss`) | Su CPU, spiegabile, dà probabilità usate come confidenza. Con centinaia di classi è circa 5 volte più veloce della versione esatta. |
| `StratifiedGroupKFold` | Ogni annuncio è previsto da un modello che non ha visto le sue copie (stesso titolo e azienda). |
| Nessuna GPU, nessun LLM | Non servono a questo volume; si valutano solo se la precisione risulta insufficiente. |

## Esecuzione

**Kaggle:** creare un Dataset privato con `jobs.jsonl`, aprire un notebook, **Add Input** → il Dataset, **Run All**. Tempo stimato: pochi minuti.

**In locale:**
```bash
pip install -r requirements.txt
export CV_DATI=./data CV_OUTPUT=./output   # cartella con jobs.jsonl e cartella dei risultati
jupyter nbconvert --to notebook --execute clean_vacancy.ipynb
```
La revisione manuale (sezione 8) richiede di inserire una cifra per annuncio nella variabile `REVISIONE` e rieseguire.

## Risultati

*(Da compilare con l'output della cella di riepilogo della sezione 11, dopo la revisione manuale.)*

| Indicatore | Valore |
|---|---|
| Completeness (7 campi core) | [ ] |
| Uniqueness (duplicati esatti) | [ ] |
| Validity (senza errori formali) | [ ] |
| Classi totali / usate nel modello | [ ] / [ ] |
| Annunci usati nel modello | [ ] su 50.000 |
| Accordo modello-etichetta (fuori campione) vs modello banale | [ ] vs [ ] |
| Annunci segnalati (soglia 0,70) | [ ] |
| **Precisione delle segnalazioni** (errori reali; IC 95%) | [ ] ([ ] - [ ]) |
| Quota di segnalazioni "ambigue" (tassonomia sovrapposta) | [ ] |

## Miglioramento continuo

Progettato, non messo in produzione (dettaglio nella sezione 10 del notebook).

| Aspetto | Come |
|---|---|
| Integrazione | Quality gate dopo classificazione e arricchimento, prima della consegna, per lotto. |
| Monitoraggio | Quattro indicatori e quota di segnalati per lotto, contro una linea di base storica; soglie da calibrare sulla variabilità osservata. |
| Segnalazione e feedback | Coda di revisione ordinata per confidenza; le decisioni dei revisori aggiornano la precisione e il set di valutazione. Le coppie di classi spesso "ambigue" indicano dove correggere la tassonomia. |
| Controllo delle modifiche | Codice, soglie e parametri in Git; correzioni in file separati, mai sul posto. |
| Aggiornamento | Riaddestramento sulle etichette confermate; promozione solo se la precisione su un set fisso non peggiora. |
| Rollback | L'originale non cambia: si ripristina la versione precedente di modello e soglie e si riesegue. |

## Limiti

- Non esiste una verità di riferimento: l'accordo modello-etichetta **non** è accuratezza; la precisione delle segnalazioni è una stima su un campione piccolo, con intervallo ampio.
- La tassonomia è sovrapposta (`sales`, `salesAssistant`, `commercialSalesRepresentative`): parte del disaccordo è ambiguità, non errore.
- Le classi con pochi esempi sono escluse dalla valutazione (la quota è dichiarata nel notebook).
- Il modello impara dalle etichette esistenti: un errore sistematico viene riprodotto e non segnalato.
- I segnaposto `[... removed]` sembrano un mascheramento del campione (ipotesi da confermare).

## Prossimi passi

Estendere la revisione manuale (più annunci, due revisori) · retribuzione: importi nel testo contro i campi, e importi mensili salvati come annuali · quasi-duplicati con TF-IDF e coseno · embeddings solo se la precisione risulta insufficiente.

## Nota sui dati

`jobs.jsonl` **non è nel repository** (vedi `.gitignore`). Tenere il repository privato finché non è confermato che i dati si possono pubblicare.
