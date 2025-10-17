(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-session-active (err u105))
(define-constant err-insufficient-balance (err u106))
(define-constant err-not-member (err u107))
(define-constant err-session-complete (err u108))

(define-data-var dao-treasury uint u0)
(define-data-var session-fee uint u1000)
(define-data-var next-mentor-id uint u1)
(define-data-var next-mentee-id uint u1)
(define-data-var next-session-id uint u1)
(define-data-var next-proposal-id uint u1)

(define-map mentors principal {
  expertise: (string-ascii 100),
  hourly-rate: uint,
  total-sessions: uint,
  rating: uint,
  is-active: bool,
  joined-at: uint,
  earnings: uint
})

(define-map mentees principal {
  interests: (string-ascii 100),
  total-sessions: uint,
  is-active: bool,
  joined-at: uint,
  spent: uint
})

(define-map mentoring-sessions uint {
  mentor: principal,
  mentee: principal,
  duration: uint,
  rate: uint,
  status: (string-ascii 20),
  created-at: uint,
  completed-at: (optional uint),
  mentor-rating: (optional uint),
  mentee-rating: (optional uint)
})

(define-map proposals uint {
  proposer: principal,
  title: (string-ascii 100),
  description: (string-ascii 500),
  votes-for: uint,
  votes-against: uint,
  status: (string-ascii 20),
  created-at: uint,
  voting-deadline: uint
})

(define-map proposal-votes {proposal-id: uint, voter: principal} {
  vote: bool,
  timestamp: uint
})

(define-map session-matches {mentor: principal, mentee: principal} {
  match-score: uint,
  created-at: uint,
  is-active: bool
})

(define-map member-reputation principal {
  total-points: uint,
  level: uint,
  last-activity: uint
})

(define-read-only (get-mentor (user principal))
  (map-get? mentors user))

(define-read-only (get-mentee (user principal))
  (map-get? mentees user))

(define-read-only (get-session (session-id uint))
  (map-get? mentoring-sessions session-id))

(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id))

(define-read-only (get-proposal-vote (proposal-id uint) (voter principal))
  (map-get? proposal-votes {proposal-id: proposal-id, voter: voter}))

(define-read-only (get-match (mentor principal) (mentee principal))
  (map-get? session-matches {mentor: mentor, mentee: mentee}))

(define-read-only (get-reputation (user principal))
  (map-get? member-reputation user))

(define-read-only (get-dao-treasury)
  (var-get dao-treasury))

(define-read-only (get-session-fee)
  (var-get session-fee))

(define-read-only (is-dao-member (user principal))
  (or (is-some (map-get? mentors user)) (is-some (map-get? mentees user))))

(define-public (register-mentor (expertise (string-ascii 100)) (hourly-rate uint))
  (let ((current-block stacks-block-height))
    (asserts! (is-none (map-get? mentors tx-sender)) err-already-exists)
    (asserts! (> hourly-rate u0) err-invalid-input)
    (asserts! (> (len expertise) u0) err-invalid-input)
    
    (map-set mentors tx-sender {
      expertise: expertise,
      hourly-rate: hourly-rate,
      total-sessions: u0,
      rating: u500,
      is-active: true,
      joined-at: current-block,
      earnings: u0
    })
    
    (map-set member-reputation tx-sender {
      total-points: u100,
      level: u1,
      last-activity: current-block
    })
    
    (var-set next-mentor-id (+ (var-get next-mentor-id) u1))
    (ok true)))

(define-public (register-mentee (interests (string-ascii 100)))
  (let ((current-block stacks-block-height))
    (asserts! (is-none (map-get? mentees tx-sender)) err-already-exists)
    (asserts! (> (len interests) u0) err-invalid-input)
    
    (map-set mentees tx-sender {
      interests: interests,
      total-sessions: u0,
      is-active: true,
      joined-at: current-block,
      spent: u0
    })
    
    (map-set member-reputation tx-sender {
      total-points: u50,
      level: u1,
      last-activity: current-block
    })
    
    (var-set next-mentee-id (+ (var-get next-mentee-id) u1))
    (ok true)))

(define-public (create-session (mentor principal) (duration uint))
  (let ((mentor-info (unwrap! (map-get? mentors mentor) err-not-found))
        (mentee-info (unwrap! (map-get? mentees tx-sender) err-not-found))
        (session-id (var-get next-session-id))
        (total-cost (* (get hourly-rate mentor-info) duration))
        (current-block stacks-block-height))
    
    (asserts! (get is-active mentor-info) err-unauthorized)
    (asserts! (get is-active mentee-info) err-unauthorized)
    (asserts! (> duration u0) err-invalid-input)
    
    (map-set mentoring-sessions session-id {
      mentor: mentor,
      mentee: tx-sender,
      duration: duration,
      rate: (get hourly-rate mentor-info),
      status: "pending",
      created-at: current-block,
      completed-at: none,
      mentor-rating: none,
      mentee-rating: none
    })
    
    (var-set next-session-id (+ session-id u1))
    (ok session-id)))

(define-public (accept-session (session-id uint))
  (let ((session (unwrap! (map-get? mentoring-sessions session-id) err-not-found)))
    (asserts! (is-eq tx-sender (get mentor session)) err-unauthorized)
    (asserts! (is-eq (get status session) "pending") err-session-active)
    
    (map-set mentoring-sessions session-id (merge session {
      status: "active"
    }))
    
    (ok true)))

