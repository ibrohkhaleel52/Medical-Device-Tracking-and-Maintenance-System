;; Medical Device Calibration Management Contract
;; Manages calibration scheduling, certificates, and compliance monitoring

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-DEVICE-NOT-FOUND (err u301))
(define-constant ERR-CALIBRATION-NOT-FOUND (err u302))
(define-constant ERR-INVALID-INPUT (err u303))
(define-constant ERR-TECHNICIAN-NOT-FOUND (err u304))
(define-constant ERR-INVALID-DATE (err u305))
(define-constant ERR-CERTIFICATE-EXISTS (err u306))
(define-constant ERR-CALIBRATION-OVERDUE (err u307))
(define-constant ERR-INVALID-STATUS (err u308))

;; Calibration status constants
(define-constant STATUS-SCHEDULED u1)
(define-constant STATUS-IN-PROGRESS u2)
(define-constant STATUS-COMPLETED u3)
(define-constant STATUS-FAILED u4)
(define-constant STATUS-CANCELLED u5)
(define-constant STATUS-OVERDUE u6)

;; Calibration result constants
(define-constant RESULT-PASS u1)
(define-constant RESULT-FAIL u2)
(define-constant RESULT-LIMITED u3)
(define-constant RESULT-CONDITIONAL u4)

;; Priority levels
(define-constant PRIORITY-LOW u1)
(define-constant PRIORITY-MEDIUM u2)
(define-constant PRIORITY-HIGH u3)
(define-constant PRIORITY-CRITICAL u4)

;; Calibration frequency constants (in days)
(define-constant FREQ-MONTHLY u30)
(define-constant FREQ-QUARTERLY u90)
(define-constant FREQ-SEMI-ANNUAL u180)
(define-constant FREQ-ANNUAL u365)
(define-constant FREQ-BIENNIAL u730)

;; Data Variables
(define-data-var calibration-counter uint u0)
(define-data-var certificate-counter uint u0)
(define-data-var contract-admin principal CONTRACT-OWNER)

;; Calibration records
(define-map calibration-records
  { calibration-id: (string-ascii 50) }
  {
    device-id: (string-ascii 50),
    scheduled-date: uint,
    performed-date: (optional uint),
    next-due-date: uint,
    assigned-technician: principal,
    status: uint,
    result: (optional uint),
    priority: uint,
    calibration-type: (string-ascii 50),
    procedure-reference: (string-ascii 100),
    environmental-conditions: (string-ascii 200),
    equipment-used: (string-ascii 200),
    notes: (string-ascii 1000),
    cost: uint,
    created-by: principal,
    created-date: uint,
    last-updated: uint
  }
)

;; Calibration certificates
(define-map calibration-certificates
  { certificate-id: (string-ascii 50) }
  {
    calibration-id: (string-ascii 50),
    certificate-number: (string-ascii 50),
    certificate-hash: (string-ascii 64),
    issue-date: uint,
    expiry-date: uint,
    issuing-authority: (string-ascii 100),
    accreditation-number: (string-ascii 50),
    measurement-uncertainty: (string-ascii 100),
    traceability-chain: (string-ascii 200),
    digital-signature: (string-ascii 128),
    valid: bool,
    created-date: uint
  }
)

;; Calibration technicians
(define-map calibration-technicians
  { technician-id: principal }
  {
    name: (string-ascii 100),
    certification-number: (string-ascii 50),
    accreditation-body: (string-ascii 100),
    specializations: (list 10 (string-ascii 50)),
    certification-expiry: uint,
    contact-info: (string-ascii 200),
    active: bool,
    total-calibrations: uint,
    success-rate: uint,
    registered-date: uint
  }
)

;; Device calibration schedules
(define-map calibration-schedules
  { device-id: (string-ascii 50) }
  {
    frequency-days: uint,
    last-calibration: uint,
    next-due: uint,
    tolerance-days: uint,
    auto-schedule: bool,
    priority: uint,
    calibration-type: (string-ascii 50),
    procedure-reference: (string-ascii 100),
    assigned-technician: (optional principal)
  }
)

;; Calibration standards and references
(define-map calibration-standards
  { standard-id: (string-ascii 50) }
  {
    standard-name: (string-ascii 100),
    standard-number: (string-ascii 50),
    issuing-organization: (string-ascii 100),
    version: (string-ascii 20),
    effective-date: uint,
    review-date: uint,
    applicable-devices: (list 20 (string-ascii 50)),
    procedure-document: (string-ascii 100),
    active: bool
  }
)

