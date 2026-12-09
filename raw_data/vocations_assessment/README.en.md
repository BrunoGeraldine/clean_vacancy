# Vocations - Assessment

## Context

Vocations processes large volumes of labor market information obtained from multiple sources. The accompanying `jobs.jsonl` file contains approximately 50,000 records representing a sample of job postings and associated company attributes. Data quality affects search, analytics, and enrichment activities. We want to improve data quality in a measurable, reliable, and continuous way.

## The challenge

Design an approach that improves data quality, identifies problematic records, and proposes reliable corrections when justified. You are free to choose your technologies and methods. The problem is intentionally open-ended: we are interested in how you analyze data, set priorities, and make technical decisions.

We ask you to:

1. Explore the dataset, identify the main data quality risks, and select one or more problems to prioritize. Explain why.
2. Develop a working prototype or experiment that demonstrates your approach. You may use ML/NLP, classification, language models, embeddings, matching, rules, SQL/Python, or a hybrid solution.
3. Evaluate the results. How would you measure effectiveness and reliability? Include limitations, uncertainty, and the numerical results obtained.
4. Design an approach for continuous improvement. Describe how the solution would work on new data over time: integration point in the pipeline, quality monitoring, error reporting, feedback, change control, updates to rules or models, and rollback if needed.

## Deliverables

Share a GitHub repository containing code or notebooks, a concise README, instructions for running the solution, results, limitations, and possible next steps. The use of AI tools is permitted.

You are not required to build a complete microservice, deploy infrastructure, or solve every problem in the dataset.

## Data

`jobs.jsonl` contains 50,000 records in JSON Lines (JSONL) format: each line contains a standalone JSON object.

### Record structure

The following schema describes the fields and types observed across all 50,000 records.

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
