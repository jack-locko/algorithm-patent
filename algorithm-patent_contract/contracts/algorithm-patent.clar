
;; title: algorithm-patent
;; version: 1.0.0
;; summary: IP registry smart contract for algorithm and mathematical formula intellectual property
;; description: This contract allows users to register, transfer, and manage intellectual property rights for algorithms and mathematical formulas

;; Error constants
(define-constant err-not-authorized (err u1001))
(define-constant err-patent-not-found (err u1002))
(define-constant err-patent-already-exists (err u1003))
(define-constant err-invalid-patent-id (err u1004))
(define-constant err-patent-expired (err u1005))
(define-constant err-invalid-duration (err u1006))

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant max-patent-duration u525600) ;; ~1 year in blocks (assuming ~10 minute block times)
(define-constant min-patent-duration u1440) ;; ~1 day in blocks

;; Data variables
(define-data-var next-patent-id uint u1)
(define-data-var registration-fee uint u1000000) ;; 1 STX in microSTX

;; Data structures
(define-map patents
  uint ;; patent-id
  {
    owner: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    algorithm-hash: (buff 32),
    category: (string-ascii 50),
    registration-block: uint,
    expiry-block: uint,
    is-active: bool
  }
)

(define-map patent-transfers
  uint ;; patent-id
  {
    from: principal,
    to: principal,
    transfer-block: uint
  }
)

(define-map owner-patents
  principal ;; owner
  (list 100 uint) ;; list of patent-ids
)

;; Public functions

;; Register a new algorithm patent
(define-public (register-patent
  (title (string-ascii 100))
  (description (string-ascii 500))
  (algorithm-hash (buff 32))
  (category (string-ascii 50))
  (duration uint))
  (let ((patent-id (var-get next-patent-id))
        (current-block block-height)
        (fee (var-get registration-fee)))
    (asserts! (and (>= duration min-patent-duration) (<= duration max-patent-duration)) err-invalid-duration)
    (asserts! (is-none (map-get? patents patent-id)) err-patent-already-exists)

    ;; Transfer registration fee to contract
    (try! (stx-transfer? fee tx-sender (as-contract tx-sender)))

    ;; Register the patent
    (map-set patents patent-id {
      owner: tx-sender,
      title: title,
      description: description,
      algorithm-hash: algorithm-hash,
      category: category,
      registration-block: current-block,
      expiry-block: (+ current-block duration),
      is-active: true
    })

    ;; Update owner's patent list
    (let ((current-patents (default-to (list) (map-get? owner-patents tx-sender))))
      (map-set owner-patents tx-sender (unwrap! (as-max-len? (append current-patents patent-id) u100) err-invalid-patent-id)))

    ;; Increment next patent ID
    (var-set next-patent-id (+ patent-id u1))

    (ok patent-id)))

;; Transfer patent ownership
(define-public (transfer-patent (patent-id uint) (new-owner principal))
  (let ((patent (unwrap! (map-get? patents patent-id) err-patent-not-found)))
    (asserts! (is-eq (get owner patent) tx-sender) err-not-authorized)
    (asserts! (get is-active patent) err-patent-expired)
    (asserts! (< block-height (get expiry-block patent)) err-patent-expired)

    ;; Update patent ownership
    (map-set patents patent-id (merge patent { owner: new-owner }))

    ;; Record transfer
    (map-set patent-transfers patent-id {
      from: tx-sender,
      to: new-owner,
      transfer-block: block-height
    })

    ;; Update owner patent lists
    (let ((old-owner-patents (default-to (list) (map-get? owner-patents tx-sender)))
          (new-owner-patents (default-to (list) (map-get? owner-patents new-owner))))
      (map-set owner-patents tx-sender (filter remove-patent-id old-owner-patents))
      (map-set owner-patents new-owner (unwrap! (as-max-len? (append new-owner-patents patent-id) u100) err-invalid-patent-id)))

    (ok true)))

;; Deactivate/expire a patent (only owner can do this)
(define-public (deactivate-patent (patent-id uint))
  (let ((patent (unwrap! (map-get? patents patent-id) err-patent-not-found)))
    (asserts! (is-eq (get owner patent) tx-sender) err-not-authorized)

    (map-set patents patent-id (merge patent { is-active: false }))
    (ok true)))

;; Admin function to update registration fee (only contract owner)
(define-public (set-registration-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (var-set registration-fee new-fee)
    (ok true)))

;; Read-only functions

;; Get patent details
(define-read-only (get-patent (patent-id uint))
  (map-get? patents patent-id))

;; Get patent transfer history
(define-read-only (get-patent-transfer (patent-id uint))
  (map-get? patent-transfers patent-id))

;; Get patents owned by a principal
(define-read-only (get-owner-patents (owner principal))
  (map-get? owner-patents owner))

;; Check if patent is valid and active
(define-read-only (is-patent-valid (patent-id uint))
  (match (map-get? patents patent-id)
    patent (and
             (get is-active patent)
             (< block-height (get expiry-block patent)))
    false))

;; Get current registration fee
(define-read-only (get-registration-fee)
  (var-get registration-fee))

;; Get next available patent ID
(define-read-only (get-next-patent-id)
  (var-get next-patent-id))

;; Check if algorithm hash already exists
(define-read-only (is-algorithm-hash-unique (algorithm-hash (buff 32)))
  (is-none (fold check-hash-uniqueness (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) (some true))))

;; Get patent by algorithm hash
(define-read-only (get-patent-by-hash (algorithm-hash (buff 32)))
  (fold find-patent-by-hash (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) none))

;; Private functions

;; Helper function to remove patent ID from list
(define-private (remove-patent-id (patent-id uint))
  (not (is-eq patent-id patent-id)))

;; Helper function to check hash uniqueness
(define-private (check-hash-uniqueness (patent-id uint) (is-unique (optional bool)))
  (match is-unique
    unique-status (if unique-status
                    (match (map-get? patents patent-id)
                      patent none
                      (some true))
                    none)
    none))

;; Helper function to find patent by hash
(define-private (find-patent-by-hash (patent-id uint) (found-patent (optional uint)))
  (match found-patent
    found found-patent
    (match (map-get? patents patent-id)
      patent (some patent-id)
      found-patent)))