(define-public (complete-session (session-id uint))
  (let ((session (unwrap! (map-get? mentoring-sessions session-id) err-not-found))
        (current-block stacks-block-height))
    
    (asserts! (or (is-eq tx-sender (get mentor session)) (is-eq tx-sender (get mentee session))) err-unauthorized)
    (asserts! (is-eq (get status session) "active") err-invalid-input)
    
    (map-set mentoring-sessions session-id (merge session {
      status: "completed",
      completed-at: (some current-block)
    }))
    
    (let ((mentor-info (unwrap! (map-get? mentors (get mentor session)) err-not-found))
          (mentee-info (unwrap! (map-get? mentees (get mentee session)) err-not-found))
          (session-cost (* (get rate session) (get duration session)))
          (dao-fee (/ session-cost u10)))
      
      (map-set mentors (get mentor session) (merge mentor-info {
        total-sessions: (+ (get total-sessions mentor-info) u1),
        earnings: (+ (get earnings mentor-info) (- session-cost dao-fee))
      }))
      
      (map-set mentees (get mentee session) (merge mentee-info {
        total-sessions: (+ (get total-sessions mentee-info) u1),
        spent: (+ (get spent mentee-info) session-cost)
      }))
      
      (var-set dao-treasury (+ (var-get dao-treasury) dao-fee))
      (update-reputation (get mentor session) u50)
      (update-reputation (get mentee session) u25)
      (ok true))))

(define-public (rate-session (session-id uint) (rating uint))
  (let ((session (unwrap! (map-get? mentoring-sessions session-id) err-not-found)))
    (asserts! (or (is-eq tx-sender (get mentor session)) (is-eq tx-sender (get mentee session))) err-unauthorized)
    (asserts! (is-eq (get status session) "completed") err-invalid-input)
    (asserts! (and (>= rating u1) (<= rating u1000)) err-invalid-input)
    
    (if (is-eq tx-sender (get mentor session))
      (map-set mentoring-sessions session-id (merge session {
        mentee-rating: (some rating)
      }))
      (map-set mentoring-sessions session-id (merge session {
        mentor-rating: (some rating)
      })))
    
    (ok true)))

(define-public (create-match (mentor principal) (mentee principal) (score uint))
  (let ((current-block stacks-block-height))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? mentors mentor)) err-not-found)
    (asserts! (is-some (map-get? mentees mentee)) err-not-found)
    (asserts! (<= score u1000) err-invalid-input)
    
    (map-set session-matches {mentor: mentor, mentee: mentee} {
      match-score: score,
      created-at: current-block,
      is-active: true
    })
    
    (ok true)))

(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)) (voting-period uint))
  (let ((proposal-id (var-get next-proposal-id))
        (current-block stacks-block-height))
    
    (asserts! (is-dao-member tx-sender) err-not-member)
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> voting-period u0) err-invalid-input)
    
    (map-set proposals proposal-id {
      proposer: tx-sender,
      title: title,
      description: description,
      votes-for: u0,
      votes-against: u0,
      status: "active",
      created-at: current-block,
      voting-deadline: (+ current-block voting-period)
    })
    
    (var-set next-proposal-id (+ proposal-id u1))
    (ok proposal-id)))

(define-public (vote-proposal (proposal-id uint) (vote bool))
  (let ((proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
        (current-block stacks-block-height))
    
    (asserts! (is-dao-member tx-sender) err-not-member)
    (asserts! (is-eq (get status proposal) "active") err-invalid-input)
    (asserts! (< current-block (get voting-deadline proposal)) err-invalid-input)
    (asserts! (is-none (map-get? proposal-votes {proposal-id: proposal-id, voter: tx-sender})) err-already-exists)
    
    (map-set proposal-votes {proposal-id: proposal-id, voter: tx-sender} {
      vote: vote,
      timestamp: current-block
    })
    
    (if vote
      (map-set proposals proposal-id (merge proposal {
        votes-for: (+ (get votes-for proposal) u1)
      }))
      (map-set proposals proposal-id (merge proposal {
        votes-against: (+ (get votes-against proposal) u1)
      })))
    
    (ok true)))

(define-public (finalize-proposal (proposal-id uint))
  (let ((proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
        (current-block stacks-block-height))
    
    (asserts! (>= current-block (get voting-deadline proposal)) err-invalid-input)
    (asserts! (is-eq (get status proposal) "active") err-invalid-input)
    
    (let ((result (if (> (get votes-for proposal) (get votes-against proposal)) "passed" "rejected")))
      (map-set proposals proposal-id (merge proposal {
        status: result
      }))
      (ok result))))

(define-public (update-session-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-fee u0) err-invalid-input)
    
    (var-set session-fee new-fee)
    (ok true)))

(define-public (withdraw-treasury (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= amount (var-get dao-treasury)) err-insufficient-balance)
    
    (var-set dao-treasury (- (var-get dao-treasury) amount))
    (ok true)))

(define-private (update-reputation (user principal) (points uint))
  (begin
    (match (map-get? member-reputation user)
      reputation (let ((new-points (+ (get total-points reputation) points))
                       (new-level (+ (/ new-points u1000) u1)))
                   (map-set member-reputation user (merge reputation {
                     total-points: new-points,
                     level: new-level,
                     last-activity: stacks-block-height
                   })))
      false)
    true))
