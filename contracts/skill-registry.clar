;; Skills Exchange Network - Skill Registry Contract
;; A decentralized registry for community members' skills and expertise levels
;; Implements peer-based skill verification, teaching/learning tracking, and competency profiles

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-SKILL-NOT-FOUND (err u101))
(define-constant ERR-USER-NOT-FOUND (err u102))
(define-constant ERR-ENDORSEMENT-EXISTS (err u103))
(define-constant ERR-INVALID-LEVEL (err u104))
(define-constant ERR-SELF-ENDORSEMENT (err u105))
(define-constant ERR-INSUFFICIENT-REPUTATION (err u106))
(define-constant ERR-INVALID-INPUT (err u107))

;; Skill levels
(define-constant SKILL-LEVEL-BEGINNER u1)
(define-constant SKILL-LEVEL-INTERMEDIATE u2)
(define-constant SKILL-LEVEL-ADVANCED u3)
(define-constant SKILL-LEVEL-EXPERT u4)
(define-constant SKILL-LEVEL-MASTER u5)

;; Data Variables
(define-data-var next-skill-id uint u1)
(define-data-var next-endorsement-id uint u1)
(define-data-var total-users uint u0)
(define-data-var platform-active bool true)

;; Data Maps

;; User profiles with reputation and statistics
(define-map user-profiles
    { user: principal }
    {
        reputation-score: uint,
        total-skills: uint,
        total-endorsements-given: uint,
        total-endorsements-received: uint,
        teaching-hours: uint,
        learning-hours: uint,
        registration-block: uint,
        is-active: bool
    }
)

;; Individual skill records
(define-map user-skills
    { user: principal, skill-name: (string-ascii 64) }
    {
        skill-id: uint,
        level: uint,
        verified: bool,
        endorsement-count: uint,
        last-updated: uint,
        teaching-count: uint,
        learning-count: uint,
        self-assessed: bool
    }
)

;; Skill endorsements from peers
(define-map skill-endorsements
    { endorsement-id: uint }
    {
        endorser: principal,
        endorsed-user: principal,
        skill-name: (string-ascii 64),
        endorsement-level: uint,
        verification-weight: uint,
        stacks-block-height: uint,
        comment: (string-utf8 256)
    }
)

;; Teaching and learning activity records
(define-map teaching-activities
    { teacher: principal, learner: principal, skill: (string-ascii 64) }
    {
        activity-id: uint,
        start-block: uint,
        end-block: uint,
        hours-taught: uint,
        completion-status: (string-ascii 32),
        learner-rating: uint,
        teacher-rating: uint
    }
)

;; Global skill statistics
(define-map skill-statistics
    { skill-name: (string-ascii 64) }
    {
        total-practitioners: uint,
        total-teachers: uint,
        total-learners: uint,
        average-level: uint,
        total-endorsements: uint,
        popularity-score: uint
    }
)

;; User verification status by other users
(define-map user-verifications
    { verifier: principal, verified-user: principal }
    {
        verification-strength: uint,
        verified-skills: uint,
        last-verification: uint
    }
)

;; Read-only functions

(define-read-only (get-user-profile (user principal))
    (map-get? user-profiles { user: user })
)

(define-read-only (get-user-skill (user principal) (skill-name (string-ascii 64)))
    (map-get? user-skills { user: user, skill-name: skill-name })
)

(define-read-only (get-skill-endorsement (endorsement-id uint))
    (map-get? skill-endorsements { endorsement-id: endorsement-id })
)

(define-read-only (get-teaching-activity (teacher principal) (learner principal) (skill (string-ascii 64)))
    (map-get? teaching-activities { teacher: teacher, learner: learner, skill: skill })
)

(define-read-only (get-skill-statistics (skill-name (string-ascii 64)))
    (map-get? skill-statistics { skill-name: skill-name })
)

(define-read-only (get-platform-stats)
    {
        total-users: (var-get total-users),
        total-skills: (var-get next-skill-id),
        total-endorsements: (var-get next-endorsement-id),
        platform-active: (var-get platform-active)
    }
)

(define-read-only (calculate-user-reputation (user principal))
    (let (
        (profile (unwrap! (get-user-profile user) u0))
        (base-reputation (get reputation-score profile))
        (endorsement-bonus (* (get total-endorsements-received profile) u5))
        (teaching-bonus (* (get teaching-hours profile) u2))
        (skill-diversity-bonus (* (get total-skills profile) u3))
    )
        (+ base-reputation endorsement-bonus teaching-bonus skill-diversity-bonus)
    )
)

(define-read-only (is-skill-verified (user principal) (skill-name (string-ascii 64)))
    (match (get-user-skill user skill-name)
        skill-info (get verified skill-info)
        false
    )
)

