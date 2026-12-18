# SGS archive pilot

Local-only, read-only archive prototype. The Rails app reads PostgreSQL
snapshots of selected Oracle records and files directly from a mounted scan
share. It does not create PDFs, send email, alter the scan share or write to
Oracle.

## What is available

- Customer navigation: select an imported customer by source company ID, then
  filter and page through their imported quotes, jobs and invoices. The
  customer results page searches the Online LIMS registrations and laboratory
  results linked to selected pilot jobs. Search coverage is not complete:
  other jobs and unreceived registrations are not imported, and reporting is
  not yet available. Quote, job and invoice ownership follows the quote contact, the
  job report recipient (using the Online LIMS current-branch relationship),
  and the invoice contact respectively; these may be different customers.
- Result trends: the separate customer **Result trends** search reconstructs
  the legacy `SAL.ALL_PRESENT_RESULTS` view from source tables, including
  laboratory samples that were not registered through Online LIMS. It uses
  the quote contact's current branch for customer ownership, the legacy
  job/result states and reporting units, and laboratory sample attributes.
  Search job/site references, customer sample references, determinands,
  matrices and sample attributes, optionally restricting logged-in dates or
  excluding exact sample references. Horizontal and vertical crosstabs show
  sample information, attributes, results, units, counts and optional details
  and min/mean/max. Counts are result rows, so multiple results on one sample
  count separately, as in the original. Crosstabs use compact columns and
  scroll independently, keeping headings and descriptive columns visible.
  On narrower screens fewer columns are pinned, and on very short windows
  headers scroll normally to leave room for results. Unusually long values
  scroll within their cells. Non-detects (flagged results and numeric results
  below their effective LOD) are by default hidden along with any determinand or
  sample that has nothing else; remaining rows still show non-detects so that a
  dash (`-`) in a cell means no result. Empty cells always show a centred dash. All non-detects can be shown using the search option.
  Counts include hidden results; statistics use only detected results.
  Result cells compare against assigned sample specifications and any
  additional customer trigger sets selected in the form. Red takes precedence
  over amber and green; grey means no reliable classification. Sample
  specification limits are exclusive, while selected trend-set limits are
  inclusive, matching the corresponding legacy screens. Warning limits are
  inclusive. Results with no matching limit, incompatible units, no numeric
  value or a non-detect are unclassified; unsupported unit conversions are
  not assumed. Hover for the matching thresholds. Comparisons use the
  imported specifications, which are not necessarily historical as of the
  sample date. The page warns when customer or job coverage is incomplete.
  CSV follows the same visibility option and is available in both orientations;
  it contains values without colours or statuses. Text beginning with spreadsheet formula characters is prefixed with an
  apostrophe for safety. Searches exceeding 20,000 result rows or 100,000
  crosstab cells must be narrowed; they are not silently truncated.
  Reporting templates, suite selection, the
  single-result-row view and Excel export are not implemented. Coverage is
  limited to explicitly imported pilot jobs; compare results with issued PDFs.
- Customer results: filter by branch, registration/testing/invoice-basis date,
  job, test, product, testing template, registered-sample attributes and
  exceedances or warnings. The page shows the imported product, template,
  schedule, attributes, dates, price, job, test counts, review and report
  counts, caveats, related imported retests, and reportable results with limits,
  LODs, units and accreditation. Report details/finalisation dates and retests
  outside the imported jobs are not available; check original job files for
  issued reports. The original invoice-basis date is the later of receipt and
  testing dates, not the invoice date; it requires both dates and a job.
  Result status is calculated from legacy thresholds, not a substitute for
  the issued report. Display status and the original search filter differ for
  some missing numeric results. Reviewed and preliminary results are labelled
  separately; rejected results are retained in the source tables but excluded
  from this display. Compare with issued PDFs before relying on the output.
- Quotes: contact details, analyses with LODs, reporting units and accreditation
  and subcontract codes, group and item prices, quantity discounts,
  totals, minimum charges and turnaround surcharges. The pricing follows the
  corresponding legacy quote routines but still needs comparison against
  representative issued quotes. Issue text and date come from source rows
  where available. When source groups and displayed analyses match the copied
  pilot structure, calculations use source item prices, price breaks, minimums
  and turnarounds; otherwise the page warns that it uses snapshot pricing.
  The contact information, group presentation and analysis descriptions still
  use snapshots. Terms, symbols, and some formatting and
  grouping details are not reproduced. Imported quote issues include expired
  and non-current issues; source status and current-issue information reflect
  the time of import, not a live validity calculation.
