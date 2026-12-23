# Reference Oracle Solutions

Reference migration patches for all 20 benchmark tasks. Each `solution.patch.gz` applies directly to the corresponding `tasks/<task>/environment/original.tar.gz` to reconstruct the migrated repository.

## Reconstruct a Task

```bash
./oracles/apply.sh <task-id> /tmp/oracle-repo
```

Example:

```bash
./oracles/apply.sh lang01-cmark-c-to-rust /tmp/lang01-oracle
```