(define-read-only (get-user-verification (verifier principal) (verified-user principal))
    (map-get? user-verifications { verifier: verifier, verified-user: verified-user })
)

;; Public functions

(define-public (register-user)
    (let (
        (user tx-sender)
        (existing-profile (get-user-profile user))
    )
        (asserts! (is-none existing-profile) (err u108)) ;; User already registered
        (asserts! (var-get platform-active) (err u109)) ;; Platform inactive
        
        (map-set user-profiles
            { user: user }
            {
                reputation-score: u100,
                total-skills: u0,
                total-endorsements-given: u0,
                total-endorsements-received: u0,
                teaching-hours: u0,
                learning-hours: u0,
                registration-block: stacks-block-height,
                is-active: true
            }
        )
        
        (var-set total-users (+ (var-get total-users) u1))
        (ok "User registered successfully")
    )
)

(define-public (add-skill (skill-name (string-ascii 64)) (initial-level uint) (self-assessed bool))
    (let (
        (user tx-sender)
        (profile (unwrap! (get-user-profile user) ERR-USER-NOT-FOUND))
        (existing-skill (get-user-skill user skill-name))
    )
        (asserts! (and (>= initial-level SKILL-LEVEL-BEGINNER) (<= initial-level SKILL-LEVEL-MASTER)) ERR-INVALID-LEVEL)
        (asserts! (is-none existing-skill) (err u110)) ;; Skill already exists
        (asserts! (get is-active profile) (err u111)) ;; User not active
        
        (let (
            (skill-id (var-get next-skill-id))
        )
            (map-set user-skills
                { user: user, skill-name: skill-name }
                {
                    skill-id: skill-id,
                    level: initial-level,
                    verified: false,
                    endorsement-count: u0,
                    last-updated: stacks-block-height,
                    teaching-count: u0,
                    learning-count: u0,
                    self-assessed: self-assessed
                }
            )
            
            ;; Update user profile
            (map-set user-profiles
                { user: user }
                (merge profile { total-skills: (+ (get total-skills profile) u1) })
            )
            
            ;; Update skill statistics
            (update-skill-statistics skill-name u1 u0 u0)
            
            (var-set next-skill-id (+ skill-id u1))
            (ok skill-id)
        )
    )
)

(define-public (endorse-skill (endorsed-user principal) (skill-name (string-ascii 64)) (endorsement-level uint) (comment (string-utf8 256)))
    (let (
        (endorser tx-sender)
        (endorser-profile (unwrap! (get-user-profile endorser) ERR-USER-NOT-FOUND))
        (endorsed-profile (unwrap! (get-user-profile endorsed-user) ERR-USER-NOT-FOUND))
        (skill-info (unwrap! (get-user-skill endorsed-user skill-name) ERR-SKILL-NOT-FOUND))
        (endorsement-id (var-get next-endorsement-id))
    )
        (asserts! (not (is-eq endorser endorsed-user)) ERR-SELF-ENDORSEMENT)
        (asserts! (and (>= endorsement-level SKILL-LEVEL-BEGINNER) (<= endorsement-level SKILL-LEVEL-MASTER)) ERR-INVALID-LEVEL)
        (asserts! (>= (get reputation-score endorser-profile) u50) ERR-INSUFFICIENT-REPUTATION)
        (asserts! (get is-active endorser-profile) (err u112))
        (asserts! (get is-active endorsed-profile) (err u113))
        
        ;; Check if endorsement already exists
        (asserts! (is-none (get-user-verification endorser endorsed-user)) ERR-ENDORSEMENT-EXISTS)
        
        (let (
            (verification-weight (if (<= (/ (get reputation-score endorser-profile) u10) u10) 
                                    (/ (get reputation-score endorser-profile) u10) 
                                    u10))
        )
            ;; Record the endorsement
            (map-set skill-endorsements
                { endorsement-id: endorsement-id }
                {
                    endorser: endorser,
                    endorsed-user: endorsed-user,
                    skill-name: skill-name,
                    endorsement-level: endorsement-level,
                    verification-weight: verification-weight,
                    stacks-block-height: stacks-block-height,
                    comment: comment
                }
            )
            
            ;; Update skill info
            (map-set user-skills
                { user: endorsed-user, skill-name: skill-name }
                (merge skill-info {
                    endorsement-count: (+ (get endorsement-count skill-info) u1),
                    verified: (>= (+ (get endorsement-count skill-info) u1) u3),
                    last-updated: stacks-block-height
                })
            )
            
            ;; Update endorser profile
            (map-set user-profiles
                { user: endorser }
                (merge endorser-profile {
                    total-endorsements-given: (+ (get total-endorsements-given endorser-profile) u1),
                    reputation-score: (+ (get reputation-score endorser-profile) u5)
                })
            )
            
            ;; Update endorsed user profile
            (map-set user-profiles
                { user: endorsed-user }
                (merge endorsed-profile {
                    total-endorsements-received: (+ (get total-endorsements-received endorsed-profile) u1),
                    reputation-score: (+ (get reputation-score endorsed-profile) u10)
                })
            )
            
            ;; Update verification mapping
            (map-set user-verifications
                { verifier: endorser, verified-user: endorsed-user }
                {
                    verification-strength: verification-weight,
                    verified-skills: u1,
                    last-verification: stacks-block-height
                }
            )
            
            (var-set next-endorsement-id (+ endorsement-id u1))
            (ok endorsement-id)
        )
    )
)

