;; TruthChain - Decentralized Journalistic Evidence Ledger on Stacks
;; A smart contract for anchoring investigative evidence with immutable timestamps

;; Constants
(define-constant LEDGER_GUARDIAN tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u500))
(define-constant ERR_EVIDENCE_ANCHORED (err u501))
(define-constant ERR_EVIDENCE_NOT_FOUND (err u502))
(define-constant ERR_INVALID_CHECKSUM (err u503))
(define-constant ERR_ANCHORING_COST_ERROR (err u504))
(define-constant ERR_FUND_TRANSFER_ERROR (err u505))

;; Data Variables
(define-data-var anchoring-cost uint u2500000) ;; 2.5 STX in microSTX
(define-data-var total-evidence uint u0)
(define-data-var ledger-operational bool true)

;; Data Maps
(define-map evidence-ledger 
  { evidence-checksum: (buff 32) }
  {
    journalist: principal,
    anchored-time: uint,
    chain-level: uint,
    evidence-note: (string-ascii 256),
    anchoring-fee: uint
  }
)

(define-map journalist-evidence-tally
  { journalist: principal }
  { anchored: uint }
)

(define-map evidence-guardian
  { evidence-checksum: (buff 32) }
  { guardian: principal }
)

;; Public Functions

;; Anchor evidence with checksum and note
(define-public (anchor-evidence (evidence-checksum (buff 32)) (evidence-note (string-ascii 256)))
  (let
    (
      (current-cost (var-get anchoring-cost))
      (chain-level block-height)
      (moment (unwrap! (get-block-info? time chain-level) ERR_INVALID_CHECKSUM))
    )
    (asserts! (var-get ledger-operational) ERR_NOT_AUTHORIZED)
    (asserts! (> (len evidence-checksum) u0) ERR_INVALID_CHECKSUM)
    (asserts! (is-none (map-get? evidence-ledger { evidence-checksum: evidence-checksum })) ERR_EVIDENCE_ANCHORED)
    
    ;; Collect anchoring fee
    (try! (stx-transfer? current-cost tx-sender (as-contract tx-sender)))
    
    ;; Store evidence entry
    (map-set evidence-ledger
      { evidence-checksum: evidence-checksum }
      {
        journalist: tx-sender,
        anchored-time: moment,
        chain-level: chain-level,
        evidence-note: evidence-note,
        anchoring-fee: current-cost
      }
    )
    
    ;; Register guardianship
    (map-set evidence-guardian
      { evidence-checksum: evidence-checksum }
      { guardian: tx-sender }
    )
    
    ;; Update journalist tally
    (map-set journalist-evidence-tally
      { journalist: tx-sender }
      { anchored: (+ (get-journalist-count tx-sender) u1) }
    )
    
    ;; Increment global counter
    (var-set total-evidence (+ (var-get total-evidence) u1))
    
    (ok { 
      evidence-checksum: evidence-checksum,
      journalist: tx-sender,
      anchored-time: moment,
      chain-level: chain-level
    })
  )
)

;; Verify anchored evidence
(define-public (verify-evidence (evidence-checksum (buff 32)))
  (match (map-get? evidence-ledger { evidence-checksum: evidence-checksum })
    evidence-entry (ok evidence-entry)
    ERR_EVIDENCE_NOT_FOUND
  )
)