- Job sheets: basic job, sample and analysis details, including LODs,
  reporting units, accreditation names and the analyses inside selected groups
  and suites. Job-issue and sample details use source rows when available;
  copied snapshot details are explicitly identified when source rows are
  missing. Customer information, the selected sample/test schedule and
  analysis descriptions still use snapshots.
- Contract reviews: a sample/test schedule and recorded expected values. The
  detailed legacy review pricing, sample attributes and other sections are not
  reproduced.
- Microbiology reviews: reconstructed matrix and plate layouts using source
  samples, receipts, sample attributes and manual tests or group placeholders.
  Duplicate active attribute values are identified and displayed rather than
  hidden. The original PDF examined for job 1081393 includes dilution fields
  not present in the available PL/SQL matrix routine; these are not
  reproduced. Use the original issued review where available.
- Invoices: normal, credit note, combined and monthly invoices rebuilt from
  `sal.invoices`/`invoice_items`/`invoices_to_jobs` (following `viewinvoice.sql`):
  items by matrix, premium, fixed costs, minimum charge, VAT, payable, credit
  notes against an invoice, and monthly analysis/job summaries. Totals use
  stored values. Scanned PDFs are served from `<invoice_id>.pdf` under
  `/mnt/scans/Invoices/<id/10000*10000>/<id/100*100>/` (override with
  `SGS_INVOICE_SCANS_ROOT`; the page flags a missing PDF). Import with
  `script/import_sal_invoice_sources.rb`, which follows the already-imported
  jobs; re-run it after importing more jobs. Letterhead, bank details, terms,
  and invoice sample listings are not reproduced; monthly children for
  non-imported jobs are flagged.
- Documents: exact job-number lookup, downloads and previews. Files are grouped
  using filename hints, which may not always be correct; scan logs are hidden.
  Numbered PDF and CSV reports are grouped by report number, with matching
  report emails; job emails with a matching review timestamp appear beside
  that review. Associations are filename-based, not proof of delivery.
  Original microbiology reviews are available here when present. Job pages link directly to the
  original contract and microbiology review PDFs, retaining all matching
  versions; an absent file does not prove it never existed. PDFs, common
  images, text and sandboxed HTML can be viewed directly. PNM/PBM/PGM/PPM
  scans, including gzip-compressed scans, are converted to PNG in memory for
  preview only; downloads remain the original files. The converter limits
  input, output, memory, CPU time and elapsed time. Large or invalid scans can
  still be downloaded if their preview fails.
  A missing job folder does not establish whether files exist elsewhere.

The legacy microbiology review is separate from the contract review. Its
reconstruction requires the staged microbiology imports below; without their
completion marker, the page reports that source details are unavailable.

All reconstructed pages are explicitly labelled as partial and are not
original issued documents. Record types and older variants require validation
against originals before operational use. Only explicitly imported records
are available; this is not yet a full database migration.

LOD values and unit IDs follow the legacy test-and-name override, falling back
independently to the test defaults. Quote and job pages use the imported
`sal` reference definitions when available; otherwise they explicitly warn
that copied snapshot values are being shown. The snapshot also retains its
source values and test identifiers. These are definitions at extraction time,
not necessarily the definitions when the document was issued. Accreditation
definitions may likewise differ from the issued document. Missing LODs are
shown as not recorded rather than as zero. Group and suite details are an
inspection aid and their layout can differ from the original job sheet.

## Database migration direction

The pilot snapshots are a presentation layer, not a complete archive. The
`sal` schema currently contains source-compatible `accreditation`, `matrix`,
`techniques`, `testnames`, `tests`, `tests_and_names`, `trivial_matrix` and
`units` reference tables, plus `quotes`, `attempts`, `quotegroup`,
`quote_items`, `pricebreak`, `standard_turn_arounds` and `turn_around` for
the selected pilot quotes, and `jobs`, `jobissue`, `samples`, `sample_issue`
and `tests_on_samples` for the selected pilot jobs. Microbiology data adds
`barcodefield`, `sample_classification`, `sample_types`,
`extraction_techniques`, `test_on_sample_type`, `receipts`, `receipts_to_jobs`
and `sampleattribute`. The selected invoices use
`invoices`, `invoice_items` and `invoices_to_jobs`. These retain original
column names, IDs and foreign keys between available tables. All issues for
each selected quote and their
related rows are copied, including expired and hidden rows, but issues without
a corresponding snapshot are not yet navigable in the pilot. Other source
tables and external foreign keys have not yet been preserved. Some selected
jobs' Online LIMS registrations and linked laboratory results are also copied
into source-compatible `sal` and `sal_client` tables, including expired and
rejected rows where selected by the importer. Result Trends imports are
tracked separately, so a job can have trends results without registrations
in the Online LIMS search. This does not include the full
set of source dependencies, action history, unreceived registrations, or all
laboratory results. The application still uses snapshots for much of the
transactional document presentation. For the full
migration, first retain the source schemas, table and column names, IDs,
relationships, historical records and source values in PostgreSQL; provide
convenience views separately rather than flattening or discarding source data.
Combining schemas should only follow a collision and dependency inventory.

