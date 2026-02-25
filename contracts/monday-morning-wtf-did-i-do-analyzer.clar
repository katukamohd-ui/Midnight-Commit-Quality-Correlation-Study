;; title: monday-morning-wtf-did-i-do-analyzer
;; version: 1.0.0
;; summary: Quantifies weekend coding session regret levels
;; description: Measures time between weekend commits and Monday morning reverts with regret scoring

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-session-not-found (err u201))
(define-constant err-invalid-day (err u202))
(define-constant err-already-closed (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-invalid-lines (err u205))

;; Day of week constants (0 = Sunday, 6 = Saturday)
(define-constant monday u1)
(define-constant saturday u6)
(define-constant sunday u0)

;; Regret phrase constants
(define-constant max-regret-phrases u10)

;; Data Variables
(define-data-var total-sessions uint u0)
(define-data-var total-reverted-sessions uint u0)
(define-data-var highest-regret-level uint u0)
(define-data-var total-lines-reverted uint u0)

;; Data Maps
(define-map weekend-coding-sessions
  { session-id: uint }
  {
    developer: principal,
    start-timestamp: uint,
    end-timestamp: uint,
    day-of-week: uint,
    total-commits: uint,
    lines-added: uint,
    lines-removed: uint,
    was-reverted: bool,
    revert-timestamp: uint,
    lines-reverted: uint,
    regret-level: uint,
    regret-phrase-count: uint
  }
)

(define-map developer-regret-stats
  { developer: principal }
  {
    total-weekend-sessions: uint,
    total-reverts: uint,
    cumulative-regret: uint,
    worst-session-id: uint,
    total-wasted-hours: uint
  }
)

(define-map regret-phrases
  { phrase-id: uint }
  {
    phrase-text: (string-ascii 128),
    usage-count: uint,
    average-regret-level: uint
  }
)

(define-map session-regret-phrases
  { session-id: uint, phrase-index: uint }
  { phrase-id: uint }
)

;; Private Functions
(define-private (is-weekend (day uint))
  (or (is-eq day saturday) (is-eq day sunday))
)

(define-private (is-monday (day uint))
  (is-eq day monday)
)

(define-private (calculate-hours-difference (timestamp1 uint) (timestamp2 uint))
  (/ (if (> timestamp2 timestamp1)
       (- timestamp2 timestamp1)
       (- timestamp1 timestamp2)) u3600)
)

(define-private (calculate-regret-level 
  (lines-added uint)
  (lines-reverted uint)
  (hours-elapsed uint)
  (phrase-count uint))
  (let
    (
      (revert-ratio (if (> lines-added u0) 
                      (/ (* lines-reverted u100) lines-added)
                      u0))
      (time-penalty (if (< hours-elapsed u12) u50 u10))
      (phrase-multiplier (+ u10 (* phrase-count u5)))
    )
    (/ (* (+ revert-ratio time-penalty) phrase-multiplier) u10)
  )
)

(define-private (calculate-productivity-score
  (lines-added uint)
  (lines-reverted uint)
  (hours-worked uint))
  (let
    (
      (net-lines (if (> lines-added lines-reverted)
                   (- lines-added lines-reverted)
                   u0))
      (hours-factor (if (> hours-worked u0) hours-worked u1))
    )
    (/ net-lines hours-factor)
  )
)

;; Public Functions
(define-public (start-weekend-session
  (start-timestamp uint)
  (day-of-week uint))
  (let
    (
      (session-id (+ (var-get total-sessions) u1))
    )
    (asserts! (is-weekend day-of-week) err-invalid-day)
    
    (map-set weekend-coding-sessions
      { session-id: session-id }
      {
        developer: tx-sender,
        start-timestamp: start-timestamp,
        end-timestamp: u0,
        day-of-week: day-of-week,
        total-commits: u0,
        lines-added: u0,
        lines-removed: u0,
        was-reverted: false,
        revert-timestamp: u0,
        lines-reverted: u0,
        regret-level: u0,
        regret-phrase-count: u0
      }
    )
    
    (var-set total-sessions session-id)
    (ok session-id)
  )
)

(define-public (update-session-work
  (session-id uint)
  (commits uint)
  (lines-added uint)
  (lines-removed uint))
  (let
    (
      (session (unwrap! (map-get? weekend-coding-sessions { session-id: session-id }) err-session-not-found))
    )
    (asserts! (is-eq (get developer session) tx-sender) err-unauthorized)
    (asserts! (not (get was-reverted session)) err-already-closed)
    
    (map-set weekend-coding-sessions
      { session-id: session-id }
      (merge session {
        total-commits: (+ (get total-commits session) commits),
        lines-added: (+ (get lines-added session) lines-added),
        lines-removed: (+ (get lines-removed session) lines-removed)
      })
    )
    
    (ok true)
  )
)

(define-public (close-session
  (session-id uint)
  (end-timestamp uint))
  (let
    (
      (session (unwrap! (map-get? weekend-coding-sessions { session-id: session-id }) err-session-not-found))
    )
    (asserts! (is-eq (get developer session) tx-sender) err-unauthorized)
    (asserts! (is-eq (get end-timestamp session) u0) err-already-closed)
    
    (map-set weekend-coding-sessions
      { session-id: session-id }
      (merge session { end-timestamp: end-timestamp })
    )
    
    ;; Update developer stats
    (match (map-get? developer-regret-stats { developer: tx-sender })
      stats (map-set developer-regret-stats
              { developer: tx-sender }
              {
                total-weekend-sessions: (+ (get total-weekend-sessions stats) u1),
                total-reverts: (get total-reverts stats),
                cumulative-regret: (get cumulative-regret stats),
                worst-session-id: (get worst-session-id stats),
                total-wasted-hours: (get total-wasted-hours stats)
              })
      (map-set developer-regret-stats
        { developer: tx-sender }
        {
          total-weekend-sessions: u1,
          total-reverts: u0,
          cumulative-regret: u0,
          worst-session-id: u0,
          total-wasted-hours: u0
        })
    )
    
    (ok true)
  )
)

(define-public (record-monday-morning-revert
  (session-id uint)
  (revert-timestamp uint)
  (lines-reverted uint)
  (regret-phrase-count uint))
  (let
    (
      (session (unwrap! (map-get? weekend-coding-sessions { session-id: session-id }) err-session-not-found))
      (hours-elapsed (calculate-hours-difference (get end-timestamp session) revert-timestamp))
      (regret-level (calculate-regret-level
                      (get lines-added session)
                      lines-reverted
                      hours-elapsed
                      regret-phrase-count))
    )
    (asserts! (is-eq (get developer session) tx-sender) err-unauthorized)
    (asserts! (not (get was-reverted session)) err-already-closed)
    (asserts! (<= lines-reverted (get lines-added session)) err-invalid-lines)
    
    ;; Update session with revert information
    (map-set weekend-coding-sessions
      { session-id: session-id }
      (merge session {
        was-reverted: true,
        revert-timestamp: revert-timestamp,
        lines-reverted: lines-reverted,
        regret-level: regret-level,
        regret-phrase-count: regret-phrase-count
      })
    )
    
    ;; Update developer stats
    (match (map-get? developer-regret-stats { developer: tx-sender })
      stats (let
              (
                (new-cumulative (+ (get cumulative-regret stats) regret-level))
                (new-reverts (+ (get total-reverts stats) u1))
              )
              (map-set developer-regret-stats
                { developer: tx-sender }
                {
                  total-weekend-sessions: (get total-weekend-sessions stats),
                  total-reverts: new-reverts,
                  cumulative-regret: new-cumulative,
                  worst-session-id: (if (> regret-level (get cumulative-regret stats))
                                      session-id
                                      (get worst-session-id stats)),
                  total-wasted-hours: (+ (get total-wasted-hours stats) hours-elapsed)
                }))
      (map-set developer-regret-stats
        { developer: tx-sender }
        {
          total-weekend-sessions: u0,
          total-reverts: u1,
          cumulative-regret: regret-level,
          worst-session-id: session-id,
          total-wasted-hours: hours-elapsed
        })
    )
    
    (var-set total-reverted-sessions (+ (var-get total-reverted-sessions) u1))
    (var-set total-lines-reverted (+ (var-get total-lines-reverted) lines-reverted))
    
    (if (> regret-level (var-get highest-regret-level))
      (var-set highest-regret-level regret-level)
      true
    )
    
    (ok regret-level)
  )
)

(define-public (add-regret-phrase
  (phrase (string-ascii 128)))
  (let
    (
      (phrase-id (+ (var-get total-sessions) u1))
    )
    (map-set regret-phrases
      { phrase-id: phrase-id }
      {
        phrase-text: phrase,
        usage-count: u1,
        average-regret-level: u0
      }
    )
    (ok phrase-id)
  )
)

;; Read-only Functions
(define-read-only (get-session-details (session-id uint))
  (map-get? weekend-coding-sessions { session-id: session-id })
)

(define-read-only (get-developer-regret-stats (developer principal))
  (map-get? developer-regret-stats { developer: developer })
)

(define-read-only (get-total-sessions)
  (ok (var-get total-sessions))
)

(define-read-only (get-total-reverted-sessions)
  (ok (var-get total-reverted-sessions))
)

(define-read-only (get-revert-rate)
  (let
    (
      (total (var-get total-sessions))
      (reverted (var-get total-reverted-sessions))
    )
    (if (> total u0)
      (ok (/ (* reverted u100) total))
      (ok u0)
    )
  )
)

(define-read-only (get-highest-regret-level)
  (ok (var-get highest-regret-level))
)

(define-read-only (get-total-lines-reverted)
  (ok (var-get total-lines-reverted))
)

(define-read-only (calculate-developer-shame-index (developer principal))
  (match (map-get? developer-regret-stats { developer: developer })
    stats (ok (/ (+ (get cumulative-regret stats) (get total-wasted-hours stats)) 
               (if (> (get total-weekend-sessions stats) u0)
                 (get total-weekend-sessions stats)
                 u1)))
    (ok u0)
  )
)

(define-read-only (get-session-productivity (session-id uint))
  (match (map-get? weekend-coding-sessions { session-id: session-id })
    session (let
              (
                (hours-worked (calculate-hours-difference 
                              (get start-timestamp session) 
                              (get end-timestamp session)))
              )
              (ok (calculate-productivity-score
                   (get lines-added session)
                   (get lines-reverted session)
                   hours-worked)))
    (ok u0)
  )
)