;; Measurement data
(define-map measurement-data
  { measurement-id: (string-ascii 50) }
  {
    calibration-id: (string-ascii 50),
    parameter-name: (string-ascii 50),
    reference-value: (string-ascii 50),
    measured-value: (string-ascii 50),
    tolerance: (string-ascii 50),
    deviation: (string-ascii 50),
    uncertainty: (string-ascii 50),
    pass-fail: bool,
    measurement-date: uint
  }
)

;; Compliance tracking
(define-map compliance-status
  { device-id: (string-ascii 50) }
  {
    current-status: (string-ascii 20),
    last-calibration-date: uint,
    next-due-date: uint,
    days-until-due: int,
    compliance-percentage: uint,
    risk-level: uint,
    action-required: bool,
    last-updated: uint
  }
)

;; Admin functions
(define-public (set-contract-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-NOT-AUTHORIZED)
    (var-set contract-admin new-admin)
    (ok true)
  )
)

;; Technician management
(define-public (register-calibration-technician
  (technician-id principal)
  (name (string-ascii 100))
  (certification-number (string-ascii 50))
  (accreditation-body (string-ascii 100))
  (specializations (list 10 (string-ascii 50)))
  (certification-expiry uint)
  (contact-info (string-ascii 200))
)
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (begin
      ;; Validate authorization
      (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-NOT-AUTHORIZED)

      ;; Validate inputs
      (asserts! (> (len name) u0) ERR-INVALID-INPUT)
      (asserts! (> (len certification-number) u0) ERR-INVALID-INPUT)
      (asserts! (> (len accreditation-body) u0) ERR-INVALID-INPUT)
      (asserts! (> certification-expiry current-time) ERR-INVALID-DATE)
      (asserts! (> (len contact-info) u0) ERR-INVALID-INPUT)

      ;; Register technician
      (map-set calibration-technicians
        { technician-id: technician-id }
        {
          name: name,
          certification-number: certification-number,
          accreditation-body: accreditation-body,
          specializations: specializations,
          certification-expiry: certification-expiry,
          contact-info: contact-info,
          active: true,
          total-calibrations: u0,
          success-rate: u100,
          registered-date: current-time
        }
      )

      (ok true)
    )
  )
)

;; Schedule calibration
(define-public (schedule-calibration
  (calibration-id (string-ascii 50))
  (device-id (string-ascii 50))
  (scheduled-date uint)
  (assigned-technician principal)
  (priority uint)
  (calibration-type (string-ascii 50))
  (procedure-reference (string-ascii 100))
  (estimated-cost uint)
)
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (technician-data (unwrap! (map-get? calibration-technicians { technician-id: assigned-technician }) ERR-TECHNICIAN-NOT-FOUND))
      (schedule-data (map-get? calibration-schedules { device-id: device-id }))
      (frequency-days (default-to FREQ-ANNUAL (get frequency-days schedule-data)))
      (next-due (+ scheduled-date (* frequency-days u86400)))
    )
    (begin
      ;; Validate inputs
      (asserts! (> (len calibration-id) u0) ERR-INVALID-INPUT)
      (asserts! (> (len device-id) u0) ERR-INVALID-INPUT)
      (asserts! (>= scheduled-date current-time) ERR-INVALID-DATE)
      (asserts! (and (>= priority u1) (<= priority u4)) ERR-INVALID-INPUT)
      (asserts! (> (len calibration-type) u0) ERR-INVALID-INPUT)
      (asserts! (> (len procedure-reference) u0) ERR-INVALID-INPUT)
      (asserts! (get active technician-data) ERR-TECHNICIAN-NOT-FOUND)

      ;; Check if calibration record already exists
      (asserts! (is-none (map-get? calibration-records { calibration-id: calibration-id })) ERR-INVALID-INPUT)

      ;; Create calibration record
      (map-set calibration-records
        { calibration-id: calibration-id }
        {
          device-id: device-id,
          scheduled-date: scheduled-date,
          performed-date: none,
          next-due-date: next-due,
          assigned-technician: assigned-technician,
          status: STATUS-SCHEDULED,
          result: none,
          priority: priority,
          calibration-type: calibration-type,
          procedure-reference: procedure-reference,
          environmental-conditions: "",
          equipment-used: "",
          notes: "",
          cost: estimated-cost,
          created-by: tx-sender,
          created-date: current-time,
          last-updated: current-time
        }
      )

      ;; Increment counter
      (var-set calibration-counter (+ (var-get calibration-counter) u1))

      (ok calibration-id)
    )
  )
)

