;; title: this-will-definitely-work-narrator-it-didnt
;; version: 1.0.0
;; summary: Archives commits pushed at ungodly hours with overconfident messages
;; description: Tracks 2 AM commits that inevitably need fixes the next morning

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-commit-not-found (err u101))
(define-constant err-invalid-timestamp (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-hour (err u104))
(define-constant err-unauthorized (err u105))

;; Threshold for "ungodly hours" (23:00 = 11 PM)
(define-constant ungodly-hour-threshold u23)

;; Data Variables
(define-data-var total-commits uint u0)
(define-data-var total-fixes uint u0)
(define-data-var highest-regret-score uint u0)

;; Data Maps
(define-map late-night-commits
  { commit-id: uint }
  {
    developer: principal,
    commit-message: (string-ascii 256),
    commit-timestamp: uint,
    hour-of-commit: uint,
    lines-changed: uint,
    is-fixed: bool,
    fix-timestamp: uint,
    fix-commit-id: uint,
    regret-score: uint
  }
)

(define-map developer-stats
  { developer: principal }
  {
    total-late-commits: uint,
    total-fixes-needed: uint,
    average-regret-score: uint,
    worst-commit-id: uint
  }
)

(define-map commit-messages
  { message-hash: (buff 32) }
  {
    frequency: uint,
    last-used: uint
  }
)

;; Private Functions
(define-private (calculate-regret-score (hour uint) (lines-changed uint) (hours-to-fix uint))
  (let
    (
      (hour-multiplier (if (>= hour u2) (if (<= hour u4) u3 u2) u1))
      (line-factor (/ lines-changed u10))
      (time-factor (if (< hours-to-fix u6) u3 u1))
    )
    (* (* hour-multiplier line-factor) time-factor)
  )
)

(define-private (is-ungodly-hour (hour uint))
  (or (>= hour ungodly-hour-threshold) (<= hour u4))
)

(define-private (get-hours-difference (timestamp1 uint) (timestamp2 uint))
  (/ (if (> timestamp2 timestamp1)
       (- timestamp2 timestamp1)
       (- timestamp1 timestamp2)) u3600)
)

;; Public Functions
(define-public (record-late-night-commit 
  (commit-message (string-ascii 256))
  (commit-timestamp uint)
  (hour-of-commit uint)
  (lines-changed uint))
  (let
    (
      (commit-id (+ (var-get total-commits) u1))
      (message-hash (keccak256 (unwrap-panic (to-consensus-buff? commit-message))))
    )
    (asserts! (is-ungodly-hour hour-of-commit) err-invalid-hour)
    (asserts! (< hour-of-commit u24) err-invalid-timestamp)
    (asserts! (is-none (map-get? late-night-commits { commit-id: commit-id })) err-already-exists)
    
    ;; Record the commit
    (map-set late-night-commits
      { commit-id: commit-id }
      {
        developer: tx-sender,
        commit-message: commit-message,
        commit-timestamp: commit-timestamp,
        hour-of-commit: hour-of-commit,
        lines-changed: lines-changed,
        is-fixed: false,
        fix-timestamp: u0,
        fix-commit-id: u0,
        regret-score: u0
      }
    )
    
    ;; Update message frequency
    (match (map-get? commit-messages { message-hash: message-hash })
      msg-data (map-set commit-messages
                  { message-hash: message-hash }
                  {
                    frequency: (+ (get frequency msg-data) u1),
                    last-used: commit-timestamp
                  })
      (map-set commit-messages
        { message-hash: message-hash }
        { frequency: u1, last-used: commit-timestamp })
    )
    
    ;; Update developer stats
    (match (map-get? developer-stats { developer: tx-sender })
      stats (map-set developer-stats
              { developer: tx-sender }
              {
                total-late-commits: (+ (get total-late-commits stats) u1),
                total-fixes-needed: (get total-fixes-needed stats),
                average-regret-score: (get average-regret-score stats),
                worst-commit-id: (get worst-commit-id stats)
              })
      (map-set developer-stats
        { developer: tx-sender }
        {
          total-late-commits: u1,
          total-fixes-needed: u0,
          average-regret-score: u0,
          worst-commit-id: u0
        })
    )
    
    (var-set total-commits commit-id)
    (ok commit-id)
  )
)

(define-public (record-fix
  (original-commit-id uint)
  (fix-timestamp uint)
  (fix-commit-id uint))
  (let
    (
      (commit-data (unwrap! (map-get? late-night-commits { commit-id: original-commit-id }) err-commit-not-found))
      (hours-to-fix (get-hours-difference (get commit-timestamp commit-data) fix-timestamp))
      (regret-score (calculate-regret-score 
                      (get hour-of-commit commit-data)
                      (get lines-changed commit-data)
                      hours-to-fix))
    )
    (asserts! (is-eq (get developer commit-data) tx-sender) err-unauthorized)
    (asserts! (not (get is-fixed commit-data)) err-already-exists)
    
    ;; Update commit with fix information
    (map-set late-night-commits
      { commit-id: original-commit-id }
      (merge commit-data {
        is-fixed: true,
        fix-timestamp: fix-timestamp,
        fix-commit-id: fix-commit-id,
        regret-score: regret-score
      })
    )
    
    ;; Update developer stats
    (match (map-get? developer-stats { developer: tx-sender })
      stats (map-set developer-stats
              { developer: tx-sender }
              {
                total-late-commits: (get total-late-commits stats),
                total-fixes-needed: (+ (get total-fixes-needed stats) u1),
                average-regret-score: (/ (+ (* (get average-regret-score stats) (get total-fixes-needed stats)) regret-score)
                                        (+ (get total-fixes-needed stats) u1)),
                worst-commit-id: (if (> regret-score (get average-regret-score stats)) 
                                   original-commit-id 
                                   (get worst-commit-id stats))
              })
      (map-set developer-stats
        { developer: tx-sender }
        { total-late-commits: u0, total-fixes-needed: u1, average-regret-score: regret-score, worst-commit-id: original-commit-id })
    )
    
    (var-set total-fixes (+ (var-get total-fixes) u1))
    (if (> regret-score (var-get highest-regret-score))
      (var-set highest-regret-score regret-score)
      true
    )
    
    (ok regret-score)
  )
)

;; Read-only Functions
(define-read-only (get-commit-details (commit-id uint))
  (map-get? late-night-commits { commit-id: commit-id })
)

(define-read-only (get-developer-stats (developer principal))
  (map-get? developer-stats { developer: developer })
)

(define-read-only (get-total-commits)
  (ok (var-get total-commits))
)

(define-read-only (get-total-fixes)
  (ok (var-get total-fixes))
)

(define-read-only (get-highest-regret-score)
  (ok (var-get highest-regret-score))
)

(define-read-only (get-message-frequency (message (string-ascii 256)))
  (let
    (
      (message-hash (keccak256 (unwrap-panic (to-consensus-buff? message))))
    )
    (map-get? commit-messages { message-hash: message-hash })
  )
)

(define-read-only (calculate-shame-level (developer principal))
  (match (map-get? developer-stats { developer: developer })
    stats (ok (/ (* (get total-fixes-needed stats) u100) 
               (if (> (get total-late-commits stats) u0) 
                 (get total-late-commits stats) 
                 u1)))
    (ok u0)
  )
)

