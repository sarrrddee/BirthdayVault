# BirthdayVault Smart Contract

A Stacks blockchain smart contract for creating time-locked STX vaults that can be withdrawn on or after a specific block height (e.g., someone's birthday).

## Features

- Create time-locked STX vaults
- Optional beneficiary designation
- Secure withdrawal mechanism
- Block height-based time locks
- Owner and beneficiary access control

## Contract Functions

### Public Functions

#### `deposit`
```clarity
(deposit (unlock-block uint) (amount uint) (beneficiary (optional principal)))
```
Creates a new vault by locking STX until the specified block height.
- `unlock-block`: Future block height when STX can be withdrawn
- `amount`: Amount of STX to lock in the vault
- `beneficiary`: Optional beneficiary who can also withdraw funds

#### `withdraw`
```clarity
(withdraw)
```
Withdraws STX from a matured vault. Only the owner or designated beneficiary can withdraw.

### Read-only Functions

#### `get-vault`
```clarity
(get-vault (owner principal))
```
Returns vault details for the specified owner.

## Error Codes

- `ERR_TOO_EARLY (u100)`: Attempted withdrawal before unlock block
- `ERR_NO_VAULT (u101)`: No vault found for the user
- `ERR_ALREADY_WITHDRAWN (u102)`: Vault has already been withdrawn
- `ERR_VAULT_EXISTS (u103)`: User already has an active vault
- `ERR_INVALID_AMOUNT (u104)`: Invalid deposit amount

## Usage Example

```clarity
;; Create a vault that unlocks at block 10000 with 1000 STX
(deposit u10000 u1000 none)

;; Create a vault with a beneficiary
(deposit u20000 u5000 (some 'BENEFICIARY_ADDRESS))

;; Check vault details
(get-vault 'OWNER_ADDRESS)

;; Withdraw from vault (after unlock block)
(withdraw)
```

## Security Considerations

- Funds are locked until the specified block height
- Only vault owner or designated beneficiary can withdraw
- Once withdrawn, a vault cannot be withdrawn again
- Contract ensures non-zero deposits
- Safe STX transfer handling with try! operator

## Development

Built with Clarity language for the Stacks blockchain.
