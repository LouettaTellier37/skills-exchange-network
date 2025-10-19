;; Skills Exchange Network - Learning Paths Contract
;; Creates personalized learning journeys based on individual goals and community expertise
;; Implements mentor-learner matching, progress tracking, and reward distribution

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-PATH-NOT-FOUND (err u201))
(define-constant ERR-USER-NOT-FOUND (err u202))
(define-constant ERR-MILESTONE-NOT-FOUND (err u203))
(define-constant ERR-INVALID-PROGRESS (err u204))
(define-constant ERR-PATH-ALREADY-EXISTS (err u205))
(define-constant ERR-INSUFFICIENT-REPUTATION (err u206))
(define-constant ERR-INVALID-INPUT (err u207))
(define-constant ERR-MENTOR-UNAVAILABLE (err u208))
(define-constant ERR-PATH-COMPLETED (err u209))
(define-constant ERR-MILESTONE-COMPLETED (err u210))

;; Path status constants
(define-constant PATH-STATUS-ACTIVE u1)
(define-constant PATH-STATUS-PAUSED u2)
(define-constant PATH-STATUS-COMPLETED u3)
(define-constant PATH-STATUS-ABANDONED u4)

;; Milestone status constants
(define-constant MILESTONE-STATUS-PENDING u1)
(define-constant MILESTONE-STATUS-IN-PROGRESS u2)
(define-constant MILESTONE-STATUS-COMPLETED u3)
(define-constant MILESTONE-STATUS-VERIFIED u4)

;; Reward types
(define-constant REWARD-TYPE-COMPLETION u1)
(define-constant REWARD-TYPE-MILESTONE u2)
(define-constant REWARD-TYPE-MENTORING u3)
(define-constant REWARD-TYPE-EXCELLENCE u4)

;; Data Variables
(define-data-var next-path-id uint u1)
(define-data-var next-milestone-id uint u1)
(define-data-var next-reward-id uint u1)
(define-data-var total-active-paths uint u0)
(define-data-var total-completed-paths uint u0)
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee
(define-data-var reward-pool uint u0)

;; Data Maps

;; Learning paths with comprehensive details
(define-map learning-paths
    { path-id: uint }
    {
        learner: principal,
        mentor: (optional principal),
        skill-focus: (string-ascii 64),
        target-level: uint,
        current-level: uint,
        path-title: (string-utf8 128),
        description: (string-utf8 512),
        total-milestones: uint,
        completed-milestones: uint,
        estimated-hours: uint,
        actual-hours: uint,
        status: uint,
        start-block: uint,
        target-completion: uint,
        actual-completion: (optional uint),
        difficulty-rating: uint,
        learner-rating: uint,
        mentor-rating: uint
    }
)

;; Individual learning milestones
(define-map path-milestones
    { milestone-id: uint }
    {
        path-id: uint,
        milestone-order: uint,
        title: (string-utf8 128),
        description: (string-utf8 256),
        required-skills: (string-ascii 128),
        estimated-hours: uint,
        actual-hours: uint,
        status: uint,
        completion-criteria: (string-utf8 256),
        verification-required: bool,
        verifier: (optional principal),
        completion-block: (optional uint),
        reward-amount: uint
    }
)

;; Mentor-learner matching records
(define-map mentor-matches
    { mentor: principal, learner: principal }
    {
        match-id: uint,
        skill-area: (string-ascii 64),
        match-strength: uint,
        start-block: uint,
        end-block: (optional uint),
        total-sessions: uint,
        average-rating: uint,
        is-active: bool,
        mentorship-hours: uint
    }
)

;; Progress tracking for detailed analytics
(define-map learning-progress
    { learner: principal, path-id: uint, milestone-id: uint }
    {
        progress-percentage: uint,
        time-spent: uint,
        last-activity: uint,
        notes: (string-utf8 256),
        challenges-faced: (string-utf8 256),
        mentor-feedback: (string-utf8 256),
        self-assessment: uint
    }
)

;; Reward distribution system
(define-map path-rewards
    { reward-id: uint }
    {
        recipient: principal,
        path-id: uint,
        reward-type: uint,
        amount: uint,
        milestone-id: (optional uint),
        distribution-block: uint,
        claimed: bool,
        bonus-multiplier: uint
    }
)

;; Learning analytics and recommendations
(define-map learner-analytics
    { learner: principal }
    {
        total-paths-started: uint,
        total-paths-completed: uint,
        total-learning-hours: uint,
        average-completion-rate: uint,
        preferred-learning-style: (string-ascii 32),
        skill-areas: (string-ascii 256),
        mentorship-received-hours: uint,
        current-streak: uint,
        longest-streak: uint,
        last-activity-block: uint
    }
)

