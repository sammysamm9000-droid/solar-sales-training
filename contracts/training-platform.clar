(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-enrolled (err u102))
(define-constant err-not-enrolled (err u103))
(define-constant err-invalid-score (err u104))
(define-constant err-module-locked (err u105))

(define-map enrollments
  { student: principal }
  {
    enrolled-at: uint,
    modules-completed: uint,
    certification-earned: bool,
    active: bool
  }
)

(define-map module-progress
  { student: principal, module-id: uint }
  {
    completed: bool,
    score: uint,
    completed-at: uint
  }
)

(define-map module-content
  { module-id: uint }
  {
    title: (string-ascii 100),
    required-score: uint,
    active: bool
  }
)

(define-data-var total-students uint u0)
(define-data-var total-modules uint u0)
(define-data-var certification-threshold uint u4)

(define-public (enroll-student)
  (let
    (
      (existing (map-get? enrollments { student: tx-sender }))
    )
    (asserts! (is-none existing) err-already-enrolled)
    (map-set enrollments
      { student: tx-sender }
      {
        enrolled-at: stacks-block-height,
        modules-completed: u0,
        certification-earned: false,
        active: true
      }
    )
    (var-set total-students (+ (var-get total-students) u1))
    (ok true)
  )
)

(define-public (add-module (module-id uint) (title (string-ascii 100)) (required-score uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set module-content
      { module-id: module-id }
      {
        title: title,
        required-score: required-score,
        active: true
      }
    )
    (var-set total-modules (+ (var-get total-modules) u1))
    (ok true)
  )
)

(define-public (complete-module (module-id uint) (score uint))
  (let
    (
      (enrollment (unwrap! (map-get? enrollments { student: tx-sender }) err-not-enrolled))
      (module (unwrap! (map-get? module-content { module-id: module-id }) err-not-found))
    )
    (asserts! (get active enrollment) err-not-enrolled)
    (asserts! (get active module) err-module-locked)
    (asserts! (<= score u100) err-invalid-score)
    (asserts! (>= score (get required-score module)) err-invalid-score)
    (map-set module-progress
      { student: tx-sender, module-id: module-id }
      {
        completed: true,
        score: score,
        completed-at: stacks-block-height
      }
    )
    (let
      (
        (new-completed (+ (get modules-completed enrollment) u1))
      )
      (map-set enrollments
        { student: tx-sender }
        (merge enrollment { modules-completed: new-completed })
      )
      (if (>= new-completed (var-get certification-threshold))
        (begin
          (map-set enrollments
            { student: tx-sender }
            (merge enrollment { modules-completed: new-completed, certification-earned: true })
          )
          (ok true)
        )
        (ok true)
      )
    )
  )
)

(define-read-only (get-enrollment (student principal))
  (ok (map-get? enrollments { student: student }))
)

(define-read-only (get-module-progress (student principal) (module-id uint))
  (ok (map-get? module-progress { student: student, module-id: module-id }))
)

(define-read-only (get-module-info (module-id uint))
  (ok (map-get? module-content { module-id: module-id }))
)

(define-read-only (get-total-students)
  (ok (var-get total-students))
)

(define-read-only (has-certification (student principal))
  (ok (default-to false (get certification-earned (map-get? enrollments { student: student }))))
)

