# clean_vacancy

Ho costruito un *quality gate* per gli annunci di lavoro: individua, **prima della consegna**, gli annunci la cui classificazione (`taxonomy_name`) non è coerente con il testo, e misura il risultato con numeri.

## Problema scelto e perché

Vocations raccoglie, estrae, classifica, arricchisce, deduplica e consegna le offerte. Il file `jobs.jsonl` (50.000 annunci) è l'**uscita** di questi passaggi, e la classificazione è il punto più sensibile del prodotto: la categoria guida ricerca, filtri e analisi.

Ho scelto la classificazione perché:
1. È un errore **semantico**: le regole formali non lo vedono, serve un modello.
2. È **misurabile**: rivedo a mano un campione degli annunci segnalati e calcolo la precisione con un intervallo di confidenza.
3. Rispetta il principio "correggere solo con evidenza": il modello **segnala**, una persona decide.

### Che problema risolve

Un annuncio con la classe sbagliata finisce nelle ricerche, nei filtri e nelle statistiche di mercato sbagliati, e nessuna regola semplice lo vede. Il progetto:
1. misura la qualità di base del dataset (Completeness 82,2%, Uniqueness 99,76%, Validity 99,69%);
2. trova gli annunci in cui l'etichetta **contraddice il testo** (612 su 43.398, 1,41%), con un modello che non ha mai visto l'annuncio che valuta;
3. dice **di che tipo** è l'incoerenza: in un campione di 30, 1 errore reale, 26 sovrapposizioni della tassonomia e 3 falsi allarmi.

**Conclusione:** il problema principale non sono gli annunci sbagliati ma una **tassonomia con livelli di dettaglio misti** (aree generiche come `sales` accanto a ruoli specifici come `salesAssistant`). **Cosa non faccio:** non correggo le etichette, non misuro gli errori su cui il modello non è sicuro e non ho una verità di riferimento: la precisione è una stima su 30 casi.

## Cosa fa il notebook

Un solo notebook, `clean_vacancy.ipynb`, in cui uso soprattutto funzioni built-in di pandas (`head`, `info`, `describe`, `nunique`, `value_counts`, `groupby`) e nessuna funzione definita con `def` (c'è una sola `lambda` in un'aggregazione).

