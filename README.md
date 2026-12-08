# bash-log-parser-and-cli-utilities
Modular Bash and AWK CLI tools for parsing raw web server logs, filtering IOC/HTTP patterns, and querying structured CSV datasets.
# Bash Security Log Parser & CLI Utilities

A collection of modular Bash and AWK command-line utilities built to automate web server log normalization, pattern-based threat/traffic filtering, and structured CSV dataset querying.

## Tools Included

| Script | Purpose | Key Techniques |
| :--- | :--- | :--- |
| `logparser.sh` | Converts raw 4-column web server logs into clean 6-column CSV reports (`IP,Date,Method,URL,Protocol,Status`). | `awk` field splitting, string normalization, input validation |
| `logparserpro.sh` | Extended log parser with interactive prompts, single/dual regex pattern filtering (`-s`, `-d`), timestamped exports, and automatic ZIP archiving (`-z`). | `while`/`case` flag parsing, dynamic `awk` regex matching, `zip` automation |
| `filter.sh` | Multi-parameter CSV search and aggregation tool that filters hardware records by RAM/storage, counts unique brands, and formats aligned terminal tables. | `grep` regex matching, `cut`/`sort`/`uniq -c` pipelines, `printf` table formatting |

---

## Usage Examples

### 1. `logparser.sh` (Standard Log Normalization)
Extracts and separates timestamps and HTTP request methods, URIs, and protocols into a standardized CSV schema:

```bash
chmod +x logparser.sh
./logparser.sh samples/sample_weblog.csv parsed_output.csv
```

### 2. `logparserpro.sh` (Advanced Pattern Filtering & Archiving)
Supports interactive file prompts if no input file is supplied, alongside single-term (`-s`), dual-term (`-d`), and archive (`-z`) flags:

```bash
chmod +x logparserpro.sh

# Filter for 404 responses and compress output into a timestamped .zip archive
./logparserpro.sh samples/sample_weblog.csv -s 404 -z

# Filter for POST requests targeting admin endpoints
./logparserpro.sh samples/sample_weblog.csv -d POST,/admin
```

### 3. `filter.sh` (Structured CSV Query & Summary)
Queries a hardware inventory CSV by RAM and storage specifications, outputs brand distribution counts, and renders a formatted table:

```bash
chmod +x filter.sh
./filter.sh 16 512 samples/devices.csv
```