;; Update evidence note
(define-public (update-note (evidence-checksum (buff 32)) (revised-note (string-ascii 256)))
  (let
    (
      (current-entry (unwrap! (map-get? evidence-ledger { evidence-checksum: evidence-checksum }) ERR_EVIDENCE_NOT_FOUND))
      (guardian-info (unwrap! (map-get? evidence-guardian { evidence-checksum: evidence-checksum }) ERR_EVIDENCE_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender (get guardian guardian-info)) ERR_NOT_AUTHORIZED)
    
    (map-set evidence-ledger
      { evidence-checksum: evidence-checksum }
      (merge current-entry { evidence-note: revised-note })
    )
    
    (ok true)
  )
)

;; Batch anchor evidence
(define-public (batch-anchor (checksums (list 10 (buff 32))) (notes (list 10 (string-ascii 256))))
  (let
    (
      (aggregate-cost (* (var-get anchoring-cost) (len checksums)))
    )
    (asserts! (var-get ledger-operational) ERR_NOT_AUTHORIZED)
    (asserts! (is-eq (len checksums) (len notes)) ERR_INVALID_CHECKSUM)
    
    ;; Collect batch fee
    (try! (stx-transfer? aggregate-cost tx-sender (as-contract tx-sender)))
    
    ;; Execute batch anchoring
    (ok (map record-single-evidence checksums notes))
  )
)

;; Admin Functions

;; Set anchoring cost (ledger guardian only)
(define-public (set-anchoring-cost (new-cost uint))
  (begin
    (asserts! (is-eq tx-sender LEDGER_GUARDIAN) ERR_NOT_AUTHORIZED)
    (asserts! (> new-cost u0) ERR_ANCHORING_COST_ERROR)
    (var-set anchoring-cost new-cost)
    (ok new-cost)
  )
)

;; Toggle ledger status
(define-public (toggle-ledger (operational bool))
  (begin
    (asserts! (is-eq tx-sender LEDGER_GUARDIAN) ERR_NOT_AUTHORIZED)
    (var-set ledger-operational operational)
    (ok operational)
  )
)

;; Withdraw ledger funds (ledger guardian only)
(define-public (withdraw-funds (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender LEDGER_GUARDIAN) ERR_NOT_AUTHORIZED)
    (try! (as-contract (stx-transfer? amount tx-sender recipient)))
    (ok amount)
  )
)

;; Read-only Functions

;; Get evidence details
(define-read-only (get-evidence-details (evidence-checksum (buff 32)))
  (map-get? evidence-ledger { evidence-checksum: evidence-checksum })
)

;; Get evidence guardian
(define-read-only (get-evidence-guardian (evidence-checksum (buff 32)))
  (map-get? evidence-guardian { evidence-checksum: evidence-checksum })
)

;; Check if evidence is anchored
(define-read-only (is-evidence-anchored (evidence-checksum (buff 32)))
  (is-some (map-get? evidence-ledger { evidence-checksum: evidence-checksum }))
)

;; Get journalist's evidence count
(define-read-only (get-journalist-count (journalist principal))
  (default-to u0 (get anchored (map-get? journalist-evidence-tally { journalist: journalist })))
)

;; Get current anchoring cost
(define-read-only (get-anchoring-cost)
  (var-get anchoring-cost)
)

;; Get total anchored evidence
(define-read-only (get-total-evidence)
  (var-get total-evidence)
)

;; Check ledger status
(define-read-only (is-ledger-operational)
  (var-get ledger-operational)
)

;; Get ledger summary
(define-read-only (get-ledger-summary)
  {
    guardian: LEDGER_GUARDIAN,
    total-evidence: (var-get total-evidence),
    current-cost: (var-get anchoring-cost),
    operational: (var-get ledger-operational)
  }
)

;; Private Functions

;; Helper for batch recording
(define-private (record-single-evidence (evidence-checksum (buff 32)) (evidence-note (string-ascii 256)))
  (let
    (
      (chain-level block-height)
      (moment (unwrap-panic (get-block-info? time chain-level)))
    )
    (if (is-none (map-get? evidence-ledger { evidence-checksum: evidence-checksum }))
      (begin
        (map-set evidence-ledger
          { evidence-checksum: evidence-checksum }
          {
            journalist: tx-sender,
            anchored-time: moment,
            chain-level: chain-level,
            evidence-note: evidence-note,
            anchoring-fee: (var-get anchoring-cost)
          }
        )
        (map-set evidence-guardian
          { evidence-checksum: evidence-checksum }
          { guardian: tx-sender }
        )
        (map-set journalist-evidence-tally
          { journalist: tx-sender }
          { anchored: (+ (get-journalist-count tx-sender) u1) }
        )
        (var-set total-evidence (+ (var-get total-evidence) u1))
        { recorded: true, checksum: evidence-checksum }
      )
      { recorded: false, checksum: evidence-checksum }
    )
  )
)

;; Validation Functions

;; Validate checksum format
(define-read-only (is-valid-checksum (evidence-checksum (buff 32)))
  (and 
    (> (len evidence-checksum) u0)
    (is-eq (len evidence-checksum) u32)
  )
)

;; Get journalist metrics
(define-read-only (get-journalist-metrics (journalist principal))
  {
    evidence-anchored: (get-journalist-count journalist),
    total-fees-paid: (* (get-journalist-count journalist) (var-get anchoring-cost))
  }
)