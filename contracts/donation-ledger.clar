;; Church Donation Ledger Smart Contract
;; A transparent system for tracking religious organization donations and expenditures

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-admin (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-insufficient-funds (err u103))
(define-constant err-invalid-category (err u104))
(define-constant err-donation-not-found (err u105))
(define-constant err-expense-not-found (err u106))
(define-constant err-budget-exceeded (err u107))
(define-constant err-already-admin (err u108))
(define-constant err-not-found (err u109))
(define-constant err-invalid-period (err u110))

;; Fund Categories
(define-constant category-general u1)
(define-constant category-building u2)
(define-constant category-missions u3)
(define-constant category-salaries u4)
(define-constant category-youth u5)
(define-constant category-community u6)
(define-constant category-emergency u7)
(define-constant category-special u8)

;; Data Variables
(define-data-var donation-counter uint u0)
(define-data-var expense-counter uint u0)
(define-data-var total-donations uint u0)
(define-data-var total-expenses uint u0)

;; Data Maps
(define-map administrators principal bool)

(define-map donations
  uint
  {
    donor: principal,
    amount: uint,
    category: uint,
    purpose: (string-ascii 256),
    timestamp: uint,
    anonymous: bool
  }
)

(define-map expenses
  uint
  {
    amount: uint,
    category: uint,
    description: (string-ascii 512),
    recipient: (string-ascii 128),
    approved-by: principal,
    timestamp: uint
  }
)

(define-map category-balances
  uint
  uint
)

(define-map category-budgets
  uint
  uint
)

(define-map donor-totals
  principal
  uint
)

(define-map donor-donation-count
  principal
  uint
)

(define-map monthly-donation-totals
  { year: uint, month: uint }
  uint
)

(define-map monthly-expense-totals
  { year: uint, month: uint }
  uint
)

(define-map category-monthly-expenses
  { category: uint, year: uint, month: uint }
  uint
)

;; Initialize contract owner as administrator
(map-set administrators contract-owner true)

;; Private Functions
(define-private (is-valid-category (category uint))
  (and (>= category u1) (<= category u8))
)

(define-private (get-current-balance (category uint))
  (default-to u0 (map-get? category-balances category))
)

(define-private (get-category-budget (category uint))
  (default-to u0 (map-get? category-budgets category))
)

(define-private (update-monthly-donation-stats (amount uint) (year uint) (month uint))
  (let
    (
      (current-total (default-to u0 (map-get? monthly-donation-totals { year: year, month: month })))
    )
    (map-set monthly-donation-totals
      { year: year, month: month }
      (+ current-total amount)
    )
  )
)

(define-private (update-monthly-expense-stats (amount uint) (category uint) (year uint) (month uint))
  (let
    (
      (current-total (default-to u0 (map-get? monthly-expense-totals { year: year, month: month })))
      (current-category-total (default-to u0 (map-get? category-monthly-expenses { category: category, year: year, month: month })))
    )
    (map-set monthly-expense-totals
      { year: year, month: month }
      (+ current-total amount)
    )
    (map-set category-monthly-expenses
      { category: category, year: year, month: month }
      (+ current-category-total amount)
    )
  )
)

;; Read-Only Functions
(define-read-only (is-administrator (account principal))
  (default-to false (map-get? administrators account))
)

(define-read-only (get-donation-details (donation-id uint))
  (map-get? donations donation-id)
)

(define-read-only (get-expense-details (expense-id uint))
  (map-get? expenses expense-id)
)

(define-read-only (get-category-balance (category uint))
  (ok (get-current-balance category))
)

(define-read-only (get-total-donations-amount)
  (ok (var-get total-donations))
)

(define-read-only (get-total-expenses-amount)
  (ok (var-get total-expenses))
)

(define-read-only (get-donor-total (donor principal))
  (ok (default-to u0 (map-get? donor-totals donor)))
)

(define-read-only (get-donor-donation-count (donor principal))
  (ok (default-to u0 (map-get? donor-donation-count donor)))
)

(define-read-only (get-donation-count)
  (ok (var-get donation-counter))
)

(define-read-only (get-expense-count)
  (ok (var-get expense-counter))
)