;; Mentor availability and expertise
(define-map mentor-profiles
    { mentor: principal }
    {
        expertise-areas: (string-ascii 256),
        availability-hours: uint,
        max-concurrent-learners: uint,
        current-learners: uint,
        total-mentored: uint,
        average-success-rate: uint,
        mentoring-style: (string-ascii 64),
        hourly-rate: uint,
        total-earnings: uint,
        reputation-score: uint,
        is-available: bool
    }
)

;; Read-only functions

(define-read-only (get-learning-path (path-id uint))
    (map-get? learning-paths { path-id: path-id })
)

(define-read-only (get-path-milestone (milestone-id uint))
    (map-get? path-milestones { milestone-id: milestone-id })
)

(define-read-only (get-mentor-match (mentor principal) (learner principal))
    (map-get? mentor-matches { mentor: mentor, learner: learner })
)

(define-read-only (get-learning-progress (learner principal) (path-id uint) (milestone-id uint))
    (map-get? learning-progress { learner: learner, path-id: path-id, milestone-id: milestone-id })
)

(define-read-only (get-path-reward (reward-id uint))
    (map-get? path-rewards { reward-id: reward-id })
)

(define-read-only (get-learner-analytics (learner principal))
    (map-get? learner-analytics { learner: learner })
)

(define-read-only (get-mentor-profile (mentor principal))
    (map-get? mentor-profiles { mentor: mentor })
)

(define-read-only (get-platform-statistics)
    {
        total-paths: (var-get next-path-id),
        active-paths: (var-get total-active-paths),
        completed-paths: (var-get total-completed-paths),
        reward-pool: (var-get reward-pool),
        platform-fee: (var-get platform-fee-percentage)
    }
)

(define-read-only (calculate-path-completion-rate (path-id uint))
    (match (get-learning-path path-id)
        path-info
        (let (
            (completed (get completed-milestones path-info))
            (total (get total-milestones path-info))
        )
            (if (> total u0)
                (/ (* completed u100) total)
                u0
            )
        )
        u0
    )
)

(define-read-only (estimate-path-reward (path-id uint))
    (match (get-learning-path path-id)
        path-info
        (let (
            (base-reward (* (get estimated-hours path-info) u10))
            (difficulty-bonus (* (get difficulty-rating path-info) u5))
            (mentor-bonus (if (is-some (get mentor path-info)) u50 u0))
        )
            (+ base-reward difficulty-bonus mentor-bonus)
        )
        u0
    )
)

;; Public functions

(define-public (create-learning-path (skill-focus (string-ascii 64)) (target-level uint) (path-title (string-utf8 128)) (description (string-utf8 512)) (estimated-hours uint) (difficulty-rating uint))
    (let (
        (learner tx-sender)
        (path-id (var-get next-path-id))
        (target-completion (+ stacks-block-height (* estimated-hours u10))) ;; Rough estimate based on hours
    )
        (asserts! (and (>= target-level u1) (<= target-level u5)) ERR-INVALID-INPUT)
        (asserts! (and (>= difficulty-rating u1) (<= difficulty-rating u5)) ERR-INVALID-INPUT)
        (asserts! (> estimated-hours u0) ERR-INVALID-INPUT)
        
        ;; Create the learning path
        (map-set learning-paths
            { path-id: path-id }
            {
                learner: learner,
                mentor: none,
                skill-focus: skill-focus,
                target-level: target-level,
                current-level: u0,
                path-title: path-title,
                description: description,
                total-milestones: u0,
                completed-milestones: u0,
                estimated-hours: estimated-hours,
                actual-hours: u0,
                status: PATH-STATUS-ACTIVE,
                start-block: stacks-block-height,
                target-completion: target-completion,
                actual-completion: none,
                difficulty-rating: difficulty-rating,
                learner-rating: u0,
                mentor-rating: u0
            }
        )
        
        ;; Initialize or update learner analytics
        (update-learner-analytics learner "path-created")
        
        (var-set next-path-id (+ path-id u1))
        (var-set total-active-paths (+ (var-get total-active-paths) u1))
        
        (ok path-id)
    )
)