(define-public (record-teaching-activity (learner principal) (skill (string-ascii 64)) (hours uint) (completion-status (string-ascii 32)))
    (let (
        (teacher tx-sender)
        (teacher-profile (unwrap! (get-user-profile teacher) ERR-USER-NOT-FOUND))
        (learner-profile (unwrap! (get-user-profile learner) ERR-USER-NOT-FOUND))
        (teacher-skill (unwrap! (get-user-skill teacher skill) ERR-SKILL-NOT-FOUND))
    )
        (asserts! (not (is-eq teacher learner)) ERR-SELF-ENDORSEMENT)
        (asserts! (> hours u0) ERR-INVALID-INPUT)
        (asserts! (get verified teacher-skill) (err u114)) ;; Teacher skill must be verified
        (asserts! (>= (get level teacher-skill) SKILL-LEVEL-INTERMEDIATE) (err u115)) ;; Must be intermediate+
        
        ;; Record teaching activity
        (map-set teaching-activities
            { teacher: teacher, learner: learner, skill: skill }
            {
                activity-id: (+ (var-get next-skill-id) u1000),
                start-block: stacks-block-height,
                end-block: (+ stacks-block-height u144), ;; Approximately 1 day
                hours-taught: hours,
                completion-status: completion-status,
                learner-rating: u0,
                teacher-rating: u0
            }
        )
        
        ;; Update teacher profile
        (map-set user-profiles
            { user: teacher }
            (merge teacher-profile {
                teaching-hours: (+ (get teaching-hours teacher-profile) hours),
                reputation-score: (+ (get reputation-score teacher-profile) (* hours u3))
            })
        )
        
        ;; Update learner profile
        (map-set user-profiles
            { user: learner }
            (merge learner-profile {
                learning-hours: (+ (get learning-hours learner-profile) hours)
            })
        )
        
        ;; Update skill statistics
        (update-skill-statistics skill u0 u1 u1)
        
        (ok "Teaching activity recorded successfully")
    )
)

(define-public (update-skill-level (skill-name (string-ascii 64)) (new-level uint))
    (let (
        (user tx-sender)
        (skill-info (unwrap! (get-user-skill user skill-name) ERR-SKILL-NOT-FOUND))
        (profile (unwrap! (get-user-profile user) ERR-USER-NOT-FOUND))
    )
        (asserts! (and (>= new-level SKILL-LEVEL-BEGINNER) (<= new-level SKILL-LEVEL-MASTER)) ERR-INVALID-LEVEL)
        (asserts! (> new-level (get level skill-info)) (err u116)) ;; Can only increase level
        (asserts! (get is-active profile) (err u117))
        
        ;; Require verification for advanced levels
        (if (>= new-level SKILL-LEVEL-ADVANCED)
            (asserts! (get verified skill-info) (err u118)) ;; Must be verified
            true
        )
        
        (map-set user-skills
            { user: user, skill-name: skill-name }
            (merge skill-info {
                level: new-level,
                last-updated: stacks-block-height
            })
        )
        
        (ok "Skill level updated successfully")
    )
)

;; Private functions

(define-private (update-skill-statistics (skill-name (string-ascii 64)) (practitioners-delta uint) (teachers-delta uint) (learners-delta uint))
    (let (
        (current-stats (default-to
            {
                total-practitioners: u0,
                total-teachers: u0,
                total-learners: u0,
                average-level: u0,
                total-endorsements: u0,
                popularity-score: u0
            }
            (get-skill-statistics skill-name)
        ))
    )
        (map-set skill-statistics
            { skill-name: skill-name }
            {
                total-practitioners: (+ (get total-practitioners current-stats) practitioners-delta),
                total-teachers: (+ (get total-teachers current-stats) teachers-delta),
                total-learners: (+ (get total-learners current-stats) learners-delta),
                average-level: (get average-level current-stats),
                total-endorsements: (get total-endorsements current-stats),
                popularity-score: (+ (get popularity-score current-stats) practitioners-delta teachers-delta learners-delta)
            }
        )
    )
)

;; Admin functions

(define-public (toggle-platform-status)
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (var-set platform-active (not (var-get platform-active)))
        (ok (var-get platform-active))
    )
)

;; title: skill-registry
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