;; Start calibration
(define-public (start-calibration
  (calibration-id (string-ascii 50))
  (environmental-conditions (string-ascii 200))
  (equipment-used (string-ascii 200))
)
  (let
    (
      (calibration-data (unwrap! (map-get? calibration-records { calibration-id: calibration-id }) ERR-CALIBRATION-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (begin
      ;; Validate authorization
      (asserts! (or
        (is-eq tx-sender (get assigned-technician calibration-data))
        (is-eq tx-sender (var-get contract-admin))
      ) ERR-NOT-AUTHORIZED)

      ;; Check if calibration is scheduled
      (asserts! (is-eq (get status calibration-data) STATUS-SCHEDULED) ERR-INVALID-INPUT)

      ;; Update status to in-progress
      (map-set calibration-records
        { calibration-id: calibration-id }
        (merge calibration-data {
          status: STATUS-IN-PROGRESS,
          performed-date: (some current-time),
          environmental-conditions: environmental-conditions,
          equipment-used: equipment-used,
          last-updated: current-time
        })
      )

      (ok true)
    )
  )
)

;; Record measurement data
(define-public (record-measurement
  (measurement-id (string-ascii 50))
  (calibration-id (string-ascii 50))
  (parameter-name (string-ascii 50))
  (reference-value (string-ascii 50))
  (measured-value (string-ascii 50))
  (tolerance (string-ascii 50))
  (deviation (string-ascii 50))
  (uncertainty (string-ascii 50))
  (pass-fail bool)
)
  (let
    (
      (calibration-data (unwrap! (map-get? calibration-records { calibration-id: calibration-id }) ERR-CALIBRATION-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (begin
      ;; Validate authorization
      (asserts! (or
        (is-eq tx-sender (get assigned-technician calibration-data))
        (is-eq tx-sender (var-get contract-admin))
      ) ERR-NOT-AUTHORIZED)

      ;; Check if calibration is in progress
      (asserts! (is-eq (get status calibration-data) STATUS-IN-PROGRESS) ERR-INVALID-INPUT)

      ;; Validate inputs
      (asserts! (> (len measurement-id) u0) ERR-INVALID-INPUT)
      (asserts! (> (len parameter-name) u0) ERR-INVALID-INPUT)
      (asserts! (> (len reference-value) u0) ERR-INVALID-INPUT)
      (asserts! (> (len measured-value) u0) ERR-INVALID-INPUT)

      ;; Record measurement
      (map-set measurement-data
        { measurement-id: measurement-id }
        {
          calibration-id: calibration-id,
          parameter-name: parameter-name,
          reference-value: reference-value,
          measured-value: measured-value,
          tolerance: tolerance,
          deviation: deviation,
          uncertainty: uncertainty,
          pass-fail: pass-fail,
          measurement-date: current-time
        }
      )

      (ok measurement-id)
    )
  )
)

;; Complete calibration
(define-public (complete-calibration
  (calibration-id (string-ascii 50))
  (result uint)
  (completion-notes (string-ascii 1000))
  (actual-cost uint)
)
  (let
    (
      (calibration-data (unwrap! (map-get? calibration-records { calibration-id: calibration-id }) ERR-CALIBRATION-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (technician-data (unwrap! (map-get? calibration-technicians { technician-id: (get assigned-technician calibration-data) }) ERR-TECHNICIAN-NOT-FOUND))
      (device-id (get device-id calibration-data))
    )
    (begin
      ;; Validate authorization
      (asserts! (or
        (is-eq tx-sender (get assigned-technician calibration-data))
        (is-eq tx-sender (var-get contract-admin))
      ) ERR-NOT-AUTHORIZED)

      ;; Check if calibration is in progress
      (asserts! (is-eq (get status calibration-data) STATUS-IN-PROGRESS) ERR-INVALID-INPUT)

      ;; Validate result
      (asserts! (and (>= result u1) (<= result u4)) ERR-INVALID-INPUT)

      ;; Update calibration record
      (map-set calibration-records
        { calibration-id: calibration-id }
        (merge calibration-data {
          status: (if (is-eq result RESULT-PASS) STATUS-COMPLETED STATUS-FAILED),
          result: (some result),
          notes: completion-notes,
          cost: actual-cost,
          last-updated: current-time
        })
      )

      ;; Update technician statistics
      (map-set calibration-technicians
        { technician-id: (get assigned-technician calibration-data) }
        (merge technician-data {
          total-calibrations: (+ (get total-calibrations technician-data) u1)
        })
      )

      ;; Update compliance status
      (map-set compliance-status
        { device-id: device-id }
        {
          current-status: (if (is-eq result RESULT-PASS) "compliant" "non-compliant"),
          last-calibration-date: current-time,
          next-due-date: (get next-due-date calibration-data),
          days-until-due: (to-int (/ (- (get next-due-date calibration-data) current-time) u86400)),
          compliance-percentage: (if (is-eq result RESULT-PASS) u100 u0),
          risk-level: (if (is-eq result RESULT-PASS) u1 u4),
          action-required: (not (is-eq result RESULT-PASS)),
          last-updated: current-time
        }
      )

      (ok true)
    )
  )
)

;; Issue calibration certificate
(define-public (issue-certificate
  (certificate-id (string-ascii 50))
  (calibration-id (string-ascii 50))
  (certificate-number (string-ascii 50))
  (certificate-hash (string-ascii 64))
  (expiry-date uint)
  (issuing-authority (string-ascii 100))
  (accreditation-number (string-ascii 50))
  (measurement-uncertainty (string-ascii 100))
  (traceability-chain (string-ascii 200))
  (digital-signature (string-ascii 128))
)
  (let
    (
      (calibration-data (unwrap! (map-get? calibration-records { calibration-id: calibration-id }) ERR-CALIBRATION-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (begin
      ;; Validate authorization
      (asserts! (or
        (is-eq tx-sender (get assigned-technician calibration-data))
        (is-eq tx-sender (var-get contract-admin))
      ) ERR-NOT-AUTHORIZED)

      ;; Check if calibration is completed successfully
      (asserts! (and
        (is-eq (get status calibration-data) STATUS-COMPLETED)
        (is-eq (unwrap-panic (get result calibration-data)) RESULT-PASS)
      ) ERR-INVALID-INPUT)

      ;; Validate inputs
      (asserts! (> (len certificate-id) u0) ERR-INVALID-INPUT)
      (asserts! (> (len certificate-number) u0) ERR-INVALID-INPUT)
      (asserts! (> (len certificate-hash) u0) ERR-INVALID-INPUT)
      (asserts! (> expiry-date current-time) ERR-INVALID-DATE)
      (asserts! (> (len issuing-authority) u0) ERR-INVALID-INPUT)

      ;; Check if certificate already exists
      (asserts! (is-none (map-get? calibration-certificates { certificate-id: certificate-id })) ERR-CERTIFICATE-EXISTS)

      ;; Issue certificate
      (map-set calibration-certificates
        { certificate-id: certificate-id }
        {
          calibration-id: calibration-id,
          certificate-number: certificate-number,
          certificate-hash: certificate-hash,
          issue-date: current-time,
          expiry-date: expiry-date,
          issuing-authority: issuing-authority,
          accreditation-number: accreditation-number,
          measurement-uncertainty: measurement-uncertainty,
          traceability-chain: traceability-chain,
          digital-signature: digital-signature,
          valid: true,
          created-date: current-time
        }
      )

      ;; Increment certificate counter
      (var-set certificate-counter (+ (var-get certificate-counter) u1))

      (ok certificate-id)
    )
  )
)

;; Set calibration schedule for device
(define-public (set-calibration-schedule
  (device-id (string-ascii 50))
  (frequency-days uint)
  (tolerance-days uint)
  (priority uint)
  (calibration-type (string-ascii 50))
  (procedure-reference (string-ascii 100))
  (auto-schedule bool)
  (assigned-technician (optional principal))
)
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (next-due (+ current-time (* frequency-days u86400)))
    )
    (begin
      ;; Validate authorization
      (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-NOT-AUTHORIZED)

      ;; Validate inputs
      (asserts! (> (len device-id) u0) ERR-INVALID-INPUT)
      (asserts! (> frequency-days u0) ERR-INVALID-INPUT)
      (asserts! (and (>= priority u1) (<= priority u4)) ERR-INVALID-INPUT)
      (asserts! (> (len calibration-type) u0) ERR-INVALID-INPUT)
      (asserts! (> (len procedure-reference) u0) ERR-INVALID-INPUT)

      ;; Set schedule
      (map-set calibration-schedules
        { device-id: device-id }
        {
          frequency-days: frequency-days,
          last-calibration: u0,
          next-due: next-due,
          tolerance-days: tolerance-days,
          auto-schedule: auto-schedule,
          priority: priority,
          calibration-type: calibration-type,
          procedure-reference: procedure-reference,
          assigned-technician: assigned-technician
        }
      )

      (ok true)
    )
  )
)

;; Add calibration standard
(define-public (add-calibration-standard
  (standard-id (string-ascii 50))
  (standard-name (string-ascii 100))
  (standard-number (string-ascii 50))
  (issuing-organization (string-ascii 100))
  (version (string-ascii 20))
  (effective-date uint)
  (review-date uint)
  (applicable-devices (list 20 (string-ascii 50)))
  (procedure-document (string-ascii 100))
)
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (begin
      ;; Validate authorization
      (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-NOT-AUTHORIZED)

      ;; Validate inputs
      (asserts! (> (len standard-id) u0) ERR-INVALID-INPUT)
      (asserts! (> (len standard-name) u0) ERR-INVALID-INPUT)
      (asserts! (> (len standard-number) u0) ERR-INVALID-INPUT)
      (asserts! (> (len issuing-organization) u0) ERR-INVALID-INPUT)
      (asserts! (> (len version) u0) ERR-INVALID-INPUT)
      (asserts! (>= effective-date current-time) ERR-INVALID-DATE)
      (asserts! (> review-date effective-date) ERR-INVALID-DATE)

      ;; Add standard
      (map-set calibration-standards
        { standard-id: standard-id }
        {
          standard-name: standard-name,
          standard-number: standard-number,
          issuing-organization: issuing-organization,
          version: version,
          effective-date: effective-date,
          review-date: review-date,
          applicable-devices: applicable-devices,
          procedure-document: procedure-document,
          active: true
        }
      )

      (ok standard-id)
    )
  )
)

;; Read-only functions

;; Get calibration record
(define-read-only (get-calibration-record (calibration-id (string-ascii 50)))
  (map-get? calibration-records { calibration-id: calibration-id })
)

;; Get calibration certificate
(define-read-only (get-calibration-certificate (certificate-id (string-ascii 50)))
  (map-get? calibration-certificates { certificate-id: certificate-id })
)

;; Get calibration technician
(define-read-only (get-calibration-technician (technician-id principal))
  (map-get? calibration-technicians { technician-id: technician-id })
)

;; Get calibration schedule
(define-read-only (get-calibration-schedule (device-id (string-ascii 50)))
  (map-get? calibration-schedules { device-id: device-id })
)

;; Get measurement data
(define-read-only (get-measurement-data (measurement-id (string-ascii 50)))
  (map-get? measurement-data { measurement-id: measurement-id })
)

;; Get compliance status
(define-read-only (get-compliance-status (device-id (string-ascii 50)))
  (map-get? compliance-status { device-id: device-id })
)

;; Get calibration standard
(define-read-only (get-calibration-standard (standard-id (string-ascii 50)))
  (map-get? calibration-standards { standard-id: standard-id })
)

;; Get calibration count
(define-read-only (get-calibration-count)
  (var-get calibration-counter)
)

;; Get certificate count
(define-read-only (get-certificate-count)
  (var-get certificate-counter)
)

;; Get contract admin
(define-read-only (get-contract-admin)
  (var-get contract-admin)
)

;; Utility functions

;; Get status string
(define-read-only (get-status-string (status uint))
  (if (is-eq status STATUS-SCHEDULED)
    "scheduled"
    (if (is-eq status STATUS-IN-PROGRESS)
      "in-progress"
      (if (is-eq status STATUS-COMPLETED)
        "completed"
        (if (is-eq status STATUS-FAILED)
          "failed"
          (if (is-eq status STATUS-CANCELLED)
            "cancelled"
            (if (is-eq status STATUS-OVERDUE)
              "overdue"
              "unknown"
            )
          )
        )
      )
    )
  )
)

;; Get result string
(define-read-only (get-result-string (result uint))
  (if (is-eq result RESULT-PASS)
    "pass"
    (if (is-eq result RESULT-FAIL)
      "fail"
      (if (is-eq result RESULT-LIMITED)
        "limited"
        (if (is-eq result RESULT-CONDITIONAL)
          "conditional"
          "unknown"
        )
      )
    )
  )
)

;; Check if calibration is overdue
(define-read-only (is-calibration-overdue (device-id (string-ascii 50)))
  (match (map-get? calibration-schedules { device-id: device-id })
    schedule-data
      (let
        (
          (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
          (next-due (get next-due schedule-data))
          (tolerance (get tolerance-days schedule-data))
        )
        (> current-time (+ next-due (* tolerance u86400)))
      )
    false
  )
)

;; Check if certificate is valid
(define-read-only (is-certificate-valid (certificate-id (string-ascii 50)))
  (match (map-get? calibration-certificates { certificate-id: certificate-id })
    cert-data
      (let
        (
          (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
        )
        (and
          (get valid cert-data)
          (> (get expiry-date cert-data) current-time)
        )
      )
    false
  )
)

;; Get days until calibration due
(define-read-only (get-days-until-due (device-id (string-ascii 50)))
  (match (map-get? calibration-schedules { device-id: device-id })
    schedule-data
      (let
        (
          (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
          (next-due (get next-due schedule-data))
        )
        (to-int (/ (- next-due current-time) u86400))
      )
    0
  )
)
