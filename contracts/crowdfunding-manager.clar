;; Real Estate Crowdfunding Platform
;; Manages deal sourcing, investor verification, capital raise management, and distribution processing

(define-constant contract-owner tx-sender)
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-not-verified (err u104))

(define-data-var deal-id-nonce uint u0)

(define-map deals
  { deal-id: uint }
  {
    operator: principal,
    property-name: (string-ascii 100),
    property-type: (string-ascii 50),
    target-raise: uint,
    raised-amount: uint,
    min-investment: uint,
    status: (string-ascii 20),
    launch-date: uint,
    close-date: (optional uint)
  }
)

(define-map investor-verification
  { investor: principal }
  {
    verified: bool,
    verification-date: uint,
    accreditation-status: (string-ascii 50),
    kyc-completed: bool
  }
)

(define-map investments
  { deal-id: uint, investor: principal }
  {
    amount: uint,
    investment-date: uint,
    equity-percentage: uint
  }
)

(define-map distributions
  { deal-id: uint, distribution-id: uint }
  {
    distribution-type: (string-ascii 50),
    total-amount: uint,
    distribution-date: uint,
    per-share-amount: uint
  }
)

(define-public (create-deal (property (string-ascii 100)) (property-type (string-ascii 50)) (target uint) (min-invest uint))
  (let
    (
      (new-deal-id (+ (var-get deal-id-nonce) u1))
    )
    (map-set deals
      { deal-id: new-deal-id }
      {
        operator: tx-sender,
        property-name: property,
        property-type: property-type,
        target-raise: target,
        raised-amount: u0,
        min-investment: min-invest,
        status: "active",
        launch-date: burn-block-height,
        close-date: none
      }
    )
    (var-set deal-id-nonce new-deal-id)
    (ok new-deal-id)
  )
)

(define-public (verify-investor (investor principal) (accreditation (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (map-set investor-verification
      { investor: investor }
      {
        verified: true,
        verification-date: burn-block-height,
        accreditation-status: accreditation,
        kyc-completed: true
      }
    )
    (ok true)
  )
)

(define-public (invest-in-deal (deal-id uint) (amount uint))
  (let
    (
      (deal (unwrap! (map-get? deals { deal-id: deal-id }) err-not-found))
      (verification (unwrap! (map-get? investor-verification { investor: tx-sender }) err-not-verified))
      (equity-pct (/ (* amount u10000) (get target-raise deal)))
    )
    (asserts! (get verified verification) err-not-verified)
    (asserts! (is-eq (get status deal) "active") err-invalid-status)
    (asserts! (>= amount (get min-investment deal)) err-invalid-status)
    (map-set investments
      { deal-id: deal-id, investor: tx-sender }
      {
        amount: amount,
        investment-date: burn-block-height,
        equity-percentage: equity-pct
      }
    )
    (map-set deals
      { deal-id: deal-id }
      (merge deal { raised-amount: (+ (get raised-amount deal) amount) })
    )
    (ok true)
  )
)

(define-public (close-deal (deal-id uint))
  (let
    (
      (deal (unwrap! (map-get? deals { deal-id: deal-id }) err-not-found))
    )
    (asserts! (is-eq (get operator deal) tx-sender) err-unauthorized)
    (map-set deals
      { deal-id: deal-id }
      (merge deal {
        status: "closed",
        close-date: (some burn-block-height)
      })
    )
    (ok true)
  )
)

(define-public (process-distribution (deal-id uint) (distribution-id uint) (dist-type (string-ascii 50)) (total uint) (per-share uint))
  (let
    (
      (deal (unwrap! (map-get? deals { deal-id: deal-id }) err-not-found))
    )
    (asserts! (is-eq (get operator deal) tx-sender) err-unauthorized)
    (map-set distributions
      { deal-id: deal-id, distribution-id: distribution-id }
      {
        distribution-type: dist-type,
        total-amount: total,
        distribution-date: burn-block-height,
        per-share-amount: per-share
      }
    )
    (ok true)
  )
)

(define-read-only (get-deal (deal-id uint))
  (ok (map-get? deals { deal-id: deal-id }))
)

(define-read-only (get-investor-verification (investor principal))
  (ok (map-get? investor-verification { investor: investor }))
)

(define-read-only (get-investment (deal-id uint) (investor principal))
  (ok (map-get? investments { deal-id: deal-id, investor: investor }))
)

(define-read-only (get-distribution (deal-id uint) (distribution-id uint))
  (ok (map-get? distributions { deal-id: deal-id, distribution-id: distribution-id }))
)