(define-read-only (get-monthly-donations (year uint) (month uint))
  (ok (default-to u0 (map-get? monthly-donation-totals { year: year, month: month })))
)

(define-read-only (get-monthly-expenses (year uint) (month uint))
  (ok (default-to u0 (map-get? monthly-expense-totals { year: year, month: month })))
)

(define-read-only (get-category-monthly-expenses (category uint) (year uint) (month uint))
  (ok (default-to u0 (map-get? category-monthly-expenses { category: category, year: year, month: month })))
)

(define-read-only (get-budget-remaining (category uint))
  (let
    (
      (budget (get-category-budget category))
      (balance (get-current-balance category))
    )
    (ok (if (>= balance budget) u0 (- budget balance)))
  )
)

(define-read-only (get-net-balance)
  (ok (- (var-get total-donations) (var-get total-expenses)))
)

;; Public Functions
(define-public (add-administrator (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-administrator new-admin)) err-already-admin)
    (ok (map-set administrators new-admin true))
  )
)

(define-public (remove-administrator (admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq admin contract-owner)) err-owner-only)
    (ok (map-delete administrators admin))
  )
)

(define-public (set-category-budget (category uint) (budget uint))
  (begin
    (asserts! (is-administrator tx-sender) err-not-admin)
    (asserts! (is-valid-category category) err-invalid-category)
    (ok (map-set category-budgets category budget))
  )
)

(define-public (donate (amount uint) (category uint) (purpose (string-ascii 256)) (anonymous bool))
  (let
    (
      (donation-id (+ (var-get donation-counter) u1))
      (current-donor-total (default-to u0 (map-get? donor-totals tx-sender)))
      (current-donor-count (default-to u0 (map-get? donor-donation-count tx-sender)))
      (current-category-balance (get-current-balance category))
      (current-block stacks-block-height)
      (year (/ current-block u52560))
      (month (/ (mod current-block u52560) u4380))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (is-valid-category category) err-invalid-category)
    
    (map-set donations donation-id
      {
        donor: tx-sender,
        amount: amount,
        category: category,
        purpose: purpose,
        timestamp: current-block,
        anonymous: anonymous
      }
    )
    
    (var-set donation-counter donation-id)
    (var-set total-donations (+ (var-get total-donations) amount))
    (map-set category-balances category (+ current-category-balance amount))
    (map-set donor-totals tx-sender (+ current-donor-total amount))
    (map-set donor-donation-count tx-sender (+ current-donor-count u1))
    (update-monthly-donation-stats amount year month)
    
    (ok donation-id)
  )
)

(define-public (record-expense (amount uint) (category uint) (description (string-ascii 512)) (recipient (string-ascii 128)))
  (let
    (
      (expense-id (+ (var-get expense-counter) u1))
      (current-category-balance (get-current-balance category))
      (category-budget (get-category-budget category))
      (current-block stacks-block-height)
      (year (/ current-block u52560))
      (month (/ (mod current-block u52560) u4380))
    )
    (asserts! (is-administrator tx-sender) err-not-admin)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (is-valid-category category) err-invalid-category)
    (asserts! (>= current-category-balance amount) err-insufficient-funds)
    
    (map-set expenses expense-id
      {
        amount: amount,
        category: category,
        description: description,
        recipient: recipient,
        approved-by: tx-sender,
        timestamp: current-block
      }
    )
    
    (var-set expense-counter expense-id)
    (var-set total-expenses (+ (var-get total-expenses) amount))
    (map-set category-balances category (- current-category-balance amount))
    (update-monthly-expense-stats amount category year month)
    
    (ok expense-id)
  )
)

(define-public (transfer-between-categories (from-category uint) (to-category uint) (amount uint))
  (let
    (
      (from-balance (get-current-balance from-category))
      (to-balance (get-current-balance to-category))
    )
    (asserts! (is-administrator tx-sender) err-not-admin)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (is-valid-category from-category) err-invalid-category)
    (asserts! (is-valid-category to-category) err-invalid-category)
    (asserts! (>= from-balance amount) err-insufficient-funds)
    
    (map-set category-balances from-category (- from-balance amount))
    (map-set category-balances to-category (+ to-balance amount))
    
    (ok true)
  )
)

