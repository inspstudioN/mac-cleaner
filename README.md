# Mac Cleaner

A shell script to clean up your Mac.

## Usage

```bash
./clean-mac.sh [option]
```

## Options

| Option | Description |
|--------|-------------|
| `all` | Run all cleanup tasks (default) |
| `caches` | Clean system caches |
| `logs` | Clean old logs |
| `temp` | Clean temp files |
| `trash` | Empty Trash |
| `downloads` | Clean files older than 30 days in Downloads |
| `help` | Show help message |

## Notes

- Some operations may require sudo password
- Use with caution - some deletions may be permanent