The reporting application reads Oracle views such as `SAL.XML_RESULTS`,
`SAL.XML_RESULTS_PRELIM`, `SAL.XML_FREEHAND_RESULTS` and
`SAL.XML_ACCREDITATIONS`. These depend on underlying tables including
`SAL.TESTRESULTS`, `SAL.FREEHAND_RESULT`, `SAL.TESTS_ON_ALIQUOT`,
`SAL.TESTS_AND_NAMES` and `SAL.ACCREDITATION`; `SAL.XML_RESULTS` also depends
on the `SAL_UTILITIES` PL/SQL package. Preserving source tables alone therefore
does not recreate the reporting views: their logic and result/version
relationships need separate conversion and validation, including numeric and
text results, non-detects, LODs, units, accreditation, subcontracting and
report context. The XML and Java reporting sources are useful references but
must not be treated as proof that all source tables have been identified.

The Online LIMS advanced search starts with `sal_client.registered_samples`
and scopes through the contact's current company branch. It supports branch,
registration/testing/invoice-date, job number, product name, testing template,
test name, sample attribute and exceedance/warning filters. Its invoice-date
filter uses the later of receipt and testing dates, not the invoice's date.
The result display joins registered samples to laboratory results, test
definitions, accreditation and product trigger values; it also displays
schedule, caveat, review and report information. The pilot imports these
dependencies only for registrations linked to the explicitly selected jobs;
job snapshots alone are not a substitute for a complete migration.
The source result path traverses registered sample, SAL sample, aliquot,
test-on-aliquot and reportable test result, with current job-issue and active
sample filtering. Sample-attribute filters use registered-sample attributes,
product barcode-field definitions and optional attribute-list values, which
are distinct from the SAL sample attributes used in microbiology reviews.
The original result display also includes limit/warning values and handles
non-detects and textual test-name indicators. Its SQL exceedance filters and
display predicates are not identical for every null-result case; the pilot
preserves the distinction and identifies missing numerical values.

Plan a consistent read-only extract, type and large-object mappings,
reconciliation of counts and values, and representative report comparisons
before retiring Oracle. No full extract or complete result migration has been performed.

The source archive should retain the `SAL`, `SAL_CLIENT`, `SALDATA` and
`SALTEST` schemas, original table and column names, source identifiers and
history. Keep Rails-friendly aliases separate; both PostgreSQL and SQL Server
support schemas, but identifier case, collations, types and Oracle SQL
functions require target-specific validation. The target has not been chosen.
The current migrations and reference importer are PostgreSQL-specific; SQL
Server compatibility has not been verified. Oracle string length semantics,
indexes, defaults and remaining constraints also require validation.
Retain all rows in reference tables initially, including expired definitions.
Date-window selection for transactional data must follow relationships and
include relevant earlier history, not simply filter every table by date.
The eventual cutoff and dependency closure remain to be agreed.

To inventory visible Oracle metadata without extracting table data:

```sh
LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/inventory_oracle_schema.rb \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path
```

The JSON on standard output contains visible objects, table statistics,
columns, constraints, indexes and dependencies. Dictionary visibility depends
on the account, so this is not proof of completeness. Statistics may be stale;
check constraints, default expressions, index expressions, synonyms, view and
package definitions, grants, triggers, unsupported types and unrecorded
relationships need separate inventory and review. Schema metadata may itself
be sensitive; protect any saved output. This tool does not generate DDL or
copy data.

## Safety and scope

The web app has **no login** and is not suitable for deployment or access by
other users. Bind it only to `127.0.0.1`. Imported records may contain personal
or commercially sensitive information. The setup removes public PostgreSQL
database access and the web connection assumes a SELECT-only role; PostgreSQL
superusers and the database owner can still access the data. Secure the host,
backups and logs accordingly. No production data is committed as test fixtures.

