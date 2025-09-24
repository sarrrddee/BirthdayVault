;; ----------------------------------------------------
;; Contract: BirthdayVault
;; Lock STX until a specific future block height (e.g., birthday).
;; Only depositor or assigned beneficiary can withdraw after maturity.
;; ----------------------------------------------------

(define-map vaults
  {owner: principal}
  {amount: uint,
   unlock-block: uint,
   withdrawn: bool,
   beneficiary: (optional principal)})

;; ---------------------
;; Error codes
;; ---------------------
(define-constant ERR_TOO_EARLY (err u100))
(define-constant ERR_NO_VAULT (err u101))
(define-constant ERR_ALREADY_WITHDRAWN (err u102))
(define-constant ERR_VAULT_EXISTS (err u103))

;; ---------------------
;; Public Functions
;; ---------------------

;; Deposit STX into a vault until unlock-block
;; Optionally set a beneficiary (e.g., child, spouse)
(define-public (deposit (unlock-block uint) (amount uint) (beneficiary (optional principal)))
  (begin
    (asserts! (> unlock-block u0) ERR_TOO_EARLY)
    (asserts! (> amount u0) (err u104))
    (let ((existing (map-get? vaults {owner: tx-sender})))
      (if (is-some existing)
          ERR_VAULT_EXISTS
          (begin
            (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
            (map-set vaults
              {owner: tx-sender}
              {amount: amount,
               unlock-block: unlock-block,
               withdrawn: false,
               beneficiary: beneficiary})
            (ok true))))))

;; Withdraw after unlock-block
(define-public (withdraw)
  (let ((vault (map-get? vaults {owner: tx-sender})))
    (match vault data
      (let ((is-owner true)  ;; We already know tx-sender is the owner since we queried with their key
            (is-beneficiary (match (get beneficiary data)
                            beneficiary (is-eq tx-sender beneficiary)
                            false)))
        (if (or is-owner is-beneficiary)
            (if (get withdrawn data)
                ERR_ALREADY_WITHDRAWN
                (if (< u0 (get unlock-block data))
                    ERR_TOO_EARLY
                    (begin
                      (try! (stx-transfer? (get amount data) (as-contract tx-sender) tx-sender))
                      (map-set vaults
                        {owner: tx-sender}
                        {amount: (get amount data),
                         unlock-block: (get unlock-block data),
                         withdrawn: true,
                         beneficiary: (get beneficiary data)})
                      (ok true))))
            ERR_NO_VAULT))
      ERR_NO_VAULT)))

;; ---------------------
;; Read-only Functions
;; ---------------------

;; Check vault details for any user
(define-read-only (get-vault (owner principal))
  (map-get? vaults {owner: owner}))
