# Investigate low disk space

[StorageDetection.ps1](StorageDetection.ps1) reports space on C: and, at **10 GB free or less** by default, lists the 20 largest files and 20 largest directory groups it finds. It does not delete user files.

## Run on demand

1. Review `$CriticalFreeSpaceGB`, `$ExcludedPaths` and `$LogRoot`. The disk query explicitly targets C: even if you change the enumeration path.
2. Create a [detection-only package](../Readme.md#deploy-a-pilot) running as SYSTEM. Keep it unassigned and use **Run remediation** on a test device.
3. Open the newest `DiskScan_*.log` in `C:\Users\Public\DiskScanLogs`. Above the threshold the log records a skipped scan. Both paths exit 0, so check the log for results.

Recursive enumeration can consume significant disk I/O and memory. Inaccessible paths can be skipped. The default public folder can expose filenames and user paths. Use a restricted location for sensitive systems and remove reports after review.
