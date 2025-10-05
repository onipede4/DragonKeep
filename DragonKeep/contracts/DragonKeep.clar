;; DragonKeep - Legendary Dragon Egg Distribution Protocol
;; Manage dragon eggs and distribute them to worthy keepers

;; Error codes
(define-constant ERR-NOT-MASTER (err u300))
(define-constant ERR-HATCHERY-EXISTS (err u301))
(define-constant ERR-HATCHERY-NOT-FOUND (err u302))
(define-constant ERR-INVALID-KEEPER (err u303))
(define-constant ERR-EGGS-HATCHED (err u304))
(define-constant ERR-INVALID-WARDEN (err u305))
(define-constant ERR-INVALID-BREED (err u306))
(define-constant ERR-INVALID-CLUTCH (err u307))

;; Constants
(define-constant DRAGON-BREEDS (list "FIRE" "ICE" "STORM" "SHADOW" "CELESTIAL"))
(define-constant MAX-CLUTCH-SIZE u100)
(define-constant MIN-CLUTCH-SIZE u1)

;; Data structures
(define-map hatcheries
    principal
    {
        operational: bool,
        warden: principal,
        last-inspection: uint,
        all-hatched: bool,
        total-eggs: uint
    }
)

(define-map egg-allocations
    { master: principal, keeper: principal }
    {
        egg-count: uint,
        breed: (string-ascii 9),
        bonding-rune: (optional (string-utf8 256))
    }
)

(define-map master-activity
    principal
    {
        last-visit: uint,
        incubation-period: uint
    }
)

;; Data variables
(define-data-var grand-keeper principal tx-sender)
(define-data-var min-incubation uint u2592000)

;; Validation
(define-private (valid-breed (breed (string-ascii 9)))
    (is-some (index-of DRAGON-BREEDS breed))
)

(define-private (valid-clutch (size uint))
    (and (>= size MIN-CLUTCH-SIZE) (<= size MAX-CLUTCH-SIZE))
)

(define-private (sanitize-clutch (size uint))
    (if (valid-clutch size) size MIN-CLUTCH-SIZE)
)

;; Public functions
(define-public (establish-hatchery (warden principal))
    (let ((master tx-sender))
        (asserts! (not (is-eq warden master)) ERR-INVALID-WARDEN)
        (asserts! (is-none (map-get? hatcheries master)) ERR-HATCHERY-EXISTS)
        (ok (map-set hatcheries master
            {
                operational: true,
                warden: warden,
                last-inspection: block-height,
                all-hatched: false,
                total-eggs: u0
            }
        ))
    )
)

(define-public (allocate-eggs (keeper principal) (count uint) (breed (string-ascii 9)) (rune (optional (string-utf8 256))))
    (let
        (
            (master tx-sender)
            (hatchery (unwrap! (map-get? hatcheries master) ERR-HATCHERY-NOT-FOUND))
            (current-alloc (map-get? egg-allocations { master: master, keeper: keeper }))
            (current-count (default-to u0 (get egg-count current-alloc)))
            (clean-count (sanitize-clutch count))
        )
        (asserts! (not (is-eq keeper master)) ERR-INVALID-KEEPER)
        (asserts! (not (get all-hatched hatchery)) ERR-EGGS-HATCHED)
        (asserts! (valid-breed breed) ERR-INVALID-BREED)
        (asserts! (<= (- (+ (get total-eggs hatchery) clean-count) current-count) MAX-CLUTCH-SIZE) ERR-INVALID-CLUTCH)
        
        (map-set hatcheries master
            (merge hatchery { 
                total-eggs: (- (+ (get total-eggs hatchery) clean-count) current-count),
                last-inspection: block-height
            })
        )
        
        (ok (map-set egg-allocations { master: master, keeper: keeper }
            { egg-count: clean-count, breed: breed, bonding-rune: rune }
        ))
    )
)

(define-public (record-visit (incubation (optional uint)))
    (let
        (
            (master tx-sender)
            (period (default-to (var-get min-incubation) incubation))
        )
        (ok (map-set master-activity master
            { last-visit: block-height, incubation-period: period }
        ))
    )
)

(define-public (hatch-all-eggs (master principal))
    (let
        (
            (warden tx-sender)
            (hatchery (unwrap! (map-get? hatcheries master) ERR-HATCHERY-NOT-FOUND))
        )
        (asserts! (is-eq warden (get warden hatchery)) ERR-NOT-MASTER)
        (asserts! (not (get all-hatched hatchery)) ERR-EGGS-HATCHED)
        
        (ok (map-set hatcheries master
            (merge hatchery { all-hatched: true, operational: false, last-inspection: block-height })
        ))
    )
)

;; Read-only functions
(define-read-only (get-hatchery (master principal))
    (map-get? hatcheries master)
)

(define-read-only (get-allocation (master principal) (keeper principal))
    (map-get? egg-allocations { master: master, keeper: keeper })
)

(define-read-only (is-hatchery-active (master principal))
    (match (map-get? hatcheries master)
        hatchery (and (get operational hatchery) (not (get all-hatched hatchery)))
        false
    )
)