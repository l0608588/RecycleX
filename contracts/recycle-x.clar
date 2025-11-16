;; RecycleX - Smart Waste Collection Incentive System
;; A blockchain-based platform to reward verified recycling events

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-not-registered (err u103))
(define-constant err-invalid-weight (err u104))
(define-constant err-invalid-material (err u105))
(define-constant err-collection-point-not-found (err u106))
(define-constant err-insufficient-balance (err u107))
(define-constant err-contract-paused (err u108))
(define-constant err-invalid-amount (err u109))
(define-constant err-collection-point-inactive (err u110))
(define-constant err-user-inactive (err u111))

;; Material type constants
(define-constant material-plastic u1)
(define-constant material-paper u2)
(define-constant material-glass u3)
(define-constant material-metal u4)
(define-constant material-organic u5)

;; Reward rate: base tokens per kg
(define-data-var base-reward-rate uint u10)

;; Contract state
(define-data-var contract-paused bool false)
(define-data-var total-users uint u0)
(define-data-var total-collection-points uint u0)
(define-data-var total-recycling-events uint u0)
(define-data-var total-tokens-distributed uint u0)
(define-data-var total-weight-recycled uint u0)

;; Data Maps

;; User data structure
(define-map users
  principal
  {
    total-events: uint,
    total-weight: uint,
    total-tokens-earned: uint,
    total-tokens-redeemed: uint,
    registered-at: uint,
    is-active: bool
  }
)

;; User token balances
(define-map user-balances principal uint)

;; Authorized operators
(define-map operators principal bool)

;; Collection points
(define-map collection-points
  uint
  {
    location: (string-ascii 100),
    operator: principal,
    total-events: uint,
    total-weight: uint,
    is-active: bool,
    registered-at: uint
  }
)

;; Recycling events
(define-map recycling-events
  uint
  {
    user: principal,
    collection-point-id: uint,
    material-type: uint,
    weight: uint,
    tokens-awarded: uint,
    timestamp: uint,
    verified-by: principal
  }
)

;; Helper Functions

;; Check if caller is contract owner
(define-private (is-owner)
  (is-eq tx-sender contract-owner)
)

;; Check if caller is authorized operator
(define-private (is-operator)
  (default-to false (map-get? operators tx-sender))
)

;; Check if contract is paused
(define-private (is-paused)
  (var-get contract-paused)
)

;; Calculate reward based on material type and weight
(define-private (calculate-reward (material-type uint) (weight uint))
  (let
    (
      (base-rate (var-get base-reward-rate))
      (multiplier
        (if (is-eq material-type material-plastic) u100
        (if (is-eq material-type material-paper) u100
        (if (is-eq material-type material-glass) u150
        (if (is-eq material-type material-metal) u200
        (if (is-eq material-type material-organic) u100
        u100))))))
    )
    (/ (* (* base-rate weight) multiplier) u100)
  )
)

;; Validate material type
(define-private (is-valid-material (material-type uint))
  (or
    (is-eq material-type material-plastic)
    (or
      (is-eq material-type material-paper)
      (or
        (is-eq material-type material-glass)
        (or
          (is-eq material-type material-metal)
          (is-eq material-type material-organic)
        )
      )
    )
  )
)

;; Public Functions

;; Register a new user
(define-public (register-user)
  (let
    (
      (caller tx-sender)
      (existing-user (map-get? users caller))
    )
    (asserts! (not (is-paused)) err-contract-paused)
    (asserts! (is-none existing-user) err-already-registered)
    (map-set users caller
      {
        total-events: u0,
        total-weight: u0,
        total-tokens-earned: u0,
        total-tokens-redeemed: u0,
        registered-at: stacks-block-height,
        is-active: true
      }
    )
    (map-set user-balances caller u0)
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

;; Submit a recycling event (operator only)
(define-public (submit-recycling-event
  (user principal)
  (collection-point-id uint)
  (material-type uint)
  (weight uint)
)
  (let
    (
      (event-id (+ (var-get total-recycling-events) u1))
      (user-data (unwrap! (map-get? users user) err-not-registered))
      (collection-point (unwrap! (map-get? collection-points collection-point-id) err-collection-point-not-found))
      (tokens-to-award (calculate-reward material-type weight))
      (current-balance (default-to u0 (map-get? user-balances user)))
    )
    ;; Validations
    (asserts! (not (is-paused)) err-contract-paused)
    (asserts! (is-operator) err-not-authorized)
    (asserts! (> weight u0) err-invalid-weight)
    (asserts! (<= weight u1000) err-invalid-weight) ;; Max 1000 kg per event
    (asserts! (is-valid-material material-type) err-invalid-material)
    (asserts! (get is-active user-data) err-user-inactive)
    (asserts! (get is-active collection-point) err-collection-point-inactive)
    
    ;; Record the event
    (map-set recycling-events event-id
      {
        user: user,
        collection-point-id: collection-point-id,
        material-type: material-type,
        weight: weight,
        tokens-awarded: tokens-to-award,
        timestamp: stacks-block-height,
        verified-by: tx-sender
      }
    )
    
    ;; Update user stats
    (map-set users user
      (merge user-data
        {
          total-events: (+ (get total-events user-data) u1),
          total-weight: (+ (get total-weight user-data) weight),
          total-tokens-earned: (+ (get total-tokens-earned user-data) tokens-to-award)
        }
      )
    )
    
    ;; Update user balance
    (map-set user-balances user (+ current-balance tokens-to-award))
    
    ;; Update collection point stats
    (map-set collection-points collection-point-id
      (merge collection-point
        {
          total-events: (+ (get total-events collection-point) u1),
          total-weight: (+ (get total-weight collection-point) weight)
        }
      )
    )
    
    ;; Update global stats
    (var-set total-recycling-events event-id)
    (var-set total-tokens-distributed (+ (var-get total-tokens-distributed) tokens-to-award))
    (var-set total-weight-recycled (+ (var-get total-weight-recycled) weight))
    
    (ok event-id)
  )
)

;; Redeem tokens
(define-public (redeem-tokens (amount uint))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? users caller) err-not-registered))
      (current-balance (default-to u0 (map-get? user-balances caller)))
    )
    (asserts! (not (is-paused)) err-contract-paused)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= current-balance amount) err-insufficient-balance)
    (asserts! (get is-active user-data) err-user-inactive)
    
    ;; Update balance
    (map-set user-balances caller (- current-balance amount))
    
    ;; Update user redemption total
    (map-set users caller
      (merge user-data
        {
          total-tokens-redeemed: (+ (get total-tokens-redeemed user-data) amount)
        }
      )
    )
    
    (ok amount)
  )
)

