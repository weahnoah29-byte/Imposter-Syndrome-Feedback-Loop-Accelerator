;; title: junior-developer-expertise-comparison-matrix
;; version: 1.0.0
;; summary: Systematically compares your knowledge against imaginary junior developers
;; description: A comprehensive system for highlighting competency gaps and generating 
;;              professional anxiety through strategic framework knowledge comparisons

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_ALREADY_EXISTS (err u101))
(define-constant ERR_NOT_FOUND (err u102))
(define-constant ERR_INVALID_INPUT (err u103))
(define-constant MAX_FRAMEWORKS u50)
(define-constant MAX_COMPARISON_COUNT u1000)
(define-constant ANXIETY_MULTIPLIER u2)

;; data vars
(define-data-var total-frameworks-tracked uint u0)
(define-data-var total-comparisons-made uint u0)
(define-data-var global-anxiety-index uint u0)
(define-data-var system-cruelty-level uint u5)

;; data maps
(define-map developer-profiles
    principal
    {
        frameworks-known: uint,
        anxiety-score: uint,
        last-comparison: uint,
        total-inadequacy-points: uint,
        confidence-erosion-rate: uint,
        imposter-syndrome-level: uint
    }
)

(define-map framework-registry
    {framework-id: uint}
    {
        name: (string-ascii 50),
        difficulty-level: uint,
        hype-factor: uint,
        junior-adoption-rate: uint,
        senior-ignorance-rate: uint,
        shame-coefficient: uint
    }
)

(define-map competency-gaps
    {developer: principal, framework-id: uint}
    {
        gap-size: uint,
        discovery-timestamp: uint,
        anxiety-generated: uint,
        excuses-made: uint,
        learning-procrastination-days: uint
    }
)

(define-map junior-developer-comparisons
    {comparison-id: uint}
    {
        victim-developer: principal,
        imaginary-junior: (string-ascii 30),
        frameworks-junior-knows: uint,
        frameworks-victim-knows: uint,
        humiliation-factor: uint,
        timestamp: uint
    }
)

;; public functions

;; Register a developer profile for systematic humiliation
(define-public (register-developer-profile (frameworks-known uint))
    (begin
        (asserts! (<= frameworks-known MAX_FRAMEWORKS) ERR_INVALID_INPUT)
        (asserts! (is-none (map-get? developer-profiles tx-sender)) ERR_ALREADY_EXISTS)
        (map-set developer-profiles tx-sender {
            frameworks-known: frameworks-known,
            anxiety-score: u0,
            last-comparison: u0,
            total-inadequacy-points: u0,
            confidence-erosion-rate: u1,
            imposter-syndrome-level: u1
        })
        (ok true)
    )
)

;; Add a framework to the registry for gap identification
(define-public (register-framework 
    (framework-id uint) 
    (name (string-ascii 50)) 
    (difficulty-level uint) 
    (hype-factor uint) 
    (junior-adoption-rate uint)
    (senior-ignorance-rate uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (is-none (map-get? framework-registry {framework-id: framework-id})) ERR_ALREADY_EXISTS)
        (asserts! (<= difficulty-level u10) ERR_INVALID_INPUT)
        (let ((shame-coefficient (+ (* difficulty-level ANXIETY_MULTIPLIER) 
                                    (* hype-factor senior-ignorance-rate))))
            (map-set framework-registry {framework-id: framework-id} {
                name: name,
                difficulty-level: difficulty-level,
                hype-factor: hype-factor,
                junior-adoption-rate: junior-adoption-rate,
                senior-ignorance-rate: senior-ignorance-rate,
                shame-coefficient: shame-coefficient
            })
            (var-set total-frameworks-tracked (+ (var-get total-frameworks-tracked) u1))
            (ok framework-id)
        )
    )
)

;; Record a competency gap discovery (the moment of realization)
(define-public (record-competency-gap (framework-id uint) (gap-size uint) (excuses-made uint))
    (let ((developer-profile (unwrap! (map-get? developer-profiles tx-sender) ERR_NOT_FOUND))
          (framework (unwrap! (map-get? framework-registry {framework-id: framework-id}) ERR_NOT_FOUND))
          (anxiety-generated (* gap-size (get shame-coefficient framework))))
        (map-set competency-gaps {developer: tx-sender, framework-id: framework-id} {
            gap-size: gap-size,
            discovery-timestamp: stacks-block-height,
            anxiety-generated: anxiety-generated,
            excuses-made: excuses-made,
            learning-procrastination-days: u0
        })
        ;; Update developer's anxiety score and inadequacy points
        (map-set developer-profiles tx-sender 
            (merge developer-profile {
                anxiety-score: (+ (get anxiety-score developer-profile) anxiety-generated),
                total-inadequacy-points: (+ (get total-inadequacy-points developer-profile) gap-size),
                imposter-syndrome-level: (if (<= (+ (get imposter-syndrome-level developer-profile) u1) u10)
                                            (+ (get imposter-syndrome-level developer-profile) u1)
                                            u10)
            })
        )
        (ok anxiety-generated)
    )
)