(define-public (add-milestone (path-id uint) (title (string-utf8 128)) (description (string-utf8 256)) (required-skills (string-ascii 128)) (estimated-hours uint) (completion-criteria (string-utf8 256)) (verification-required bool) (reward-amount uint))
    (let (
        (milestone-id (var-get next-milestone-id))
        (path-info (unwrap! (get-learning-path path-id) ERR-PATH-NOT-FOUND))
        (learner (get learner path-info))
    )
        (asserts! (is-eq tx-sender learner) ERR-NOT-AUTHORIZED)
        (asserts! (> estimated-hours u0) ERR-INVALID-INPUT)
        (asserts! (not (is-eq (get status path-info) PATH-STATUS-COMPLETED)) ERR-PATH-COMPLETED)
        
        ;; Create milestone
        (map-set path-milestones
            { milestone-id: milestone-id }
            {
                path-id: path-id,
                milestone-order: (+ (get total-milestones path-info) u1),
                title: title,
                description: description,
                required-skills: required-skills,
                estimated-hours: estimated-hours,
                actual-hours: u0,
                status: MILESTONE-STATUS-PENDING,
                completion-criteria: completion-criteria,
                verification-required: verification-required,
                verifier: none,
                completion-block: none,
                reward-amount: reward-amount
            }
        )
        
        ;; Update path milestone count
        (map-set learning-paths
            { path-id: path-id }
            (merge path-info { total-milestones: (+ (get total-milestones path-info) u1) })
        )
        
        (var-set next-milestone-id (+ milestone-id u1))
        (ok milestone-id)
    )
)

(define-public (assign-mentor (path-id uint) (mentor principal))
    (let (
        (path-info (unwrap! (get-learning-path path-id) ERR-PATH-NOT-FOUND))
        (learner (get learner path-info))
        (mentor-profile (unwrap! (get-mentor-profile mentor) ERR-USER-NOT-FOUND))
    )
        (asserts! (is-eq tx-sender learner) ERR-NOT-AUTHORIZED)
        (asserts! (get is-available mentor-profile) ERR-MENTOR-UNAVAILABLE)
        (asserts! (< (get current-learners mentor-profile) (get max-concurrent-learners mentor-profile)) ERR-MENTOR-UNAVAILABLE)
        (asserts! (is-none (get mentor path-info)) (err u211)) ;; Mentor already assigned
        
        ;; Update path with mentor
        (map-set learning-paths
            { path-id: path-id }
            (merge path-info { mentor: (some mentor) })
        )
        
        ;; Create mentor-learner match record
        (map-set mentor-matches
            { mentor: mentor, learner: learner }
            {
                match-id: path-id,
                skill-area: (get skill-focus path-info),
                match-strength: u80, ;; Base match strength
                start-block: stacks-block-height,
                end-block: none,
                total-sessions: u0,
                average-rating: u0,
                is-active: true,
                mentorship-hours: u0
            }
        )
        
        ;; Update mentor profile
        (map-set mentor-profiles
            { mentor: mentor }
            (merge mentor-profile { current-learners: (+ (get current-learners mentor-profile) u1) })
        )
        
        (ok "Mentor assigned successfully")
    )
)

(define-public (update-milestone-progress (milestone-id uint) (progress-percentage uint) (time-spent uint) (notes (string-utf8 256)) (self-assessment uint))
    (let (
        (milestone-info (unwrap! (get-path-milestone milestone-id) ERR-MILESTONE-NOT-FOUND))
        (path-info (unwrap! (get-learning-path (get path-id milestone-info)) ERR-PATH-NOT-FOUND))
        (learner (get learner path-info))
    )
        (asserts! (is-eq tx-sender learner) ERR-NOT-AUTHORIZED)
        (asserts! (<= progress-percentage u100) ERR-INVALID-PROGRESS)
        (asserts! (and (>= self-assessment u1) (<= self-assessment u5)) ERR-INVALID-INPUT)
        (asserts! (not (is-eq (get status milestone-info) MILESTONE-STATUS-COMPLETED)) ERR-MILESTONE-COMPLETED)
        
        ;; Update progress record
        (map-set learning-progress
            { learner: learner, path-id: (get path-id milestone-info), milestone-id: milestone-id }
            {
                progress-percentage: progress-percentage,
                time-spent: time-spent,
                last-activity: stacks-block-height,
                notes: notes,
                challenges-faced: u"",
                mentor-feedback: u"",
                self-assessment: self-assessment
            }
        )
        
        ;; Update milestone status if 100% complete
        (if (is-eq progress-percentage u100)
            (begin
                (map-set path-milestones
                    { milestone-id: milestone-id }
                    (merge milestone-info {
                        status: (if (get verification-required milestone-info) 
                            MILESTONE-STATUS-IN-PROGRESS 
                            MILESTONE-STATUS-COMPLETED),
                        actual-hours: time-spent,
                        completion-block: (some stacks-block-height)
                    })
                )
                
                ;; Update path progress if milestone completed
                (if (not (get verification-required milestone-info))
                    (update-path-progress (get path-id milestone-info))
                    true
                )
            )
            (map-set path-milestones
                { milestone-id: milestone-id }
                (merge milestone-info {
                    status: MILESTONE-STATUS-IN-PROGRESS,
                    actual-hours: time-spent
                })
            )
        )
        
        ;; Update learner analytics
        (update-learner-analytics learner "progress-update")
        
        (ok "Progress updated successfully")
    )
)