Each import uses one Oracle read-only transaction and fixed SELECTs, then
commits its local changes atomically. Snapshot imports replace individual
local snapshots; source-table imports refuse to overwrite existing rows. Oracle reads
may still be audited by the server. Imports never call legacy PL/SQL. An Oracle
consistent read depends on sufficient undo retention.

The document browser expects a trusted, read-only-accessible share and rejects
symlinks and path traversal. It does not enumerate the very large top-level
directory: enter the complete job number. Archived HTML is served with a
sandboxed Content Security Policy that blocks scripts, forms and network
access. It may therefore look different from the original.

## Setup

Requirements: Ruby (see `.ruby-version`), PostgreSQL with local socket access
and permission to create databases and roles, Oracle Instant Client with
development headers, and `pnmtopng` from Netpbm for scan previews. Configure
`TNS_ADMIN` for the Oracle alias.

```sh
bundle config set --local path vendor/bundle
bundle config set --local build.ruby-oci8 --with-instant-client=/path/to/instantclient
LD_LIBRARY_PATH=/path/to/instantclient bundle install
bin/setup_pilot_db
```

The setup refuses to reuse existing pilot databases or reader role. If setup is
interrupted, inspect the partially created resources before taking any action.
The test database contains synthetic data only. To apply subsequent migrations
to an existing pilot database:

```sh
SGS_ARCHIVE_WRITER=1 bundle exec rails db:migrate
```

## Import and view

The password file contains only the password; protect it from other users. Do
not put credentials in the repository or command-line arguments. A quote
import requires an Oracle **attempt ID**, a job import requires a **job issue
ID**, and an invoice import requires an **invoice ID**.

Import the eight reference tables once before viewing quotes and job sheets:

```sh
LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_sal_reference_tables.rb \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path
```

This copies all rows, including expired definitions, in a single read-only
Oracle transaction and a single PostgreSQL transaction. It checks column order
and copied row counts, and refuses to run if any target table contains data.
It is not a full migration or a historical point-in-time reconstruction.

After importing the desired pilot quote snapshots and reference tables, import
their source quote records:

```sh
LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_sal_quote_sources.rb \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path
```

This selects all issues for the quote IDs in the snapshots, rather than a date
range, and copies their groups, items, price breaks and turnaround references
without filtering expired records. It uses bound IDs, a read-only Oracle
transaction and one atomic local transaction, validates column order and row
counts, and refuses to overwrite existing source rows. It currently cannot
append or refresh quote source records; importing further snapshots does not
automatically import their source rows. PostgreSQL uses a deferred constraint
for the cyclic quote/current-attempt relationship during the copy. Source
tables are in `sal`; use qualified names such as `sal.quote_items` to
distinguish them from pilot tables in `public`.

Before importing job source records, import the microbiology reference tables:

```sh
LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_sal_micro_review.rb --stage reference \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path
```

This copies all barcode fields, classifications, sample types, extraction
techniques and test-on-sample types, including expired definitions. It must
precede job source imports because their foreign keys are enforced for new
rows. It refuses to overwrite existing reference data.

After importing the quote source records and microbiology references, import
source data for the pilot jobs:

```sh
LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_sal_job_sources.rb \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path
```

The job import includes every issue for the selected jobs, their sample links,
the referenced samples and their sample-parent, leachate-parent and sample-view
ancestors, and tests on those samples, including expired rows. It does not
include other issue links for ancestor samples, test action history, results,
sample attributes or classifications. The quote and quote-item dependencies
must already exist in `sal`, or the atomic import fails. Like the quote import,
it currently refuses existing target rows and cannot append or refresh them.
Sample depth is source text, not a number; snapshots now retain text, but
snapshots imported before this change may already have lost non-numeric depth
information. Reimport those snapshots or use their source sample rows.

Then add the job header details (stage, addressees, notes and correspondence,
credit warning, sample storage) for the same jobs. This import updates rows that
changed in Oracle instead of refusing them:

```sh
LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_sal_job_sources.rb --details \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path
```

The job page (`/jobs/:id`) follows the original job sheet: quote link, stage,
report/invoice addressees, dates, project table, notes, reception records, one
sample table (reference, condition, storage and every sample attribute) and a
tests table whose suites and groups expand to their contents. Not reproduced:
duration in working days, sample colour coding, label printing, wiki links and
the CSA/BDM contact tables.

Then import microbiology details for the selected pilot jobs:

```sh
LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_sal_micro_review.rb --stage details \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path
```

