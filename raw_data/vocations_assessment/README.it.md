# Vocations - Assessment

## Contesto

Vocations elabora grandi quantità di informazioni sul mercato del lavoro, ottenute da più fonti. Il file allegato `jobs.jsonl` contiene circa 50.000 record in un campione di annunci e attributi aziendali collegati. La qualità dei dati influenza ricerca, analisi e attività di enrichment. Vogliamo migliorare la qualità dei dati in modo misurabile, affidabile e continuativo.

## La sfida

Progetta un approccio che migliori la qualità dei dati, individui record problematici e proponga correzioni affidabili quando giustificate. Sei libero/a di scegliere tecnologie e metodi. Il problema è volutamente aperto: ci interessa osservare come analizzi, assegni priorità e prendi decisioni tecniche.

Ti chiediamo di:

1. Esplorare il dataset, identificare i principali rischi per la qualità e scegliere uno o più problemi da affrontare prioritariamente. Spiega perché.
2. Sviluppare un prototipo o esperimento funzionante che dimostri il tuo approccio. Puoi utilizzare ML/NLP, classificazione, modelli di linguaggio, embeddings, matching, regole, SQL/Python o una soluzione ibrida.
3. Valuta i risultati. Come misureresti efficacia e affidabilità: includi limiti, incertezza e risultati numerici ottenuti.
4. Progetta un miglioramento continuo. Descrivi come la soluzione funzionerebbe su nuovi dati nel tempo: punto di integrazione nella pipeline, monitoraggio della qualità, segnalazione di errori, feedback, controllo delle modifiche, aggiornamento delle regole o dei modelli ed eventuale rollback.

## Consegna

Condividi un repository GitHub con codice o notebook, un README sintetico, istruzioni di esecuzione, risultati, limiti e possibili passi successivi. L'utilizzo di strumenti AI è libero.
Non è richiesto costruire un microservizio completo, distribuire infrastruttura o risolvere ogni problema presente.

## Dati

`jobs.jsonl` contiene 50.000 record in formato JSON Lines (JSONL): ogni riga contiene un oggetto JSON indipendente.

### Struttura dei record

Lo schema seguente descrive i campi e i tipi osservati nei 50.000 record del dataset.

```text
{
  id: string,
  company_id: string,
  taxonomy_name: string,
  name: string,
  cities: string[],
  provinces: string[],
  regions: string[],
  nations: string[],
  languages: string[],
  targets: string[],
  smart_working: string,
  collar: string | null,
  hours: string | null,
  contract: string | null,
  experience: string | null,
  skills: string[],
  business_units: string[],
  description: string,
  yearly_salary_range: {
    min: integer | null,
    max: integer | null
  },
  yearly_salary: integer | null,
  courses: string[],
  company_sectors: string[]
}
```