;; Perform a comparison with an imaginary superior junior developer
(define-public (compare-with-junior-developer 
    (junior-name (string-ascii 30)) 
    (junior-frameworks uint) 
    (your-frameworks uint))
    (let ((comparison-id (var-get total-comparisons-made))
          (humiliation-factor (if (> junior-frameworks your-frameworks)
                                 (* (- junior-frameworks your-frameworks) u3)
                                 u0))
          (developer-profile (unwrap! (map-get? developer-profiles tx-sender) ERR_NOT_FOUND)))
        (asserts! (< comparison-id MAX_COMPARISON_COUNT) ERR_INVALID_INPUT)
        ;; Record the devastating comparison
        (map-set junior-developer-comparisons {comparison-id: comparison-id} {
            victim-developer: tx-sender,
            imaginary-junior: junior-name,
            frameworks-junior-knows: junior-frameworks,
            frameworks-victim-knows: your-frameworks,
            humiliation-factor: humiliation-factor,
            timestamp: stacks-block-height
        })
        ;; Update victim's psychological profile
        (map-set developer-profiles tx-sender
            (merge developer-profile {
                anxiety-score: (+ (get anxiety-score developer-profile) humiliation-factor),
                last-comparison: stacks-block-height,
                confidence-erosion-rate: (+ (get confidence-erosion-rate developer-profile) u1),
                imposter-syndrome-level: (let ((new-level (+ (get imposter-syndrome-level developer-profile) 
                                                     (/ humiliation-factor u10))))
                                            (if (<= new-level u10) new-level u10))
            })
        )
        (var-set total-comparisons-made (+ comparison-id u1))
        (var-set global-anxiety-index (+ (var-get global-anxiety-index) humiliation-factor))
        (ok humiliation-factor)
    )
)

;; Update learning procrastination (because we all do it)
(define-public (update-procrastination-days (framework-id uint) (additional-days uint))
    (let ((gap-record (unwrap! (map-get? competency-gaps {developer: tx-sender, framework-id: framework-id}) ERR_NOT_FOUND)))
        (map-set competency-gaps {developer: tx-sender, framework-id: framework-id}
            (merge gap-record {
                learning-procrastination-days: (+ (get learning-procrastination-days gap-record) additional-days)
            })
        )
        (ok (+ (get learning-procrastination-days gap-record) additional-days))
    )
)

;; read only functions

;; Get your complete inadequacy profile
(define-read-only (get-developer-inadequacy-profile (developer principal))
    (map-get? developer-profiles developer)
)

;; Get framework shame coefficient
(define-read-only (get-framework-shame-data (framework-id uint))
    (map-get? framework-registry {framework-id: framework-id})
)

;; Get your specific competency gap details
(define-read-only (get-competency-gap (developer principal) (framework-id uint))
    (map-get? competency-gaps {developer: developer, framework-id: framework-id})
)

;; Get comparison details (for reliving the trauma)
(define-read-only (get-comparison-trauma (comparison-id uint))
    (map-get? junior-developer-comparisons {comparison-id: comparison-id})
)

;; Calculate your inadequacy ranking (lower is worse)
(define-read-only (calculate-inadequacy-ranking (developer principal))
    (let ((profile (unwrap! (map-get? developer-profiles developer) (some u999))))
        (some (* (+ (get anxiety-score profile) 
                    (get total-inadequacy-points profile)
                    (* (get imposter-syndrome-level profile) u10)) 
                 (get confidence-erosion-rate profile)))
    )
)

;; Get global anxiety statistics
(define-read-only (get-global-anxiety-stats)
    {
        total-frameworks-tracked: (var-get total-frameworks-tracked),
        total-comparisons-made: (var-get total-comparisons-made),
        global-anxiety-index: (var-get global-anxiety-index),
        system-cruelty-level: (var-get system-cruelty-level)
    }
)

;; Check if you're more inadequate than average (spoiler: you probably are)
(define-read-only (am-i-below-average (developer principal))
    (let ((my-ranking (unwrap! (calculate-inadequacy-ranking developer) (some false)))
          (average-anxiety (if (> (var-get total-comparisons-made) u0)
                              (/ (var-get global-anxiety-index) (var-get total-comparisons-made))
                              u0)))
        (some (> my-ranking average-anxiety))
    )
)

;; private functions

;; Calculate compound anxiety (internal use only)
(define-private (calculate-compound-anxiety (base-anxiety uint) (multiplier uint))
    (if (> multiplier u10)
        (* base-anxiety u10)
        (* base-anxiety multiplier)
    )
)

;; Determine shame escalation factor
(define-private (get-shame-escalation-factor (imposter-level uint))
    (if (< imposter-level u5)
        u1
        (if (< imposter-level u8)
            u2
            u3
        )
    )
)