This copies linked receipts and sample attributes, including expired rows, and
atomically records an import checkpoint per selected job. It verifies source
and local job IDs, column order and copied counts, and refuses to overwrite
existing detail tables. The already-imported pilot's checkpoints were recorded
after verifying its import counts; their timestamps record that verification,
not the exact Oracle extraction time. Each import stage has its own read-only
Oracle transaction: the stages are not one consistent historical snapshot.

After importing job and microbiology details, import registrations and results
for the selected pilot jobs:

```sh
LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_online_results.rb \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path
```

The importer selects registrations whose case-sensitive `"Job_id"` belongs to
a job in the local snapshots, and copies their linked aliquots, tests, results,
caveats, reports, customer relationships and selected Online LIMS dependencies.
It preserves all selected result states and expired records, not just those
shown by search. This bounded extract excludes registrations without one of
those job IDs, including unreceived registrations, and is not a date-range
migration. It requires the existing source reference and job tables, checks
source columns and copy counts, and records the selected jobs in
`public.result_search_imports`. By default it refuses existing target data.
To append specific new jobs, pass `--append --job-ids 123,456`; overlapping
source rows must be identical and already-checkpointed jobs are rejected.
It cannot refresh existing imports. Its read-only Oracle snapshot is separate
from the earlier import stages.

Import all trigger sets and values for a customer separately so Result Trends
can offer customer-level trigger sets and report whether that data is complete:

```sh
LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_customer_trigger_sets.rb --customer 123 \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path
```

This records a customer checkpoint, preserves expired source rows, refuses
changed existing rows, and uses a separate read-only Oracle transaction.

After those stages, import the additional source dependencies for Result Trends:

```sh
LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_results_trends.rb \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path
```

This includes aliquots, tests and results for all samples linked to the selected
jobs, not only registered samples; it also imports quote-contact ownership and
the test-on-aliquot state names required by the legacy view. The earlier
microbiology detail stage supplies laboratory sample attributes. The importer
stages the Oracle rows locally and refuses to merge if an existing source row
has changed, rather than overwriting it or silently mixing conflicting versions.
It checks selected job IDs and source columns and writes job checkpoints
atomically. Like the other stages it cannot refresh an existing import, and its
Oracle read-only transaction is separate from earlier stages.
The selection and trends importer APIs also support an explicit `append: true`
for new selections: identical existing rows are retained, changed rows abort
the import, and existing trends checkpoints cannot be refreshed. The commands
above retain their original non-append behavior; multi-stage imports must
coordinate dependencies and transactions explicitly.

After importing quote and job sources, import the selected invoice sources:

```sh
LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_sal_invoice_sources.rb \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path
```

This copies selected invoices, their parent-invoice ancestors, and their item
and job-link rows, including expired rows. It fails atomically if linked
analyses, quote items, job issues or associated invoices have not already been
imported. It does not recursively import associated invoices other than parent
invoices, nor can it append or refresh existing invoice source rows.

```sh
LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_quote.rb --attempt 123 \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path

LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_archive.rb --type job --id 123 \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path

LD_LIBRARY_PATH=/path/to/instantclient NLS_LANG=.AL32UTF8 \
  bundle exec ruby script/import_archive.rb --type invoice --id 123 \
  --oracle-user READ_ONLY_USER --oracle-alias TNS_ALIAS --password-file /secure/path
```

Reimporting replaces that local snapshot and associates its source customer
when available. Existing snapshots without customer IDs must be reimported to
appear under a customer. Importers refuse to write to any
database except `sgs_quote_pilot_development` through a Unix socket. Some
pricing, analysis-detail and accreditation migrations mark older snapshots for reimport. The
`SGS_ARCHIVE_WRITER=1` setting is for migrations/import only; never use it when
running the web app.

The document root defaults to `/mnt/scans` and can be overridden without
rearranging the files:

```sh
SGS_DOCUMENT_ROOT=/path/to/scans bin/rails server -b 127.0.0.1
```

Open `http://127.0.0.1:3000`. Run tests with `bundle exec rails test`.

## Development checks

```sh
bundle exec annotaterb models -k -s
bundle exec annotaterb routes
bundle exec erd
bundle exec rubocop
```

Model annotations are also refreshed after development migrations. The ERD is
written to `erd.svg` and describes the current pilot models, not the complete
Oracle schema. RuboCop checks the application Ruby code using Rails Omakase
style with lint and security cops enabled; the vendored dependencies and the
unmodified legacy scanning scripts are excluded.
