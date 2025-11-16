
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u1))
(define-constant ERR-INVALID-FIELD (err u2))
(define-constant ERR-INVALID-TEST (err u3))
(define-constant ERR-INVALID-APPLICATION (err u4))

(define-map soil-tests
  { test-id: uint }
  {
    field-id: uint,
    nitrogen-ppm: uint,
    phosphorus-ppm: uint,
    potassium-ppm: uint,
    ph-level: uint,
    organic-matter-percent: uint,
    test-date: uint
  }
)

(define-map fields
  { field-id: uint }
  {
    owner: principal,
    location: (string-ascii 100),
    acreage: uint,
    crop-type: (string-ascii 50),
    last-test-id: uint
  }
)

(define-map application-records
  { record-id: uint }
  {
    field-id: uint,
    fertilizer-type: (string-ascii 50),
    nitrogen-applied: uint,
    phosphorus-applied: uint,
    potassium-applied: uint,
    application-date: uint
  }
)

(define-data-var field-counter uint u0)
(define-data-var test-counter uint u0)
(define-data-var record-counter uint u0)

(define-public (register-field
  (location (string-ascii 100))
  (acreage uint)
  (crop-type (string-ascii 50))
)
  (begin
    (asserts! (> acreage u0) ERR-INVALID-FIELD)
    (let (
      (field-id (var-get field-counter))
    )
      (map-insert fields
        { field-id: field-id }
        {
          owner: tx-sender,
          location: location,
          acreage: acreage,
          crop-type: crop-type,
          last-test-id: u0
        }
      )
      (var-set field-counter (+ field-id u1))
      (ok field-id)
    )
  )
)

(define-public (record-soil-test
  (field-id uint)
  (nitrogen uint)
  (phosphorus uint)
  (potassium uint)
  (ph uint)
  (organic-matter uint)
)
  (begin
    (asserts! (is-some (map-get? fields { field-id: field-id })) ERR-INVALID-FIELD)
    (asserts! (<= ph u14) ERR-INVALID-TEST)
    (asserts! (<= organic-matter u100) ERR-INVALID-TEST)
    (let (
      (test-id (var-get test-counter))
    )
      (map-insert soil-tests
        { test-id: test-id }
        {
          field-id: field-id,
          nitrogen-ppm: nitrogen,
          phosphorus-ppm: phosphorus,
          potassium-ppm: potassium,
          ph-level: ph,
          organic-matter-percent: organic-matter,
          test-date: u0
        }
      )
      (var-set test-counter (+ test-id u1))
      (ok test-id)
    )
  )
)

(define-public (create-application-recommendation
  (field-id uint)
  (fertilizer-type (string-ascii 50))
  (nitrogen-dose uint)
  (phosphorus-dose uint)
  (potassium-dose uint)
)
  (begin
    (asserts! (is-some (map-get? fields { field-id: field-id })) ERR-INVALID-FIELD)
    (asserts! (> nitrogen-dose u0) ERR-INVALID-APPLICATION)
    (let (
      (record-id (var-get record-counter))
    )
      (map-insert application-records
        { record-id: record-id }
        {
          field-id: field-id,
          fertilizer-type: fertilizer-type,
          nitrogen-applied: nitrogen-dose,
          phosphorus-applied: phosphorus-dose,
          potassium-applied: potassium-dose,
          application-date: u0
        }
      )
      (var-set record-counter (+ record-id u1))
      (ok record-id)
    )
  )
)

(define-public (verify-compliance (field-id uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? fields { field-id: field-id })) ERR-INVALID-FIELD)
    (ok true)
  )
)

(define-read-only (get-field (field-id uint))
  (map-get? fields { field-id: field-id })
)

(define-read-only (get-soil-test (test-id uint))
  (map-get? soil-tests { test-id: test-id })
)

(define-read-only (get-application (record-id uint))
  (map-get? application-records { record-id: record-id })
)

(define-read-only (get-field-count)
  (ok (var-get field-counter))
)

(define-read-only (get-test-count)
  (ok (var-get test-counter))
)