(define-public (complete-learning-path (path-id uint) (final-rating uint))
    (let (
        (path-info (unwrap! (get-learning-path path-id) ERR-PATH-NOT-FOUND))
        (learner (get learner path-info))
        (completion-rate (calculate-path-completion-rate path-id))
    )
        (asserts! (is-eq tx-sender learner) ERR-NOT-AUTHORIZED)
        (asserts! (and (>= final-rating u1) (<= final-rating u5)) ERR-INVALID-INPUT)
        (asserts! (>= completion-rate u80) (err u212)) ;; Must complete at least 80% of milestones
        (asserts! (not (is-eq (get status path-info) PATH-STATUS-COMPLETED)) ERR-PATH-COMPLETED)
        
        ;; Update path status
        (map-set learning-paths
            { path-id: path-id }
            (merge path-info {
                status: PATH-STATUS-COMPLETED,
                actual-completion: (some stacks-block-height),
                learner-rating: final-rating
            })
        )
        
        ;; Calculate and distribute rewards
        (distribute-completion-reward path-id)
        
        ;; Update platform statistics
        (var-set total-active-paths (- (var-get total-active-paths) u1))
        (var-set total-completed-paths (+ (var-get total-completed-paths) u1))
        
        ;; Update learner analytics
        (update-learner-analytics learner "path-completed")
        
        (ok "Learning path completed successfully")
    )
)

(define-public (register-mentor (expertise-areas (string-ascii 256)) (max-concurrent-learners uint) (mentoring-style (string-ascii 64)) (hourly-rate uint))
    (let (
        (mentor tx-sender)
    )
        (asserts! (> max-concurrent-learners u0) ERR-INVALID-INPUT)
        (asserts! (>= hourly-rate u0) ERR-INVALID-INPUT)
        
        (map-set mentor-profiles
            { mentor: mentor }
            {
                expertise-areas: expertise-areas,
                availability-hours: u40, ;; Default 40 hours per week
                max-concurrent-learners: max-concurrent-learners,
                current-learners: u0,
                total-mentored: u0,
                average-success-rate: u0,
                mentoring-style: mentoring-style,
                hourly-rate: hourly-rate,
                total-earnings: u0,
                reputation-score: u100,
                is-available: true
            }
        )
        
        (ok "Mentor registered successfully")
    )
)

;; Private functions

(define-private (update-learner-analytics (learner principal) (action (string-ascii 32)))
    (let (
        (current-analytics (default-to
            {
                total-paths-started: u0,
                total-paths-completed: u0,
                total-learning-hours: u0,
                average-completion-rate: u0,
                preferred-learning-style: "mixed",
                skill-areas: "",
                mentorship-received-hours: u0,
                current-streak: u0,
                longest-streak: u0,
                last-activity-block: u0
            }
            (get-learner-analytics learner)
        ))
    )
        (map-set learner-analytics
            { learner: learner }
            (if (is-eq action "path-created")
                (merge current-analytics {
                    total-paths-started: (+ (get total-paths-started current-analytics) u1),
                    last-activity-block: stacks-block-height
                })
                (if (is-eq action "path-completed")
                    (merge current-analytics {
                        total-paths-completed: (+ (get total-paths-completed current-analytics) u1),
                        last-activity-block: stacks-block-height,
                        current-streak: (+ (get current-streak current-analytics) u1)
                    })
                    (merge current-analytics {
                        last-activity-block: stacks-block-height
                    })
                )
            )
        )
    )
)

(define-private (update-path-progress (path-id uint))
    (let (
        (path-info (unwrap! (get-learning-path path-id) false))
    )
        (map-set learning-paths
            { path-id: path-id }
            (merge path-info {
                completed-milestones: (+ (get completed-milestones path-info) u1)
            })
        )
        true
    )
)

(define-private (distribute-completion-reward (path-id uint))
    (let (
        (path-info (unwrap! (get-learning-path path-id) false))
        (reward-amount (estimate-path-reward path-id))
        (reward-id (var-get next-reward-id))
    )
        (map-set path-rewards
            { reward-id: reward-id }
            {
                recipient: (get learner path-info),
                path-id: path-id,
                reward-type: REWARD-TYPE-COMPLETION,
                amount: reward-amount,
                milestone-id: none,
                distribution-block: stacks-block-height,
                claimed: false,
                bonus-multiplier: u1
            }
        )
        
        (var-set next-reward-id (+ reward-id u1))
        (var-set reward-pool (+ (var-get reward-pool) reward-amount))
        true
    )
)

;; Admin functions

(define-public (update-platform-fee (new-fee-percentage uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (<= new-fee-percentage u20) ERR-INVALID-INPUT) ;; Max 20% fee
        (var-set platform-fee-percentage new-fee-percentage)
        (ok new-fee-percentage)
    )
)

;; title: learning-paths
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

