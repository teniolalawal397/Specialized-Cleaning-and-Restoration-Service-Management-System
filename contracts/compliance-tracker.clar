;; Compliance Tracker Contract
;; Manages regulatory compliance, safety protocols, and audit trails

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-COMPLIANCE-NOT-FOUND (err u401))
(define-constant ERR-INVALID-STATUS (err u402))
(define-constant ERR-EXPIRED-CERTIFICATION (err u403))
(define-constant ERR-INVALID-INPUT (err u404))

;; Data Variables
(define-data-var next-compliance-id uint u1)
(define-data-var next-incident-id uint u1)

;; Data Maps
(define-map compliance-records
  { compliance-id: uint }
  {
    service-id: uint,
    technician-id: uint,
    regulation-type: (string-ascii 50),
    compliance-status: (string-ascii 20),
    checked-by: principal,
    check-date: uint,
    expiry-date: uint,
    notes: (string-ascii 500),
    is-critical: bool
  }
)

(define-map safety-protocols
  { protocol-id: (string-ascii 50) }
  {
    protocol-name: (string-ascii 100),
    description: (string-ascii 500),
    required-certifications: (list 5 (string-ascii 50)),
    safety-level: (string-ascii 20),
    last-updated: uint,
    is-mandatory: bool
  }
)

(define-map incident-reports
  { incident-id: uint }
  {
    service-id: uint,
    technician-id: uint,
    incident-type: (string-ascii 50),
    severity-level: (string-ascii 20),
    description: (string-ascii 1000),
    reported-by: principal,
    reported-at: uint,
    resolved-at: (optional uint),
    corrective-actions: (string-ascii 500),
    is-resolved: bool
  }
)

(define-map regulatory-requirements
  { requirement-id: (string-ascii 50) }
  {
    requirement-name: (string-ascii 100),
    regulatory-body: (string-ascii 100),
    description: (string-ascii 500),
    compliance-deadline: uint,
    penalty-for-non-compliance: uint,
    is-active: bool
  }
)

(define-map audit-trails
  { service-id: uint, audit-step: uint }
  {
    action-taken: (string-ascii 100),
    performed-by: principal,
    timestamp: uint,
    compliance-status: (string-ascii 20),
    documentation-hash: (string-ascii 64),
    witness: (optional principal)
  }
)

(define-map authorized-inspectors
  { inspector: principal }
  { is-authorized: bool }
)

;; Authorization Functions
(define-private (is-authorized-inspector (caller principal))
  (or
    (is-eq caller CONTRACT-OWNER)
    (default-to false (get is-authorized (map-get? authorized-inspectors { inspector: caller })))
  )
)

;; Public Functions

;; Create compliance record
(define-public (create-compliance-record
  (service-id uint)
  (technician-id uint)
  (regulation-type (string-ascii 50))
  (compliance-status (string-ascii 20))
  (expiry-date uint)
  (notes (string-ascii 500))
  (is-critical bool)
)
  (let ((compliance-id (var-get next-compliance-id)))
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> expiry-date block-height) ERR-INVALID-INPUT)
    (asserts! (> (len regulation-type) u0) ERR-INVALID-INPUT)

    (map-set compliance-records
      { compliance-id: compliance-id }
      {
        service-id: service-id,
        technician-id: technician-id,
        regulation-type: regulation-type,
        compliance-status: compliance-status,
        checked-by: tx-sender,
        check-date: block-height,
        expiry-date: expiry-date,
        notes: notes,
        is-critical: is-critical
      }
    )

    (var-set next-compliance-id (+ compliance-id u1))
    (ok compliance-id)
  )
)

;; Update compliance status
(define-public (update-compliance-status
  (compliance-id uint)
  (new-status (string-ascii 20))
  (notes (string-ascii 500))
)
  (let ((record (unwrap! (map-get? compliance-records { compliance-id: compliance-id }) ERR-COMPLIANCE-NOT-FOUND)))
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)

    (map-set compliance-records
      { compliance-id: compliance-id }
      (merge record {
        compliance-status: new-status,
        notes: notes,
        check-date: block-height,
        checked-by: tx-sender
      })
    )
    (ok true)
  )
)

;; Create safety protocol
(define-public (create-safety-protocol
  (protocol-id (string-ascii 50))
  (protocol-name (string-ascii 100))
  (description (string-ascii 500))
  (required-certifications (list 5 (string-ascii 50)))
  (safety-level (string-ascii 20))
  (is-mandatory bool)
)
  (begin
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (len protocol-name) u0) ERR-INVALID-INPUT)

    (map-set safety-protocols
      { protocol-id: protocol-id }
      {
        protocol-name: protocol-name,
        description: description,
        required-certifications: required-certifications,
        safety-level: safety-level,
        last-updated: block-height,
        is-mandatory: is-mandatory
      }
    )
    (ok true)
  )
)