| Sezione | Contenuto |
|---|---|
| 0 | Caricamento opzionale di un giudice LLM locale (Qwen2.5-3B-Instruct), usato solo in un esperimento della sezione 8 |
| 1-2 | Setup, parametri, tabella dei checkpoint, lettura diretta con `pd.read_json(lines=True)` (salvo `df_lettura_S02.parquet`) |
| 3 | EDA di base e **linea di base** con Completeness, Uniqueness, Validity (l'Accuracy viene dal modello) |
| 4 | Scelta del problema: coda lunga della tassonomia e titoli identici con etichette diverse |
| 5-6 | Preparazione e modello: TF-IDF + regressione logistica, validazione a gruppi senza trapelare informazioni. 6.2 confronto con SVM e MLP; 6.3 sensibilità degli iperparametri |
| 7 | Segnalazione: predizione diversa dall'etichetta con confidenza ≥ soglia; tipo di incoerenza e coppie di classi |
| 8 | **Valutazione**: revisione manuale di un campione, precisione con intervallo di confidenza; esperimento con il giudice LLM; diagnosi |
| 9 | Esportazione del risultato (`flag_classificazione.csv`); l'originale non viene mai modificato |
| 10 | Miglioramento continuo: integrazione, monitoraggio, feedback, versionamento, rollback |
| 11 | Riepilogo automatico, limiti, prossimi passi |

## Stack e motivazioni

| Scelta | Motivo |
|---|---|
| Kaggle Notebooks | Il mio PC è limitato e il calcolo cloud è gratuito. Il notebook funziona anche in locale. |
| Python + pandas | Strumenti gratuiti; 50.000 record stanno in memoria; funzioni built-in facili da spiegare. |
| TF-IDF + regressione logistica (`SGDClassifier`, `log_loss`) | Su CPU, spiegabile, dà le probabilità che uso come confidenza. Con centinaia di classi, nelle mie prove, è circa 5 volte più veloce della versione esatta. |
| `StratifiedGroupKFold` | Ogni annuncio è previsto da un modello che non ha visto le sue copie (stesso titolo e azienda). |
| Un checkpoint `.parquet` per sezione | Ogni sezione salva il proprio risultato in un file compresso (più leggero di CSV e JSON) e la successiva lo rilegge con `pd.read_parquet`: posso ripartire da qualsiasi sezione senza rieseguire tutto. |
| GPU e LLM solo come esperimento | Non servono a questo volume di dati; il giudice LLM è stato provato e scartato (vedi Risultati). |

### Confronto tra modelli (un fold, stessi dati e stessa divisione)

| Modello | Accordo | F1 macro | Tempo | Probabilità | Segnalati (conf ≥ 0,70) |
|---|---|---|---|---|---|
| Regressione logistica (SGD), scelto | 0,733 | 0,683 | circa 20 s | sì | 125 |
| SVM lineare (`LinearSVC`) | 0,726 | 0,695 | circa 70 s | no | non disponibile |
| MLP (1 strato da 256) | 0,727 | 0,672 | 884 s | sì | 720 |

Nessun modello vince con un margine chiaro (le differenze sono dell'ordine di 1 punto, che su un solo fold considero rumore). Mantengo la regressione logistica: è la più veloce, dà probabilità e a pari qualità è la più semplice da spiegare. L'MLP è molto più "sicuro" con la stessa soglia (720 segnalati contro 125); 115 dei 125 segnalati dalla regressione logistica (92%) sono segnalati anche dall'MLP, quindi i casi ad alta confidenza sono stabili tra modelli diversi. Nella versione finale l'MLP è disattivato per il tempo di esecuzione. SVM e MLP non sono ottimizzati.

### Iperparametri: sensibilità di `alpha` e `max_iter`

| Parametro | Accordo | F1 macro | Confidenza media | Segnalati |
|---|---|---|---|---|
| `alpha` = 1e-6 | 0,722 | 0,696 | 0,760 | 943 |
| **`alpha` = 1e-5 (scelto)** | 0,733 | 0,683 | 0,544 | 125 |
| `alpha` = 1e-4 | 0,655 | 0,488 | 0,224 | 0 |
| `alpha` = 1e-3 | 0,439 | 0,186 | 0,029 | 0 |
| `max_iter` = 5 / 15 / 40 | 0,733 / 0,733 / 0,732 | 0,685 / 0,683 / 0,683 | 0,535 / 0,544 / 0,552 | 126 / 125 / 133 |

`alpha` controlla quanti annunci vengono segnalati: la confidenza dipende da `alpha`, quindi **la soglia 0,70 ha senso solo insieme al valore di `alpha` scelto**. `max_iter` non cambia il risultato. Non so se gli annunci in più con `alpha` basso siano errori reali o ambiguità: servirebbe una nuova revisione manuale, quindi ho lasciato `alpha` = 1e-5.

## Esecuzione

**Kaggle:** creo un Dataset privato con `jobs.jsonl`, apro il notebook, **Add Input** → il Dataset, **Run All**. Ogni sezione salva un file in `checkpoint/`: per ripartire da una sezione eseguo il setup e la cella "Ripresa" di quella sezione (tabella nella sezione 1 del notebook). Se cambio dati o parametri devo rieseguire da quella sezione in poi. Il giudice LLM della sezione 0 richiede GPU e Internet attivo solo per scaricare il modello (circa 6 GB): se mancano, il notebook continua con la sola revisione manuale. Tempo stimato: pochi minuti, più il download opzionale.

**In locale:**
```bash
pip install -r requirements.txt
export CV_DATI=./data CV_OUTPUT=./output   # cartella con jobs.jsonl e cartella dei risultati
jupyter nbconvert --to notebook --execute clean_vacancy.ipynb
```
Il giudice LLM richiede in più `torch` e `transformers`. La revisione manuale (sezione 8) richiede di inserire una cifra per annuncio nella variabile `REVISIONE` e rieseguire.

## Risultati

Valori ottenuti sul dataset completo (50.000 annunci, `SEED=42`).

**Linea di base**

| Indicatore | Valore |
|---|---|
| Completeness (7 campi core) | 82,2% |
| Uniqueness (duplicati esatti) | 99,76% |
| Validity (senza errori formali) | 99,69% |

**Classificazione (`taxonomy_name`)**

| Indicatore | Valore |
|---|---|
| Classi totali / usate nel modello (almeno 30 esempi) | 1.417 / 224 |
| Annunci usati nel modello | 43.398 su 50.000 (86,8%) |
| Accordo modello-etichetta (fuori campione) vs modello banale | 72,4% vs 6,0% (F1 macro 0,684) |
| Annunci segnalati (confidenza ≥ 0,70) | 612 (1,41% degli annunci usati) |
| Segnalati per soglia 0,5 / 0,6 / 0,7 / 0,8 / 0,9 | 3.776 / 1.927 / 612 / 65 / 0 |

**Valutazione manuale** (30 annunci segnalati; criterio: etichetta generica vs specifica o sinonimi = ambiguo)

| Indicatore | Valore |
|---|---|
| Errori reali | 1/30 = 3,3% (IC 95%: 0,6% - 16,7%) |
| Errori reali o ambigui | 27/30 = 90,0% (IC 95%: 74,4% - 96,5%) |
| Ambigui (tassonomia sovrapposta) | 26/30 |
| Falsi allarmi | 3/30 = 10,0% (IC 95%: 3,5% - 25,6%) |
| Stima degli errori reali tra i 612 segnalati | circa 20 (da 4 a 102, intervallo ampio) |

La revisione dei 30 casi è stata assistita da un modello linguistico, c'è un solo revisore e non c'è un secondo controllo umano: per questo la considero un'indicazione e non una misura definitiva.

**Giudice LLM (esperimento scartato).** Ho provato Qwen2.5-3B-Instruct in locale come giudice automatico, in due versioni. Con una domanda a tre esiti ha classificato l'88% di 218 annunci come "errore reale" (192/218), contro il 3% della revisione manuale (kappa di Cohen 0,03). Con due domande sì/no ha risposto "0" in 23 casi su 30 (accordo semplice 20%, kappa 0,04). Sbaglia in direzioni opposte a seconda del prompt: un modello da 3 miliardi di parametri non regge questo giudizio, quindi **non** lo uso per stimare la precisione.

**Diagnosi sul campione di 30** (indizi, non prove: i casi non ambigui sono 4):
- la confidenza non separa i casi (errore reale 0,77; falsi allarmi 0,75; ambigui 0,75), e a soglia 0,8 restano 4 casi su 30, tutti ambigui: **alzare `SOGLIA` non migliora la precisione**;
- la frequenza della coppia di classi sì: i 4 casi non ambigui hanno una coppia rara (2 occorrenze), gli ambigui una mediana di 35,5;
- le 10 coppie più frequenti coprono il 35% dei 612 segnalati: oltre alle famiglie vicine (`sales`, `salesAssistant`, `commercialSalesRepresentative`) c'è una coda lunga di coppie rare.

**Come li leggo.** L'accordo del 72,4% **non** è accuratezza: misura la concordanza con l'etichetta esistente, che può contenere errori. Il disaccordo è circa il 28% degli annunci usati (circa 12.000), ma solo 612 superano la soglia di confidenza: il modello è prudente e segnala solo i casi più netti. La precisione della revisione manuale riguarda **solo** gli avvisi con confidenza ≥ 0,70 e la stima degli errori è un **limite inferiore**: gli errori su cui il modello non è sicuro non sono contati.

## Miglioramento continuo

Progettato, non messo in produzione (dettaglio nella sezione 10 del notebook).

| Aspetto | Come |
|---|---|
| Integrazione | Quality gate dopo classificazione e arricchimento, prima della consegna, per lotto. |
| Monitoraggio | Quattro indicatori e quota di segnalati per lotto, contro una linea di base storica; soglie da calibrare sulla variabilità osservata. |
| Segnalazione e feedback | Coda di revisione ordinata per confidenza; le decisioni dei revisori aggiornano la precisione e il set di valutazione. Le coppie di classi spesso "ambigue" indicano dove correggere la tassonomia. |
| Controllo delle modifiche | Codice, soglie e parametri in Git; correzioni in file separati, mai sul posto; ogni esecuzione registra versione e parametri. |
| Aggiornamento | Riaddestramento sulle etichette confermate; promozione solo se la precisione su un set fisso non peggiora. |
| Rollback | L'originale non cambia: si ripristina la versione precedente di modello e soglie e si riesegue. |

## Limiti

- Non esiste una verità di riferimento: l'accordo modello-etichetta **non** è accuratezza; la precisione delle segnalazioni è una stima su un campione piccolo, con intervallo ampio.
- La tassonomia è sovrapposta (`sales`, `salesAssistant`, `commercialSalesRepresentative`): parte del disaccordo è ambiguità, non errore. **Quasi tutte le segnalazioni (26/30) sono sovrapposizioni**: il valore del controllo sta nel correggere la tassonomia più che gli annunci singoli.
- 1.193 classi su 1.417 hanno meno di 30 esempi e sono escluse: 6.602 annunci (13,2%) non sono valutati dal modello.
- La revisione è su **30 annunci**, con un solo revisore assistito da un LLM: l'intervallo è ampio e non misuro l'accordo tra revisori. Si basa sul titolo e sui primi 1.000 caratteri della descrizione, non sul testo completo.
- Non ho misurato il tasso di errore degli annunci **non** segnalati: senza questo confronto non posso dire quanto gli avvisi siano migliori di una revisione casuale.
- Il confronto tra modelli usa un solo fold, e SVM e MLP non sono ottimizzati.
- Il modello impara dalle etichette esistenti: un errore sistematico viene riprodotto e non segnalato.
- I segnaposto `[... removed]` sembrano un mascheramento del campione (ipotesi da confermare).

## Prossimi passi

**Ottimizzare prima di cambiare modello.** 26 segnalazioni su 30 sono sovrapposizioni della tassonomia e non errori del modello: un modello più grande alzerebbe l'F1 ma non risolverebbe questo problema. I tre modelli che ho provato arrivano allo stesso livello (accordo 0,726-0,733), un segnale che il limite sta nelle etichette più che nella capacità del modello. Ordine che propongo, dal più economico al più costoso:

1. **Coda di revisione a due livelli**, senza riaddestrare: coppia di classi *frequente* → "rivedere la tassonomia" (una decisione vale per molti annunci); coppia *rara* → "rivedere l'annuncio" (errore probabile).
2. **Non alzare `SOGLIA`**: la confidenza non distingue errori e ambiguità.
3. **Rivedere la tassonomia**: unire o gerarchizzare le coppie più frequenti e considerare corretta anche la classe padre o figlia.
4. **Estendere la revisione manuale** (almeno 100 annunci, due revisori) per verificare i punti 1-3: con 30 casi, di cui 4 non ambigui, qualsiasi miglioramento misurato sarebbe rumore.
5. **Soglia per classe e probabilità calibrate** (`CalibratedClassifierCV`; confident learning, Northcutt et al. 2021).
6. **Campione di controllo di annunci non segnalati** per stimare l'errore che il modello non vede.
7. **Più informazione nel testo**: n-gram di caratteri sul titolo (forme come "Addetto/a", refusi, mix IT/ES/EN).
8. **Cambiare modello solo dopo i punti 1-4.**

### Come sceglierei il modello

Con 43.398 annunci, 224 classi e molte classi con 30-100 esempi:
- **Prima il criterio**: precisione delle segnalazioni (la metrica che conta), F1 macro, calibrazione delle probabilità e tempo di esecuzione. Stessa divisione a gruppi per tutti i candidati, 5 fold e non uno solo, riportando media e deviazione standard; una differenza si accetta solo se supera il rumore (circa 1 punto).
- **Embeddings multilingue preaddestrati + regressione logistica** (per esempio con `sentence-transformers`): è l'opzione che ritengo più promettente con pochi esempi per classe e un mix di italiano, spagnolo e inglese, perché condivide il significato tra lingue. Non l'ho ancora provata.
- **Classificazione gerarchica** (prima l'area, poi il ruolo) o confronto che accetta padre e figlio come compatibili: affronta direttamente il collo di bottiglia, cioè i livelli di dettaglio misti.
- **XGBoost / LightGBM**: non lo userei direttamente su TF-IDF. Con 224 classi addestra un albero per classe a ogni iterazione, e sui testi sparsi e ad alta dimensione i modelli lineari sono di solito altrettanto buoni o migliori (non l'ho misurato qui). Lo vedo utile come **secondo livello**: un classificatore su metadati (contratto, `collar`, numero di skill, lunghezza del testo) e sulle probabilità del primo modello, per distinguere errore reale da ambiguità. Servono però almeno 300-500 annunci rivisti, molti più dei 30 attuali.
- **Ottimizzazione degli iperparametri**: prima vocabolario e pesi del titolo, poi `alpha` e `class_weight` con `RandomizedSearchCV` (10-20 prove, validazione a gruppi, `scoring="f1_macro"`), poi calibrazione e nuova scelta della soglia. Attenzione: ottimizzare l'accordo con etichette rumorose può premiare un modello che copia meglio gli errori; ogni modifica va accettata solo se la precisione delle segnalazioni non peggiora.

Altri sviluppi: retribuzione (importi nel testo contro i campi; importi mensili salvati come annuali) · quasi-duplicati con TF-IDF e coseno · giudice LLM più grande del 3B, con revisione umana su almeno 100 annunci per misurarne l'accordo.

## Nota sui dati

`jobs.jsonl` **non è nel repository** (vedi `.gitignore`). Tengo il repository privato finché non è confermato che i dati si possono pubblicare.