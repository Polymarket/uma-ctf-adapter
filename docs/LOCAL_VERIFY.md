# Local verification notes

## Common local checks
- Build contracts
- Run unit tests
- Run formatters / linters if configured

## Foundry (if the repo uses it)
forge build
forge test -vvv
forge fmt

## Troubleshooting
- Submodules not initialized:
  git submodule update --init --recursive
- Missing env vars:
  copy .env.example to .env and fill values (if provided)