;; Report incident
(define-public (report-incident
  (service-id uint)
  (technician-id uint)
  (incident-type (string-ascii 50))
  (severity-level (string-ascii 20))
  (description (string-ascii 1000))
)
  (let ((incident-id (var-get next-incident-id)))
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (> (len incident-type) u0) ERR-INVALID-INPUT)

    (map-set incident-reports
      { incident-id: incident-id }
      {
        service-id: service-id,
        technician-id: technician-id,
        incident-type: incident-type,
        severity-level: severity-level,
        description: description,
        reported-by: tx-sender,
        reported-at: block-height,
        resolved-at: none,
        corrective-actions: "",
        is-resolved: false
      }
    )

    (var-set next-incident-id (+ incident-id u1))
    (ok incident-id)
  )
)

;; Resolve incident
(define-public (resolve-incident
  (incident-id uint)
  (corrective-actions (string-ascii 500))
)
  (let ((incident (unwrap! (map-get? incident-reports { incident-id: incident-id }) ERR-COMPLIANCE-NOT-FOUND)))
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (not (get is-resolved incident)) ERR-INVALID-STATUS)

    (map-set incident-reports
      { incident-id: incident-id }
      (merge incident {
        resolved-at: (some block-height),
        corrective-actions: corrective-actions,
        is-resolved: true
      })
    )
    (ok true)
  )
)

;; Add regulatory requirement
(define-public (add-regulatory-requirement
  (requirement-id (string-ascii 50))
  (requirement-name (string-ascii 100))
  (regulatory-body (string-ascii 100))
  (description (string-ascii 500))
  (compliance-deadline uint)
  (penalty-for-non-compliance uint)
)
  (begin
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> compliance-deadline block-height) ERR-INVALID-INPUT)

    (map-set regulatory-requirements
      { requirement-id: requirement-id }
      {
        requirement-name: requirement-name,
        regulatory-body: regulatory-body,
        description: description,
        compliance-deadline: compliance-deadline,
        penalty-for-non-compliance: penalty-for-non-compliance,
        is-active: true
      }
    )
    (ok true)
  )
)

;; Add audit trail entry
(define-public (add-audit-trail-entry
  (service-id uint)
  (audit-step uint)
  (action-taken (string-ascii 100))
  (compliance-status (string-ascii 20))
  (documentation-hash (string-ascii 64))
  (witness (optional principal))
)
  (begin
    (asserts! (is-authorized-inspector tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> (len action-taken) u0) ERR-INVALID-INPUT)

    (map-set audit-trails
      { service-id: service-id, audit-step: audit-step }
      {
        action-taken: action-taken,
        performed-by: tx-sender,
        timestamp: block-height,
        compliance-status: compliance-status,
        documentation-hash: documentation-hash,
        witness: witness
      }
    )
    (ok true)
  )
)

;; Authorize inspector
(define-public (authorize-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set authorized-inspectors { inspector: inspector } { is-authorized: true })
    (ok true)
  )
)

;; Read-only Functions

;; Get compliance record
(define-read-only (get-compliance-record (compliance-id uint))
  (map-get? compliance-records { compliance-id: compliance-id })
)

;; Get safety protocol
(define-read-only (get-safety-protocol (protocol-id (string-ascii 50)))
  (map-get? safety-protocols { protocol-id: protocol-id })
)

;; Get incident report
(define-read-only (get-incident-report (incident-id uint))
  (map-get? incident-reports { incident-id: incident-id })
)

;; Get regulatory requirement
(define-read-only (get-regulatory-requirement (requirement-id (string-ascii 50)))
  (map-get? regulatory-requirements { requirement-id: requirement-id })
)

;; Get audit trail entry
(define-read-only (get-audit-trail-entry (service-id uint) (audit-step uint))
  (map-get? audit-trails { service-id: service-id, audit-step: audit-step })
)

;; Check if compliance is expired
(define-read-only (is-compliance-expired (compliance-id uint))
  (match (map-get? compliance-records { compliance-id: compliance-id })
    record (< (get expiry-date record) block-height)
    true
  )
)

;; Get next compliance ID
(define-read-only (get-next-compliance-id)
  (var-get next-compliance-id)
)

;; Get next incident ID
(define-read-only (get-next-incident-id)
  (var-get next-incident-id)
)
