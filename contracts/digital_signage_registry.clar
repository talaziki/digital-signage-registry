;; title: digital_signage_registry
;; version: 1.0.0
;; summary: Smart contract for Digital Signage Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u403)
(define-constant ERR-INVALID-INPUT u400)
(define-constant ERR-ALREADY-EXISTS u409)

(define-map signage
  { id: uint }
  {
    owner: principal,
    location: (string-ascii 100),
    display-type: (string-ascii 50),
    active: bool,
    created-at: uint,
    updated-at: uint
  }
)

(define-map signage-content
  { id: uint }
  {
    signage-id: uint,
    content-uri: (string-ascii 200),
    duration: uint,
    sequence: uint
  }
)

(define-data-var next-signage-id uint u1)
(define-data-var next-content-id uint u1)

(define-public (register-signage (location (string-ascii 100)) (display-type (string-ascii 50)))
  (let
    (
      (id (var-get next-signage-id))
    )
    (if (> (len location) u0)
      (begin
        (map-set signage
          { id: id }
          {
            owner: tx-sender,
            location: location,
            display-type: display-type,
            active: true,
            created-at: burn-block-height,
            updated-at: burn-block-height
          }
        )
        (var-set next-signage-id (+ id u1))
        (ok id)
      )
      (err ERR-INVALID-INPUT)
    )
  )
)

(define-public (update-signage-status (id uint) (active bool))
  (match (map-get? signage { id: id })
    signage-data
      (if (is-eq (get owner signage-data) tx-sender)
        (begin
          (map-set signage
            { id: id }
            (merge signage-data {
              active: active,
              updated-at: burn-block-height
            })
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
    (err ERR-NOT-FOUND)
  )
)

(define-public (add-content (signage-id uint) (content-uri (string-ascii 200)) (duration uint))
  (let
    (
      (content-id (var-get next-content-id))
    )
    (match (map-get? signage { id: signage-id })
      signage-data
        (if (is-eq (get owner signage-data) tx-sender)
          (begin
            (map-set signage-content
              { id: content-id }
              {
                signage-id: signage-id,
                content-uri: content-uri,
                duration: duration,
                sequence: content-id
              }
            )
            (var-set next-content-id (+ content-id u1))
            (ok content-id)
          )
          (err ERR-UNAUTHORIZED)
        )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (deregister-signage (id uint))
  (match (map-get? signage { id: id })
    signage-data
      (if (is-eq (get owner signage-data) tx-sender)
        (begin
          (map-set signage
            { id: id }
            (merge signage-data {
              active: false,
              updated-at: burn-block-height
            })
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
    (err ERR-NOT-FOUND)
  )
)

(define-read-only (get-signage (id uint))
  (map-get? signage { id: id })
)

(define-read-only (get-signage-content (id uint))
  (map-get? signage-content { id: id })
)

(define-read-only (get-signage-status (id uint))
  (match (map-get? signage { id: id })
    signage-data (ok (get active signage-data))
    (err ERR-NOT-FOUND)
  )
)