;; Administrative Functions

;; Register a new collection point (owner only)
(define-public (register-collection-point (location (string-ascii 100)) (operator principal))
  (let
    (
      (point-id (+ (var-get total-collection-points) u1))
    )
    (asserts! (is-owner) err-owner-only)
    (map-set collection-points point-id
      {
        location: location,
        operator: operator,
        total-events: u0,
        total-weight: u0,
        is-active: true,
        registered-at: stacks-block-height
      }
    )
    (var-set total-collection-points point-id)
    (ok point-id)
  )
)

;; Add an authorized operator (owner only)
(define-public (add-operator (operator principal))
  (begin
    (asserts! (is-owner) err-owner-only)
    (map-set operators operator true)
    (ok true)
  )
)

;; Remove an operator (owner only)
(define-public (remove-operator (operator principal))
  (begin
    (asserts! (is-owner) err-owner-only)
    (map-set operators operator false)
    (ok true)
  )
)

;; Deactivate a collection point (owner only)
(define-public (deactivate-collection-point (point-id uint))
  (let
    (
      (point (unwrap! (map-get? collection-points point-id) err-collection-point-not-found))
    )
    (asserts! (is-owner) err-owner-only)
    (map-set collection-points point-id
      (merge point { is-active: false })
    )
    (ok true)
  )
)

;; Activate a collection point (owner only)
(define-public (activate-collection-point (point-id uint))
  (let
    (
      (point (unwrap! (map-get? collection-points point-id) err-collection-point-not-found))
    )
    (asserts! (is-owner) err-owner-only)
    (map-set collection-points point-id
      (merge point { is-active: true })
    )
    (ok true)
  )
)

;; Update reward rate (owner only)
(define-public (update-reward-rate (new-rate uint))
  (begin
    (asserts! (is-owner) err-owner-only)
    (asserts! (> new-rate u0) err-invalid-amount)
    (var-set base-reward-rate new-rate)
    (ok true)
  )
)

;; Pause contract (owner only)
(define-public (pause-contract)
  (begin
    (asserts! (is-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

;; Resume contract (owner only)
(define-public (resume-contract)
  (begin
    (asserts! (is-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

;; Deactivate user (owner only)
(define-public (deactivate-user (user principal))
  (let
    (
      (user-data (unwrap! (map-get? users user) err-not-registered))
    )
    (asserts! (is-owner) err-owner-only)
    (map-set users user
      (merge user-data { is-active: false })
    )
    (ok true)
  )
)

;; Activate user (owner only)
(define-public (activate-user (user principal))
  (let
    (
      (user-data (unwrap! (map-get? users user) err-not-registered))
    )
    (asserts! (is-owner) err-owner-only)
    (map-set users user
      (merge user-data { is-active: true })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? users user))
)

;; Get user balance
(define-read-only (get-user-balance (user principal))
  (ok (default-to u0 (map-get? user-balances user)))
)

;; Get collection point info
(define-read-only (get-collection-point-info (point-id uint))
  (ok (map-get? collection-points point-id))
)

;; Get recycling event details
(define-read-only (get-recycling-event (event-id uint))
  (ok (map-get? recycling-events event-id))
)

;; Check if operator is authorized
(define-read-only (is-authorized-operator (operator principal))
  (ok (default-to false (map-get? operators operator)))
)

;; Get contract stats
(define-read-only (get-contract-stats)
  (ok {
    total-users: (var-get total-users),
    total-collection-points: (var-get total-collection-points),
    total-recycling-events: (var-get total-recycling-events),
    total-tokens-distributed: (var-get total-tokens-distributed),
    total-weight-recycled: (var-get total-weight-recycled),
    base-reward-rate: (var-get base-reward-rate),
    is-paused: (var-get contract-paused)
  })
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; Get current reward rate
(define-read-only (get-reward-rate)
  (ok (var-get base-reward-rate))
)

;; Check if contract is paused
(define-read-only (get-contract-status)
  (ok (var-get contract-paused))
)

;; title: recycle-x
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

