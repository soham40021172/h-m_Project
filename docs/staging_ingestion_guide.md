### 10. DBeaver Import Configuration

The project uses DBeaver's Data Transfer wizard with CSV as the source format.

**CSV settings**

| Setting | Configuration |
|---|---|
| Encoding | UTF-8 |
| Column delimiter | Comma (,) |
| Header position | Top |
| Quote character | Double quote (") |
| Escape character | Backslash (\) |

**Data load settings**

| Setting | Configuration |
|---|---|
| Transfer auto-generated columns | Enabled |
| Truncate target before load | Disabled |
| Replace method | None |
| Use transactions | Enabled |
| Commit interval | 10,000 rows |
| Multi-row value insert | Disabled |
| Disable batches | Disabled |
| Ignore duplicate errors | Disabled |
| Use bulk load | Disabled |
| Log INSERT queries | Disabled |

**Important operational considerations**

- The staging tables do not contain generated columns, so transferring auto-generated columns is unnecessary.
- Truncation is disabled. Re-importing the same CSV can append duplicate records.
- A full reload must be intentional and should clear the relevant staging table before importing.
- Empty-field and NULL handling must be verified separately; the current configuration inspection does not establish this behaviour.
- These settings describe the inspected DBeaver wizard configuration, not independently verified historical settings from the original import.
